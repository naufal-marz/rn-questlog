import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';
import 'package:sqlite_async/sqlite_async.dart' show SqliteWriteContext;

import '../../core/sync/sync_service.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../game/daily_quest.dart';
import '../../game/habit_history.dart';
import '../../game/level.dart';
import '../../game/xp.dart';
import '../kategori/category.dart';
import '../tugas/task.dart';

/// Menulis riwayat XP di dalam transaksi yang sedang berjalan, supaya XP dan
/// asalnya selalu tersimpan bersama.
///
/// ID barisnya dibentuk dari akun dan asalnya. Dua perangkat yang mencatat hal
/// yang sama saat offline mendapat ID yang sama, jadi XP-nya tidak dobel.
class XpLedger {
  XpLedger(this._tx, this._userId);

  final SqliteWriteContext _tx;
  final String _userId;

  static String idOf(String userId, XpSource source, String origin) =>
      uuid.v5(userId, 'xp_events/${source.key}/$origin');

  /// [origin] membedakan baris dari asal yang sama: ID tugas, atau tanggal.
  /// Baris yang sudah ada tidak diubah.
  Future<void> add(XpEvent event, {String? origin}) async {
    final id = idOf(
      _userId,
      event.source,
      origin ?? event.sourceId ?? toIsoDate(event.day),
    );
    final row = await _tx.getOptional('SELECT id FROM xp_events WHERE id = ?', [
      id,
    ]);
    if (row != null) return;
    await _tx.execute(
      'INSERT INTO xp_events (id, user_id, source_type, source_id, amount, '
      'earned_on, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        id,
        _userId,
        event.source.key,
        event.sourceId,
        event.amount,
        toIsoDate(event.day),
        DateTime.now().toUtc().toIso8601String(),
      ],
    );
  }

  /// Memberi XP untuk tugas yang baru dicentang hari ini. `true` kalau bonus
  /// Daily Quest baru saja tercatat.
  Future<bool> rewardTask(String taskId) async {
    final task = await _tx.getOptional(
      'SELECT t.difficulty, c.class FROM tasks t '
      'LEFT JOIN categories c ON c.id = t.category_id WHERE t.id = ?',
      [taskId],
    );
    if (task == null) return false;
    final profile = await _tx.getOptional('SELECT class FROM profiles');
    final classes = QuestClass.values.asNameMap();
    final day = today();
    final rewards = rewardsFor(
      await _eventsAround(taskId, day),
      taskId: taskId,
      day: day,
      difficulty:
          Difficulty.values.asNameMap()[task['difficulty']] ?? Difficulty.easy,
      categoryClass: classes[task['class']],
      playerClass: classes[profile?['class']],
    );
    for (final event in rewards) {
      await add(event);
    }
    return rewards.any((event) => event.source == XpSource.dailyQuest);
  }

  /// Menarik XP tugas yang centangnya dibatalkan.
  Future<void> takeBackTask(String taskId) async {
    final events = await _eventsAround(taskId, today());
    for (final event in takenBackFor(events, taskId: taskId)) {
      await _tx.execute(
        'DELETE FROM xp_events WHERE source_type = ? AND earned_on = ? '
        'AND source_id IS ?',
        [event.source.key, toIsoDate(event.day), event.sourceId],
      );
    }
  }

  static String _habitOrigin(String habitId, DateTime day) =>
      '$habitId/${toIsoDate(day)}';

  /// Memberi XP untuk catatan + di hari [day].
  Future<void> rewardHabit(String habitId, DateTime day) async {
    final rows = await _tx.getAll(
      'SELECT * FROM xp_events WHERE earned_on = ?',
      [toIsoDate(day)],
    );
    await add(
      XpEvent(
        source: XpSource.habit,
        sourceId: habitId,
        day: day,
        amount: withinDailyCap(habitXp, _eventsFrom(rows), day),
      ),
      origin: _habitOrigin(habitId, day),
    );
  }

  /// Menarik XP catatan + di hari [day] yang dibatalkan atau diganti -.
  Future<void> takeBackHabit(String habitId, DateTime day) => _tx.execute(
    'DELETE FROM xp_events WHERE id = ?',
    [idOf(_userId, XpSource.habit, _habitOrigin(habitId, day))],
  );

  /// Menyamakan bonus streak sejak [from] dengan [bonuses].
  Future<void> settleHabit(
    String habitId,
    Map<DateTime, int> bonuses, {
    required DateTime from,
  }) async {
    final rows = await _tx.getAll(
      'SELECT id, earned_on FROM xp_events WHERE source_type = ? '
      'AND source_id = ? AND earned_on >= ?',
      [XpSource.habitBonus.key, habitId, toIsoDate(from)],
    );
    for (final row in rows) {
      if (bonuses.containsKey(parseIsoDate(row['earned_on']))) continue;
      await _tx.execute('DELETE FROM xp_events WHERE id = ?', [row['id']]);
    }
    for (final MapEntry(key: day, value: amount) in bonuses.entries) {
      if (day.isBefore(from)) continue;
      await add(
        XpEvent(
          source: XpSource.habitBonus,
          sourceId: habitId,
          day: day,
          amount: amount,
        ),
        origin: _habitOrigin(habitId, day),
      );
    }
  }

  /// Riwayat di hari [day] dan di hari tugasnya dulu selesai.
  Future<List<XpEvent>> _eventsAround(String taskId, DateTime day) async {
    final rows = await _tx.getAll(
      'SELECT * FROM xp_events WHERE earned_on = ? OR earned_on IN '
      "(SELECT earned_on FROM xp_events WHERE source_type = 'task' "
      'AND source_id = ?)',
      [toIsoDate(day), taskId],
    );
    return _eventsFrom(rows);
  }
}

