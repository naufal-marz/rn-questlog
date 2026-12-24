import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';
import 'task.dart';

/// Membaca dan mengubah tugas di database perangkat. Tidak pernah menunggu
/// internet; pengiriman ke server diurus PowerSync.
class TaskRepository {
  TaskRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  Stream<List<Task>> watchAll() => _db
      .watch('SELECT * FROM tasks ORDER BY created_at, id')
      .map((rows) => [for (final row in rows) Task.fromRow(row)]);

  Future<void> add(String title) {
    final now = DateTime.now();
    return _db.execute(
      'INSERT INTO tasks (id, user_id, title, planned_date, difficulty, '
      'position, reschedule_count, created_at) '
      "VALUES (uuid(), ?, ?, ?, 'easy', 0, 0, ?)",
      [_userId, title.trim(), _date(now), now.toUtc().toIso8601String()],
    );
  }

  Future<void> rename(String id, String title) => _db.execute(
    'UPDATE tasks SET title = ? WHERE id = ?',
    [title.trim(), id],
  );

  Future<void> setDone(String id, {required bool done}) => _db.execute(
    'UPDATE tasks SET completed_at = ? WHERE id = ?',
    [done ? DateTime.now().toUtc().toIso8601String() : null, id],
  );

  /// Sub-tugas ikut dihapus di sini, karena database di perangkat tidak
  /// menghapus data turunannya sendiri seperti di server.
  Future<void> delete(String id) => _db.writeTransaction((tx) async {
    await tx.execute('DELETE FROM subtasks WHERE task_id = ?', [id]);
    await tx.execute('DELETE FROM tasks WHERE id = ?', [id]);
  });

  /// Tanggal menurut jam perangkat, misalnya 2026-12-24.
  static String _date(DateTime day) => day.toIso8601String().substring(0, 10);
}

final taskRepositoryProvider = FutureProvider<TaskRepository>((ref) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return TaskRepository(service.db, userId!);
}, retry: (_, _) => null);

final tasksProvider = StreamProvider.autoDispose<List<Task>>((ref) async* {
  final repository = await ref.watch(taskRepositoryProvider.future);
  yield* repository.watchAll();
});
