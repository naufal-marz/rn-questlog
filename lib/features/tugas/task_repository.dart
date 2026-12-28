import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';
import 'package:sqlite_async/sqlite_async.dart' show SqliteWriteContext;

import '../../core/sync/sync_service.dart';
import '../../core/time/dates.dart';
import '../karakter/xp_repository.dart';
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

/// Fokus minggu, gabungan tugas dan questline. Boleh kosong.
const maxWeekFocus = 5;

/// Tugas baru yang ditambahkan sekaligus, misalnya dari Papan Quest.
typedef NewTask = ({
  String title,
  DateTime day,
  String? categoryId,
  Difficulty difficulty,
});

/// Membaca dan mengubah tugas di database perangkat. Tidak pernah menunggu
/// internet; pengiriman ke server diurus PowerSync.
class TaskRepository {
  TaskRepository(this._db, this._userId, {this.onQuest});

  /// Dipanggil saat sebuah centang memenuhi Daily Quest.
  final void Function()? onQuest;

  final PowerSyncDatabase _db;
  final String _userId;

  Stream<List<Task>> watchAll() => _db
      .watch(
        'SELECT t.*, s.done AS subtasks_done, s.total AS subtasks_total, '
        'q.name AS questline_name, q.shape AS questline_shape, '
        'q.icon AS questline_icon, '
        'x.amount AS earned_xp '
        'FROM tasks t LEFT JOIN questlines q ON q.id = t.questline_id '
        'LEFT JOIN ('
        'SELECT source_id, max(amount) AS amount FROM xp_events '
        "WHERE source_type = 'task' GROUP BY source_id"
        ') x ON x.source_id = t.id '
        'LEFT JOIN ('
        'SELECT task_id, count(*) AS total, count(completed_at) AS done '
        'FROM subtasks GROUP BY task_id'
        ') s ON s.task_id = t.id ORDER BY t.created_at, t.position, t.id',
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

  /// Hasilnya ID tugas barunya.
  Future<String> add(
    String title, {
    DateTime? plannedDate,
    DateTime? plannedWeek,
    DateTime? dueDate,
    String? categoryId,
    Priority? priority,
    Difficulty difficulty = Difficulty.easy,
    String? questlineId,
    String? sectionId,
  }) async {
    final id = uuid.v4();
    await _db.execute(
      'INSERT INTO tasks (id, user_id, title, planned_date, planned_week, '
      'due_date, category_id, priority, difficulty, questline_id, section_id, '
      'position, reschedule_count, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, $_nextPosition, 0, ?)',
      [
        id,
        _userId,
        title.trim(),
        _date(plannedDate),
        // Minggu hanya dipakai kalau harinya belum dipilih.
        plannedDate == null ? _date(plannedWeek) : null,
        _date(dueDate),
        categoryId,
        priority?.name,
        difficulty.name,
        questlineId,
        questlineId == null ? null : sectionId,
        questlineId,
        _now(),
      ],
    );
    return id;
  }

  /// Semuanya tersimpan, atau tidak sama sekali. Urutannya sesuai [tasks].
  Future<void> addAll(List<NewTask> tasks) => _db.writeTransaction((tx) async {
    final now = DateTime.now().toUtc();
    for (final (index, task) in tasks.indexed) {
      await tx.execute(
        'INSERT INTO tasks (id, user_id, title, planned_date, category_id, '
        'difficulty, position, reschedule_count, created_at) '
        'VALUES (uuid(), ?, ?, ?, ?, ?, 0, 0, ?)',
        [
          _userId,
          task.title,
          _date(task.day),
          task.categoryId,
          task.difficulty.name,
          now.add(Duration(milliseconds: index)).toIso8601String(),
        ],
      );
    }
  });

  /// Urutan paling akhir di questline-nya, atau 0 di luar questline.
  static const _nextPosition =
      '(SELECT coalesce(max(position), -1) + 1 FROM tasks '
      'WHERE questline_id = ?)';

  Future<void> rename(String id, String title) =>
      _set(id, 'title', title.trim());

  /// XP-nya ikut dicatat, atau ditarik lagi saat centangnya dibatalkan.
  Future<void> setDone(String id, {required bool done}) async {
    var quest = false;
    await _db.writeTransaction((tx) async {
      final row = await tx.getOptional(
        'SELECT completed_at FROM tasks WHERE id = ?',
        [id],
      );
      if (row == null || (row['completed_at'] != null) == done) return;
      await tx.execute('UPDATE tasks SET completed_at = ? WHERE id = ?', [
        done ? _now() : null,
        id,
      ]);
      final ledger = XpLedger(tx, _userId);
      if (done) {
        quest = await ledger.rewardTask(id);
      } else {
        await ledger.takeBackTask(id);
      }
    });
    // Sesudah transaksinya berhasil disimpan.
    if (quest) onQuest?.call();
  }

  Future<void> setNotes(String id, String notes) {
    final text = notes.trim();
    return _set(id, 'notes', text.isEmpty ? null : text);
  }

  /// Tenggat yang diganti ke hari ini atau sesudahnya, atau dihapus,
  /// membatalkan Terlewat.
  Future<void> setDueDate(String id, DateTime? day) =>
      _db.writeTransaction((tx) async {
        final open = day == null || !day.isBefore(today());
        await tx.execute(
          'UPDATE tasks SET due_date = ?'
          '${open ? ', missed_at = NULL' : ''} WHERE id = ?',
          [_date(day), id],
        );
      });

  /// Menandai tugas dibiarkan terlewat, atau membukanya lagi. Yang sudah
  /// selesai tidak bisa ditandai.
  Future<void> setMissed(String id, {required bool missed}) => missed
      ? _db.execute(
          'UPDATE tasks SET missed_at = ? WHERE id = ? '
          'AND completed_at IS NULL AND missed_at IS NULL',
          [_now(), id],
        )
      : _set(id, 'missed_at', null);

  Future<void> setPriority(String id, Priority? priority) =>
      _set(id, 'priority', priority?.name);

  Future<void> setDifficulty(String id, Difficulty difficulty) =>
      _set(id, 'difficulty', difficulty.name);

  Future<void> setCategory(String id, String? categoryId) =>
      _set(id, 'category_id', categoryId);

  /// Memasukkan tugas ke questline, atau mengeluarkannya kalau kosong. Tugas
  /// tanpa kategori mengikuti kategori questline-nya.
  Future<void> setQuestline(
    String id, {
    String? questlineId,
    String? sectionId,
  }) => _db.execute(
    'UPDATE tasks SET questline_id = ?, section_id = ?, '
    'position = $_nextPosition, '
    'category_id = coalesce(category_id, '
    '(SELECT category_id FROM questlines WHERE id = ?)) WHERE id = ?',
    [
      questlineId,
      questlineId == null ? null : sectionId,
      questlineId,
      questlineId,
      id,
    ],
  );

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
      _db.writeTransaction((tx) => _plan(tx, id, day: day));

  /// Menyimpan hasil Rencanakan Minggu sekaligus. Yang harinya kosong tetap
  /// tercatat untuk minggu [week].
  Future<void> planDays(DateTime week, Map<String, DateTime?> days) =>
      _db.writeTransaction((tx) async {
        for (final MapEntry(key: id, value: day) in days.entries) {
          await _plan(tx, id, day: day, week: week);
        }
      });

  /// Memutuskan nasib tugas yang belum selesai. [toWeek] masuk ke minggu
  /// [week] tanpa hari, [toLater] ke Belum dijadwalkan, [missed] dibiarkan
  /// terlewat, dan [remove] dihapus.
  Future<List<DeletedTask>> settle(
    DateTime week, {
    List<String> toWeek = const [],
    List<String> toLater = const [],
    List<String> missed = const [],
    List<String> remove = const [],
  }) => _db.writeTransaction((tx) async {
    for (final id in missed) {
      await tx.execute(
        'UPDATE tasks SET missed_at = ? WHERE id = ? '
        'AND completed_at IS NULL AND missed_at IS NULL',
        [_now(), id],
      );
    }
    for (final id in toWeek) {
      await _plan(tx, id, week: week);
    }
    for (final id in toLater) {
      await _plan(tx, id);
    }
    return [for (final id in remove) ?await _delete(tx, id)];
  });

  /// Menjadikan [ids] fokus minggu [week]. Fokus lain di minggu itu dilepas,
  /// dan yang belum punya rencana ikut masuk ke minggu itu. [questlines]
  /// dihitung bersama tugasnya.
  Future<void> setWeekFocus(
    DateTime week,
    List<String> ids, {
    List<String> questlines = const [],
    List<String> take = const [],
    List<String> drop = const [],
  }) {
    if (ids.length + questlines.length > maxWeekFocus) {
      throw ArgumentError.value(ids, 'ids', 'paling banyak $maxWeekFocus');
    }
    final date = _date(week);
    return _db.writeTransaction((tx) async {
      for (final (table, ids) in [('tasks', ids), ('questlines', questlines)]) {
        // Fokus yang terlewat tidak ikut ditawarkan di perencanaan, tetapi
        // tetap tercatat di Fokus Minggu.
        final keep = table == 'tasks'
            ? ' AND (missed_at IS NULL OR completed_at IS NOT NULL)'
            : '';
        await tx.execute(
          'UPDATE $table SET focus_week = NULL WHERE focus_week = ? '
          'AND id NOT IN (${List.filled(ids.length, '?').join(', ')})$keep',
          [date, ...ids],
        );
        for (final id in ids) {
          await tx.execute(
            'UPDATE $table SET focus_week = ? '
            'WHERE id = ? AND focus_week IS NOT ?',
            [date, id, date],
          );
        }
      }
      for (final id in ids) {
        // Fokus minggu ini yang harinya di minggu lain dibawa ke minggu ini.
        final row = await tx.getOptional(
          'SELECT planned_date FROM tasks '
          'WHERE id = ? AND completed_at IS NULL',
          [id],
        );
        final day = parseIsoDate(row?['planned_date']);
        if (day != null && mondayOf(day) != week) {
          await _plan(tx, id, week: week);
        }
        await tx.execute(
          'UPDATE tasks SET planned_week = ? WHERE id = ? '
          'AND planned_date IS NULL AND planned_week IS NOT ? '
          'AND completed_at IS NULL',
          [date, id, date],
        );
      }
      for (final id in take) {
        await _plan(tx, id, week: week);
      }
      for (final id in drop) {
        await _plan(tx, id);
      }
    });
  }

  /// Tanpa [day], tugasnya masuk ke minggu [week]. Tanpa keduanya, ke Belum
  /// dijadwalkan. Yang tidak berubah tidak ditulis ulang.
  static Future<void> _plan(
    SqliteWriteContext tx,
    String id, {
    DateTime? day,
    DateTime? week,
  }) async {
    final row = await tx.getOptional(
      'SELECT planned_date, planned_week, focus_date FROM tasks WHERE id = ?',
      [id],
    );
    if (row == null) return;
    final date = _date(day);
    final monday = day == null ? _date(week) : null;
    if (row['planned_date'] == date && row['planned_week'] == monday) return;

    final old =
        parseIsoDate(row['planned_date']) ?? parseIsoDate(row['planned_week']);
    final next = day ?? week;
    final later =
        old != null &&
        next != null &&
        // Dari "minggu itu" ke salah satu harinya bukan jadwal ulang.
        (row['planned_date'] == null
            ? mondayOf(next).isAfter(old)
            : next.isAfter(old));
    final focus = row['focus_date'];
    final unfocus = focus != null && focus != date;
    await tx.execute(
      'UPDATE tasks SET planned_date = ?, planned_week = ?'
      '${later ? ', reschedule_count = reschedule_count + 1' : ''}'
      '${unfocus ? ', focus_date = NULL, focus_order = NULL' : ''} '
      'WHERE id = ?',
      [date, monday, id],
    );
  }

  /// Sub-tugas ikut dihapus di sini, karena database di perangkat tidak
  /// menghapus data turunannya sendiri seperti di server. Hasilnya `null`
  /// kalau tugasnya sudah tidak ada.
  Future<DeletedTask?> delete(String id) =>
      _db.writeTransaction((tx) => _delete(tx, id));

  static Future<DeletedTask?> _delete(SqliteWriteContext tx, String id) async {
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
  }

  /// Mengembalikan tugas dan sub-tugasnya dengan ID yang sama.
  Future<void> restore(DeletedTask deleted) => restoreAll([deleted]);

  Future<void> restoreAll(List<DeletedTask> all) =>
      _db.writeTransaction((tx) async {
        for (final deleted in all) {
          // Questline atau milestone-nya bisa saja terhapus sementara itu.
          final home = await tx.getOptional(
            'SELECT q.id, s.id AS section FROM questlines q '
            'LEFT JOIN questline_sections s '
            'ON s.questline_id = q.id AND s.id = ? WHERE q.id = ?',
            [deleted._task['section_id'], deleted._task['questline_id']],
          );
          final (sql, values) = _insert('tasks', {
            ...deleted._task,
            'questline_id': home?['id'],
            'section_id': home?['section'],
          });
          await tx.execute(sql, values);
          for (final row in deleted._subtasks) {
            final (sql, values) = _insert('subtasks', row);
            await tx.execute(sql, values);
          }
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
  return TaskRepository(
    service.db,
    userId!,
    onQuest: () => ref.read(questEarnedProvider.notifier).mark(),
  );
}, retry: (_, _) => null);

final tasksProvider = StreamProvider.autoDispose<List<Task>>((ref) async* {
  // Unduhan pertama bisa dinyatakan selesai sesaat sebelum daftarnya ikut
  // diperbarui. Dengan dibaca ulang, daftar lama tidak dikira sudah lengkap.
  ref.listen(syncStateProvider, (old, next) {
    if (old?.value?.loaded == false && (next.value?.loaded ?? false)) {
      ref.invalidateSelf();
    }
  });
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
