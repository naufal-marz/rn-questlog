import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';
import '../../core/time/dates.dart';
import 'subtask.dart';
import 'task.dart';

/// Isi tugas yang baru dihapus, untuk tombol Urungkan.
class DeletedTask {
  const DeletedTask._(this._task, this._subtasks);

  final Map<String, Object?> _task;
  final List<Map<String, Object?>> _subtasks;
}

/// Paling banyak tugas yang bisa menjadi fokus dalam satu hari.
const maxFocus = 3;

/// Membaca dan mengubah tugas di database perangkat. Tidak pernah menunggu
/// internet; pengiriman ke server diurus PowerSync.
class TaskRepository {
  TaskRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  Stream<List<Task>> watchAll() => _db
      .watch(
        'SELECT t.*, s.done AS subtasks_done, s.total AS subtasks_total '
        'FROM tasks t LEFT JOIN ('
        'SELECT task_id, count(*) AS total, count(completed_at) AS done '
        'FROM subtasks GROUP BY task_id'
        ') s ON s.task_id = t.id ORDER BY t.created_at, t.id',
      )
      .map((rows) => [for (final row in rows) Task.fromRow(row)]);

  /// `null` kalau tugasnya sudah dihapus, misalnya dari perangkat lain.
  Stream<Task?> watch(String id) => _db
      .watch('SELECT * FROM tasks WHERE id = ?', parameters: [id])
      .map((rows) => rows.isEmpty ? null : Task.fromRow(rows.first));

  Stream<List<Subtask>> watchSubtasks(String taskId) => _db
      .watch(
        'SELECT * FROM subtasks WHERE task_id = ? '
        'ORDER BY position, created_at, id',
        parameters: [taskId],
      )
      .map((rows) => [for (final row in rows) Subtask.fromRow(row)]);

  Future<void> add(
    String title, {
    DateTime? plannedDate,
    DateTime? plannedWeek,
    DateTime? dueDate,
    String? categoryId,
    Difficulty difficulty = Difficulty.easy,
  }) => _db.execute(
    'INSERT INTO tasks (id, user_id, title, planned_date, planned_week, '
    'due_date, category_id, difficulty, position, reschedule_count, '
    'created_at) VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, 0, 0, ?)',
    [
      _userId,
      title.trim(),
      _date(plannedDate),
      // Minggu hanya dipakai kalau harinya belum dipilih.
      plannedDate == null ? _date(plannedWeek) : null,
      _date(dueDate),
      categoryId,
      difficulty.name,
      _now(),
    ],
  );

  Future<void> rename(String id, String title) =>
      _set(id, 'title', title.trim());

  Future<void> setDone(String id, {required bool done}) =>
      _set(id, 'completed_at', done ? _now() : null);

  Future<void> setNotes(String id, String notes) {
    final text = notes.trim();
    return _set(id, 'notes', text.isEmpty ? null : text);
  }

  Future<void> setDueDate(String id, DateTime? day) =>
      _set(id, 'due_date', _date(day));

  Future<void> setPriority(String id, Priority? priority) =>
      _set(id, 'priority', priority?.name);

  Future<void> setDifficulty(String id, Difficulty difficulty) =>
      _set(id, 'difficulty', difficulty.name);

  Future<void> setCategory(String id, String? categoryId) =>
      _set(id, 'category_id', categoryId);

