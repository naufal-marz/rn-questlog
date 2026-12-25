import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../game/xp.dart';
import '../akun/auth_repository.dart';
import '../tugas/task_repository.dart';
import 'week_plan.dart';

/// Minggu yang sudah direview. Penandanya adalah baris bonus XP-nya, jadi
/// ikut tersinkron ke perangkat lain.
class ReviewRepository {
  ReviewRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  /// Dibentuk dari akun dan minggunya. Dua perangkat yang mereview minggu yang
  /// sama saat offline mendapat ID yang sama, jadi bonusnya tidak dobel.
  String _id(DateTime monday) =>
      uuid.v5(_userId, 'xp_events/weekly_review/${toIsoDate(monday)}');

  /// Waktu minggu [monday] direview, atau `null` kalau belum.
  Stream<DateTime?> watch(DateTime monday) => _db
      .watch(
        'SELECT created_at FROM xp_events WHERE id = ?',
        parameters: [_id(monday)],
      )
      .map(
        (rows) => rows.isEmpty
            ? null
            : DateTime.tryParse('${rows.first['created_at']}'),
      );

  /// Mencatat bahwa minggu [monday] sudah direview, beserta bonusnya. Kalau
  /// sudah pernah, tidak ada yang berubah.
  Future<void> finish(DateTime monday) => _db.writeTransaction((tx) async {
    final id = _id(monday);
    final row = await tx.getOptional('SELECT id FROM xp_events WHERE id = ?', [
      id,
    ]);
    if (row != null) return;
    await tx.execute(
      'INSERT INTO xp_events (id, user_id, source_type, amount, earned_on, '
      "created_at) VALUES (?, ?, 'weekly_review', ?, ?, ?)",
      [
        id,
        _userId,
        weeklyReviewXp,
        toIsoDate(today()),
        DateTime.now().toUtc().toIso8601String(),
      ],
    );
  });
}

final reviewRepositoryProvider = FutureProvider<ReviewRepository>((ref) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return ReviewRepository(service.db, userId!);
}, retry: (_, _) => null);

final reviewedAtProvider = StreamProvider.family<DateTime?, DateTime>((
  ref,
  monday,
) async* {
  final repository = await ref.watch(reviewRepositoryProvider.future);
  yield* repository.watch(monday);
}, retry: (_, _) => null);

/// Keadaan Review Minggu saat ini, untuk ajakan dan tombolnya.
class ReviewState {
  const ReviewState({
    required this.monday,
    required this.opensOn,
    required this.loading,
    required this.due,
    required this.finishedLater,
  });

  /// Minggu yang direview sekarang: minggu ini di hari Minggu, dan minggu lalu
  /// di hari lain.
  final DateTime monday;

  /// Hari review pertama, kalau akunnya terlalu baru untuk mereview [monday].
  final DateTime? opensOn;

  /// Catatannya belum terbaca.
  final bool loading;

  /// Sudah boleh direview, tetapi belum dilakukan.
  final bool due;

  /// Banyaknya tugas minggu itu kalau ada yang selesai setelah direview,
  /// selain itu 0.
  final int finishedLater;
}

final reviewStateProvider = Provider<ReviewState>((ref) {
  final today = ref.watch(currentDayProvider);
  final monday = reviewedWeek(today);
  final first = firstReviewOn(ref.watch(authRepositoryProvider).signedUpAt);
  final locked = first != null && addDays(monday, 6).isBefore(first);
  final reviewed = ref.watch(reviewedAtProvider(monday));
  final at = reviewed.value;
  final finished = at == null
      ? const []
      : finishedIn(ref.watch(tasksProvider).value ?? const [], monday);
  return ReviewState(
    monday: monday,
    opensOn: locked ? first : null,
    loading: reviewed.isLoading,
    // Selama catatannya belum terbaca, jangan mengajak dulu.
    due: !locked && !reviewed.isLoading && at == null,
    finishedLater:
        finished.any(
          (task) =>
              DateTime.tryParse(task.completedAt ?? '')?.isAfter(at!) ?? false,
        )
        ? finished.length
        : 0,
  );
});
