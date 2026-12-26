import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';
import 'package:sqlite_async/sqlite_async.dart' show SqliteWriteContext;

import '../../core/sync/sync_service.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../game/habit_history.dart';
import '../karakter/xp_repository.dart';
import 'habit.dart';

typedef HabitMarks = Map<String, Map<DateTime, HabitMark>>;

/// Membaca dan mengubah habit di database perangkat. Catatan, XP, dan bonusnya
/// disimpan dalam satu transaksi.
class HabitRepository {
  HabitRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  Stream<List<Habit>> watchHabits() => _db
      .watch('SELECT * FROM habits ORDER BY created_at, id')
      .map((rows) => [for (final row in rows) Habit.fromRow(row)]);

  /// Catatan semua habit, menurut ID habitnya.
  Stream<HabitMarks> watchMarks() => _db
      .watch('SELECT habit_id, log_date, value FROM habit_logs')
      .map(_marksFrom);

  /// Hari saat aplikasinya dibuka.
  Stream<Set<DateTime>> watchOpened() => _db
      .watch('SELECT log_date FROM daily_logs')
      .map((rows) => {for (final row in rows) ?parseIsoDate(row['log_date'])});

  Future<String> add(HabitDraft draft) async {
    final id = uuid.v4();
    await _db.execute(
      'INSERT INTO habits (id, user_id, name, icon, type, category_id, '
      'schedule_days, start_date, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        _userId,
        draft.name.trim(),
        draft.icon,
        draft.type.name,
        draft.categoryId,
        draft.schedule,
        toIsoDate(today()),
        _now(),
      ],
    );
    return id;
  }

  /// Tipenya tidak bisa diganti, karena arti catatan lamanya akan berubah.
  Future<void> edit(String id, HabitDraft draft) => _db.execute(
    'UPDATE habits SET name = ?, icon = ?, category_id = ?, '
    'schedule_days = ? WHERE id = ?',
    [draft.name.trim(), draft.icon, draft.categoryId, draft.schedule, id],
  );

  /// Catatannya ikut terhapus. XP yang sudah didapat tetap ada.
  Future<void> delete(String id) => _db.writeTransaction((tx) async {
    await tx.execute('DELETE FROM habit_logs WHERE habit_id = ?', [id]);
    await tx.execute('DELETE FROM habits WHERE id = ?', [id]);
  });

  /// Mencatat [mark] di hari [day], atau menghapus catatannya kalau kosong.
  /// Hanya hari ini dan kemarin yang bisa diisi.
  Future<void> mark(String habitId, DateTime day, HabitMark? mark) async {
    final now = today();
    if (day != now && day != addDays(now, -1)) return;
    await _db.writeTransaction((tx) async {
      final date = toIsoDate(day);
      final row = await tx.getOptional(
        'SELECT id, value FROM habit_logs WHERE habit_id = ? AND log_date = ?',
        [habitId, date],
      );
      if (row?['value'] == mark?.name) return;
      if (mark == null) {
        await tx.execute('DELETE FROM habit_logs WHERE id = ?', [row!['id']]);
      } else if (row != null) {
        await tx.execute('UPDATE habit_logs SET value = ? WHERE id = ?', [
          mark.name,
          row['id'],
        ]);
      } else {
        await tx.execute(
          'INSERT INTO habit_logs (id, user_id, habit_id, log_date, value, '
          'created_at) VALUES (?, ?, ?, ?, ?, ?)',
          [
            // Dua perangkat yang sama-sama offline mendapat ID yang sama.
            uuid.v5(_userId, 'habit_logs/$habitId/$date'),
            _userId,
            habitId,
            date,
            mark.name,
            _now(),
          ],
        );
      }
      final ledger = XpLedger(tx, _userId);
      if (mark == HabitMark.plus) {
        await ledger.rewardHabit(habitId, day);
      } else {
        await ledger.takeBackHabit(habitId, day);
      }
      await _settle(tx, habitId, now);
    });
  }

  /// Memeriksa bonus semua habit saat aplikasinya dibuka. Hari bersih Godaan
  /// baru pasti setelah harinya lewat.
  Future<void> settle() => _db.writeTransaction((tx) async {
    final rows = await tx.getAll('SELECT id FROM habits WHERE type <> ?', [
      HabitType.training.name,
    ]);
    for (final row in rows) {
      await _settle(tx, row['id']! as String, today());
    }
  });

  Future<void> _settle(
    SqliteWriteContext tx,
    String habitId,
    DateTime now,
  ) async {
    final row = await tx.getOptional('SELECT * FROM habits WHERE id = ?', [
      habitId,
    ]);
    if (row == null) return;
    final habit = Habit.fromRow(row);
    if (!habit.type.hasBonus) return;
    final logs = await tx.getAll(
      'SELECT habit_id, log_date, value FROM habit_logs WHERE habit_id = ?',
      [habitId],
    );
    final opened = await tx.getAll('SELECT log_date FROM daily_logs');
    final history = HabitHistory(
      habit: habit,
      marks: _marksFrom(logs)[habitId] ?? const {},
      opened: {for (final row in opened) ?parseIsoDate(row['log_date'])},
      today: now,
    );
    await XpLedger(
      tx,
      _userId,
    ).settleHabit(habitId, history.bonuses, from: history.settledFrom);
  }

  static HabitMarks _marksFrom(Iterable<Map<String, Object?>> rows) {
    final marks = HabitMarks();
    for (final row in rows) {
      final day = parseIsoDate(row['log_date']);
      final mark = HabitMark.values.asNameMap()[row['value']];
      if (day == null || mark == null) continue;
      (marks[row['habit_id']! as String] ??= {})[day] = mark;
    }
    return marks;
  }

  static String _now() => DateTime.now().toUtc().toIso8601String();
}