  /// Menjadikan [ids] fokus di hari [day], sesuai urutannya. Fokus lain di
  /// hari itu dilepas.
  Future<void> setFocus(DateTime day, List<String> ids) {
    if (ids.length > maxFocus) {
      throw ArgumentError.value(ids, 'ids', 'paling banyak $maxFocus');
    }
    final date = _date(day);
    return _db.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE tasks SET focus_date = NULL, focus_order = NULL '
        'WHERE focus_date = ? '
        'AND id NOT IN (${List.filled(ids.length, '?').join(', ')})',
        [date, ...ids],
      );
      for (final (index, id) in ids.indexed) {
        await tx.execute(
          'UPDATE tasks SET focus_date = ?, focus_order = ? '
          'WHERE id = ? AND (focus_date IS NOT ? OR focus_order IS NOT ?)',
          [date, index + 1, id, date, index + 1],
        );
      }
    });
  }

  /// Memindahkan tugas ke hari yang lebih akhir dihitung sebagai jadwal ulang.
  /// Angkanya ditampilkan di Review Minggu. Tugas yang dipindah dari hari
  /// fokusnya tidak lagi menjadi fokus.
  Future<void> setPlannedDate(String id, DateTime? day) =>
      _db.writeTransaction((tx) async {
        final row = await tx.getOptional(
          'SELECT planned_date, focus_date FROM tasks WHERE id = ?',
          [id],
        );
        if (row == null) return;
        final old = parseIsoDate(row['planned_date']);
        final focus = row['focus_date'];
        final unfocus = focus != null && focus != _date(day);
        final later = old != null && day != null && day.isAfter(old);
        await tx.execute(
          'UPDATE tasks SET planned_date = ?, planned_week = NULL'
          '${later ? ', reschedule_count = reschedule_count + 1' : ''}'
          '${unfocus ? ', focus_date = NULL, focus_order = NULL' : ''} '
          'WHERE id = ?',
          [_date(day), id],
        );
      });

  /// Sub-tugas ikut dihapus di sini, karena database di perangkat tidak
  /// menghapus data turunannya sendiri seperti di server. Hasilnya `null`
  /// kalau tugasnya sudah tidak ada.
  Future<DeletedTask?> delete(String id) => _db.writeTransaction((tx) async {
    final task = await tx.getOptional('SELECT * FROM tasks WHERE id = ?', [id]);
    if (task == null) return null;
    final subtasks = await tx.getAll(
      'SELECT * FROM subtasks WHERE task_id = ?',
      [id],
    );
    await tx.execute('DELETE FROM subtasks WHERE task_id = ?', [id]);
    await tx.execute('DELETE FROM tasks WHERE id = ?', [id]);
    return DeletedTask._(
      {...task},
      [
        for (final row in subtasks) {...row},
      ],
    );
  });

  /// Mengembalikan tugas dan sub-tugasnya dengan ID yang sama.
  Future<void> restore(DeletedTask deleted) => _db.writeTransaction((tx) async {
    final (sql, values) = _insert('tasks', deleted._task);
    await tx.execute(sql, values);
    for (final row in deleted._subtasks) {
      final (sql, values) = _insert('subtasks', row);
      await tx.execute(sql, values);
    }
  });

  Future<void> addSubtask(String taskId, String title) => _db.execute(
    'INSERT INTO subtasks (id, user_id, task_id, title, position, created_at) '
    'SELECT uuid(), ?, ?, ?, coalesce(max(position), -1) + 1, ? '
    'FROM subtasks WHERE task_id = ?',
    [_userId, taskId, title.trim(), _now(), taskId],
  );

  Future<void> renameSubtask(String id, String title) => _db.execute(
    'UPDATE subtasks SET title = ? WHERE id = ?',
    [title.trim(), id],
  );

  Future<void> setSubtaskDone(String id, {required bool done}) => _db.execute(
    'UPDATE subtasks SET completed_at = ? WHERE id = ?',
    [done ? _now() : null, id],
  );

  Future<void> deleteSubtask(String id) =>
      _db.execute('DELETE FROM subtasks WHERE id = ?', [id]);

  /// [ids] adalah urutan barunya. Hanya baris yang berpindah yang diubah.
  Future<void> reorderSubtasks(List<String> ids) =>
      _db.writeTransaction((tx) async {
        for (final (position, id) in ids.indexed) {
          await tx.execute(
            'UPDATE subtasks SET position = ? WHERE id = ? AND position <> ?',
            [position, id, position],
          );
        }
      });

  /// [column] selalu ditulis di file ini, tidak pernah berasal dari pengguna.
  Future<void> _set(String id, String column, Object? value) =>
      _db.execute('UPDATE tasks SET $column = ? WHERE id = ?', [value, id]);

  /// `updated_at` tidak ikut, karena diisi server.
  static (String, List<Object?>) _insert(
    String table,
    Map<String, Object?> row,
  ) {
    final columns = [
      for (final MapEntry(:key, :value) in row.entries)
        if (key != 'updated_at' && value != null) key,
    ];
    return (
      'INSERT INTO $table (${columns.join(', ')}) '
          'VALUES (${List.filled(columns.length, '?').join(', ')})',
      [for (final column in columns) row[column]],
    );
  }

  static String? _date(DateTime? day) => day == null ? null : toIsoDate(day);

  static String _now() => DateTime.now().toUtc().toIso8601String();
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

final taskProvider = StreamProvider.autoDispose.family<Task?, String>((
  ref,
  id,
) async* {
  final repository = await ref.watch(taskRepositoryProvider.future);
  yield* repository.watch(id);
});

final subtasksProvider = StreamProvider.autoDispose
    .family<List<Subtask>, String>((ref, taskId) async* {
      final repository = await ref.watch(taskRepositoryProvider.future);
      yield* repository.watchSubtasks(taskId);
    });
