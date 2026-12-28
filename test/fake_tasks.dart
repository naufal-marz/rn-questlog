import 'dart:async';

import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/tugas/subtask.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

/// Pengganti database tugas untuk tes tampilan. Aturan datanya diuji dengan
/// database sungguhan di tugas_test.dart.
class FakeTasks implements TaskRepository {
  final tasks = <String, Map<String, Object?>>{};
  final steps = <String, Map<String, Object?>>{};

  /// Diisi lewat FakeQuestlines.
  final questlines = <String, Map<String, Object?>>{};
  final _changed = StreamController<void>.broadcast();
  var _nextId = 0;

  Stream<T> watching<T>(T Function() read) async* {
    yield read();
    yield* _changed.stream.map((_) => read());
  }

  void write(void Function() change) {
    change();
    _changed.add(null);
  }

  List<Task> get all => [
    for (final row in tasks.values)
      Task.fromRow({
        ...row,
        'questline_name': questlines[row['questline_id']]?['name'],
        'questline_shape': questlines[row['questline_id']]?['shape'],
        'questline_icon': questlines[row['questline_id']]?['icon'],
        'subtasks_total': stepsOf(row['id']! as String).length,
        'subtasks_done': stepsOf(row['id']! as String)
            .where((step) => step.isDone)
            .length,
      }),
  ];

  /// Tanpa [day], tugasnya untuk hari ini.
  String seed(String title, {DateTime? day, List<String> subtasks = const []}) {
    final id = 't${_nextId++}';
    write(
      () => tasks[id] = {
        'id': id,
        'title': title,
        'difficulty': 'easy',
        'planned_date': (day ?? today()).toIso8601String(),
      },
    );
    for (final step in subtasks) {
      unawaited(addSubtask(id, step));
    }
    return id;
  }

  @override
  Stream<List<Task>> watchAll() => watching(() => all);

  @override
  Stream<Task?> watch(String id) => watching(
    () => switch (tasks[id]) {
      final row? => Task.fromRow(row),
      null => null,
    },
  );

  List<Subtask> stepsOf(String taskId) => [
    for (final row in steps.values)
      if (row['task_id'] == taskId) Subtask.fromRow(row),
  ];

  @override
  Stream<List<Subtask>> watchSubtasks(String taskId) =>
      watching(() => stepsOf(taskId));

