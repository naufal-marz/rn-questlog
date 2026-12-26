import 'dart:async';

import 'package:rn_questlog/features/habit/habit.dart';
import 'package:rn_questlog/features/habit/habit_repository.dart';

/// Pengganti habit untuk tes tampilan. Aturan penyimpanannya diuji dengan
/// database sungguhan di habit_test.dart.
class FakeHabits implements HabitRepository {
  final habits = <Habit>[];
  final HabitMarks marks = {};
  final opened = <DateTime>{};
  final _changed = StreamController<void>.broadcast();

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changed.stream.map((_) => read());
  }

  @override
  Stream<List<Habit>> watchHabits() => _watch(() => [...habits]);

  @override
  Stream<HabitMarks> watchMarks() => _watch(
    () => {
      for (final MapEntry(:key, :value) in marks.entries) key: {...value},
    },
  );

  @override
  Stream<Set<DateTime>> watchOpened() => _watch(() => {...opened});

  Habit _from(String id, HabitDraft draft, DateTime start) => Habit(
    id: id,
    name: draft.name.trim(),
    icon: draft.icon,
    type: draft.type,
    categoryId: draft.categoryId,
    days: draft.type == HabitType.vow ? draft.days : everyDay,
    start: start,
  );

  @override
  Future<String> add(HabitDraft draft, {DateTime? start}) async {
    final id = 'habit-${habits.length}';
    habits.add(_from(id, draft, start ?? DateTime(2020)));
    _changed.add(null);
    return id;
  }

  @override
  Future<void> edit(String id, HabitDraft draft) async {
    final i = habits.indexWhere((habit) => habit.id == id);
    habits[i] = _from(id, draft, habits[i].start);
    _changed.add(null);
  }

  @override
  Future<void> delete(String id) async {
    habits.removeWhere((habit) => habit.id == id);
    marks.remove(id);
    _changed.add(null);
  }

  @override
  Future<void> mark(String habitId, DateTime day, HabitMark? mark) async {
    final days = marks[habitId] ??= {};
    mark == null ? days.remove(day) : days[day] = mark;
    _changed.add(null);
  }

  @override
  Future<void> settle() async {}
}