final habitRepositoryProvider = FutureProvider<HabitRepository>((ref) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return HabitRepository(service.db, userId!);
}, retry: (_, _) => null);

/// Unduhan pertama bisa dinyatakan selesai sesaat sebelum daftarnya ikut
/// diperbarui. Dengan dibaca ulang, daftar lama tidak dikira sudah lengkap.
void _rereadAfterDownload(Ref ref) =>
    ref.listen(syncStateProvider, (old, next) {
      if (old?.value?.loaded == false && (next.value?.loaded ?? false)) {
        ref.invalidateSelf();
      }
    });

final _habitsProvider = StreamProvider.autoDispose<List<Habit>>((ref) async* {
  _rereadAfterDownload(ref);
  final repository = await ref.watch(habitRepositoryProvider.future);
  yield* repository.watchHabits();
}, retry: (_, _) => null);

final _marksProvider = StreamProvider.autoDispose<HabitMarks>((ref) async* {
  _rereadAfterDownload(ref);
  final repository = await ref.watch(habitRepositoryProvider.future);
  yield* repository.watchMarks();
}, retry: (_, _) => null);

final _openedProvider = StreamProvider.autoDispose<Set<DateTime>>((ref) async* {
  _rereadAfterDownload(ref);
  final repository = await ref.watch(habitRepositoryProvider.future);
  yield* repository.watchOpened();
}, retry: (_, _) => null);

/// Semua habit beserta perjalanannya sampai hari ini.
final habitsProvider = Provider.autoDispose<AsyncValue<List<HabitHistory>>>((
  ref,
) {
  final day = ref.watch(currentDayProvider);
  final habits = ref.watch(_habitsProvider);
  final marks = ref.watch(_marksProvider);
  final opened = ref.watch(_openedProvider);
  for (final part in [habits, marks, opened]) {
    if (part case AsyncError(:final error, :final stackTrace)) {
      return AsyncError(error, stackTrace);
    }
  }
  // Hanya nilai yang sudah pasti milik sesi ini, bukan sisa sesi sebelumnya.
  if ((habits, marks, opened) case (
    AsyncData(value: final habits),
    AsyncData(value: final marks),
    AsyncData(value: final opened),
  )) {
    return AsyncData([
      for (final habit in habits)
        HabitHistory(
          habit: habit,
          marks: marks[habit.id] ?? const {},
          opened: opened,
          today: day,
        ),
    ]);
  }
  return const AsyncLoading();
});