  @override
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
    final id = 't${_nextId++}';
    write(
      () => tasks[id] = {
        'id': id,
        'title': title,
        'planned_date': plannedDate?.toIso8601String(),
        'planned_week': plannedWeek?.toIso8601String(),
        'due_date': dueDate?.toIso8601String(),
        'category_id': categoryId,
        'priority': priority?.name,
        'difficulty': difficulty.name,
        'questline_id': questlineId,
        'section_id': sectionId,
        'position': tasks.length,
      },
    );
    return id;
  }

  @override
  Future<void> addAll(List<NewTask> tasks) async {
    for (final task in tasks) {
      await add(
        task.title,
        plannedDate: task.day,
        categoryId: task.categoryId,
        difficulty: task.difficulty,
      );
    }
  }

  Future<void> _set(String id, String column, Object? value) async =>
      write(() => tasks[id]![column] = value);

  @override
  Future<void> rename(String id, String title) => _set(id, 'title', title);

  @override
  final void Function()? onQuest = null;

  @override
  Future<void> setDone(String id, {required bool done}) =>
      _set(id, 'completed_at', done ? DateTime.now().toIso8601String() : null);

  @override
  Future<void> setFocus(DateTime day, List<String> ids) async => write(() {
    for (final row in tasks.values) {
      final order = ids.indexOf(row['id']! as String);
      row['focus_date'] = order < 0 ? null : day.toIso8601String();
      row['focus_order'] = order < 0 ? null : order + 1;
    }
  });

  @override
  Future<void> setNotes(String id, String notes) =>
      _set(id, 'notes', notes.trim().isEmpty ? null : notes.trim());

  @override
  Future<void> setPlannedDate(String id, DateTime? day) async =>
      write(() => _plan(id, day, null));

  void _plan(String id, DateTime? day, DateTime? week) {
    tasks[id]!['planned_date'] = day?.toIso8601String();
    tasks[id]!['planned_week'] = day == null ? week?.toIso8601String() : null;
  }

  @override
  Future<void> planDays(DateTime week, Map<String, DateTime?> days) async =>
      write(() => days.forEach((id, day) => _plan(id, day, week)));

  @override
  Future<List<DeletedTask>> settle(
    DateTime week, {
    List<String> toWeek = const [],
    List<String> toLater = const [],
    List<String> missed = const [],
    List<String> remove = const [],
  }) async {
    write(() {
      for (final id in missed) {
        tasks[id]!['missed_at'] = DateTime.now().toIso8601String();
      }
      for (final id in toWeek) {
        _plan(id, null, week);
      }
      for (final id in toLater) {
        _plan(id, null, null);
      }
    });
    return [for (final id in remove) ?await delete(id)];
  }

  @override
  Future<void> setWeekFocus(
    DateTime week,
    List<String> ids, {
    List<String> questlines = const [],
    List<String> take = const [],
    List<String> drop = const [],
  }) async => write(() {
    final date = week.toIso8601String();
    for (final MapEntry(key: id, value: row) in tasks.entries) {
      if (row['focus_week'] == date && row['missed_at'] == null) {
        row['focus_week'] = null;
      }
      if (!ids.contains(id)) continue;
      row['focus_week'] = date;
      final day = DateTime.tryParse(row['planned_date'] as String? ?? '');
      if (day != null && row['completed_at'] == null && mondayOf(day) != week) {
        _plan(id, null, week);
      }
      if (row['planned_date'] == null) row['planned_week'] = date;
    }
    for (final MapEntry(key: id, value: row) in this.questlines.entries) {
      if (row['focus_week'] == date) row['focus_week'] = null;
      if (questlines.contains(id)) row['focus_week'] = date;
    }
    for (final id in take) {
      _plan(id, null, week);
    }
    for (final id in drop) {
      _plan(id, null, null);
    }
  });

  @override
  Future<void> setDueDate(String id, DateTime? day) async => write(() {
    tasks[id]!['due_date'] = day?.toIso8601String();
    if (day == null || !day.isBefore(today())) tasks[id]!['missed_at'] = null;
  });

  @override
  Future<void> setMissed(String id, {required bool missed}) =>
      _set(id, 'missed_at', missed ? DateTime.now().toIso8601String() : null);

  @override
  Future<void> setPriority(String id, Priority? priority) =>
      _set(id, 'priority', priority?.name);

  @override
  Future<void> setDifficulty(String id, Difficulty difficulty) =>
      _set(id, 'difficulty', difficulty.name);

  @override
  Future<void> setCategory(String id, String? categoryId) =>
      _set(id, 'category_id', categoryId);

  @override
  Future<void> setQuestline(
    String id, {
    String? questlineId,
    String? sectionId,
  }) async => write(() {
    tasks[id]!['questline_id'] = questlineId;
    tasks[id]!['section_id'] = sectionId;
  });

  @override
  Future<DeletedTask?> delete(String id) async {
    if (!tasks.containsKey(id)) return null;
    late final _Deleted deleted;
    write(() {
      deleted = _Deleted(tasks.remove(id)!, {
        for (final MapEntry(:key, :value) in steps.entries)
          if (value['task_id'] == id) key: value,
      });
      steps.removeWhere((key, _) => deleted.steps.containsKey(key));
    });
    return deleted;
  }

  @override
  Future<void> restore(DeletedTask deleted) => restoreAll([deleted]);

  @override
  Future<void> restoreAll(List<DeletedTask> all) async => write(() {
    for (final deleted in all.cast<_Deleted>()) {
      tasks[deleted.task['id']! as String] = deleted.task;
      steps.addAll(deleted.steps);
    }
  });

  @override
  Future<void> addSubtask(String taskId, String title) async {
    final id = 's${_nextId++}';
    write(() => steps[id] = {'id': id, 'task_id': taskId, 'title': title});
  }

  @override
  Future<void> renameSubtask(String id, String title) async =>
      write(() => steps[id]!['title'] = title);

  @override
  Future<void> setSubtaskDone(String id, {required bool done}) async =>
      write(() => steps[id]!['completed_at'] = done ? 'x' : null);

  @override
  Future<void> deleteSubtask(String id) async => write(() => steps.remove(id));

  @override
  Future<void> reorderSubtasks(List<String> ids) async => write(() {
    final moved = {for (final id in ids) id: steps.remove(id)!};
    steps.addAll(moved);
  });
}

class _Deleted implements DeletedTask {
  const _Deleted(this.task, this.steps);

  final Map<String, Object?> task;
  final Map<String, Map<String, Object?>> steps;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
