import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';
import '../../core/time/dates.dart';

/// Catatan hari saat aplikasi dibuka, dan apakah Rencanakan Hari Ini sudah
/// tampil di hari itu.
class DailyLogRepository {
  DailyLogRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  /// Mencatat bahwa aplikasi dibuka di hari [day]. Dengan [plan], sekaligus
  /// mencatat bahwa Rencanakan Hari Ini tampil.
  ///
  /// Hasilnya `true` hanya kalau rencananya memang perlu ditampilkan, yaitu
  /// belum pernah tampil di hari itu, juga di perangkat lain.
  Future<bool> open(DateTime day, {required bool plan}) =>
      _db.writeTransaction((tx) async {
        final date = toIsoDate(day);
        // Dua perangkat yang sama-sama offline mendapat ID yang sama, jadi
        // server hanya menyimpan satu.
        final id = uuid.v5(_userId, 'daily_logs/$date');
        final now = DateTime.now().toUtc().toIso8601String();
        final row = await tx.getOptional(
          'SELECT id, plan_shown_at FROM daily_logs '
          'WHERE id = ? OR log_date = ?',
          [id, date],
        );
        if (row == null) {
          await tx.execute(
            'INSERT INTO daily_logs (id, user_id, log_date, plan_shown_at, '
            'created_at) VALUES (?, ?, ?, ?, ?)',
            [id, _userId, date, plan ? now : null, now],
          );
          return plan;
        }
        if (!plan || row['plan_shown_at'] != null) return false;
        await tx.execute(
          'UPDATE daily_logs SET plan_shown_at = ? WHERE id = ?',
          [now, row['id']],
        );
        return true;
      });
}

final dailyLogRepositoryProvider = FutureProvider<DailyLogRepository>((
  ref,
) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return DailyLogRepository(service.db, userId!);
}, retry: (_, _) => null);