List<XpEvent> _eventsFrom(Iterable<Map<String, Object?>> rows) => [
  for (final row in rows)
    if ((XpSource.of(row['source_type']), parseIsoDate(row['earned_on'])) case (
      final source?,
      final day?,
    ))
      XpEvent(
        source: source,
        sourceId: row['source_id'] as String?,
        day: day,
        amount: row['amount'] as int? ?? 0,
      ),
];

/// Karakter pengguna. [questClass] kosong selama masih Novice.
typedef Profile = ({String name, QuestClass? questClass});

/// Membaca riwayat XP dan profil dari database perangkat.
class XpRepository {
  XpRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  Stream<List<XpEvent>> watchEvents() => _db
      .watch('SELECT source_type, source_id, amount, earned_on FROM xp_events')
      .map(_eventsFrom);

  Stream<Profile> watchProfile() =>
      _db.watch('SELECT character_name, class FROM profiles').map((rows) {
        final row = rows.firstOrNull;
        return (
          name: row?['character_name'] as String? ?? '',
          questClass: QuestClass.values.asNameMap()[row?['class']],
        );
      });

  /// Berlaku untuk tugas yang dicentang sesudahnya. XP lama tidak berubah.
  Future<void> choose(QuestClass questClass) => _db.execute(
    'UPDATE profiles SET class = ? WHERE id = ?',
    [questClass.name, _userId],
  );

  /// Mencatat bonus Daily Quest yang belum ada. Lihat [missingQuests].
  Future<void> addQuests(List<XpEvent> quests) =>
      _db.writeTransaction((tx) async {
        for (final event in quests) {
          await XpLedger(tx, _userId).add(event);
        }
      });
}

/// Naik setiap kali centang di perangkat ini memenuhi Daily Quest. Bonus yang
/// datang lewat sinkronisasi tidak menaikkannya.
class QuestEarned extends Notifier<int> {
  @override
  int build() => 0;

  void mark() => state++;
}

final questEarnedProvider = NotifierProvider<QuestEarned, int>(QuestEarned.new);

final xpRepositoryProvider = FutureProvider<XpRepository>((ref) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return XpRepository(service.db, userId!);
}, retry: (_, _) => null);

final xpEventsProvider = StreamProvider<List<XpEvent>>((ref) async* {
  final repository = await ref.watch(xpRepositoryProvider.future);
  yield* repository.watchEvents();
}, retry: (_, _) => null);

final profileProvider = StreamProvider<Profile>((ref) async* {
  final repository = await ref.watch(xpRepositoryProvider.future);
  yield* repository.watchProfile();
}, retry: (_, _) => null);

/// Class pengguna. Kosong selama masih Novice.
final playerClassProvider = Provider<QuestClass?>(
  (ref) => ref.watch(profileProvider).value?.questClass,
);

/// Keadaan karakter hari ini.
class GameState {
  const GameState({
    required this.level,
    required this.streak,
    required this.bestStreak,
    required this.doneInAll,
    required this.doneToday,
    required this.profile,
  });

  final LevelProgress level;

  /// Api semangat.
  final int streak;

  /// Api semangat terpanjang.
  final int bestStreak;

  /// Semua tugas yang pernah selesai, termasuk yang sudah dihapus.
  final int doneInAll;

  /// Tugas yang selesai hari ini, untuk Daily Quest.
  final int doneToday;
  final Profile profile;

  bool get classUnlocked => level.level >= classLevel;
}

/// Kosong selama datanya belum terbaca.
final gameStateProvider = Provider<GameState?>((ref) {
  // Hanya nilai yang sudah pasti milik sesi ini, bukan sisa sesi sebelumnya.
  if ((ref.watch(xpEventsProvider), ref.watch(profileProvider)) case (
    AsyncData(value: final events),
    AsyncData(value: final profile),
  )) {
    final day = ref.watch(currentDayProvider);
    return GameState(
      level: LevelProgress.of(totalXp(events)),
      streak: questStreak(events, day),
      bestStreak: longestQuestStreak(events),
      doneInAll: tasksDone(events),
      doneToday: tasksDoneOn(events, day),
      profile: profile,
    );
  }
  return null;
});
