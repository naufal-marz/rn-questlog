import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';

import 'fake_tasks.dart';

/// Pengganti database questline untuk tes tampilan. Tugasnya disimpan di
/// [FakeTasks] yang sama.
class FakeQuestlines implements QuestlineRepository {
  FakeQuestlines(this.data);

  final FakeTasks data;
  final sections = <Map<String, Object?>>[];
  var _nextId = 0;

  List<Questline> get all => [
    for (final row in data.questlines.values)
      Questline.fromRow(row, [
        for (final section in sections)
          if (section['questline_id'] == row['id'])
            QuestlineSection(
              id: section['id']! as String,
              name: section['name']! as String,
            ),
      ]),
  ];

  @override
  Stream<List<Questline>> watchAll() => data.watching(() => all);

  @override
  Future<String> create(QuestlineDraft draft) async {
    final id = 'q${_nextId++}';
    data.write(
      () => data.questlines[id] = {
        'id': id,
        'name': draft.name.trim(),
        'goal': draft.goal.trim().isEmpty ? null : draft.goal.trim(),
        'shape': draft.shape.name,
        'category_id': draft.categoryId,
        'icon': draft.icon,
        'due_date': draft.dueDate?.toIso8601String(),
      },
    );
    for (final section in draft.sections) {
      await addSection(id, section.name);
      final sectionId = sections.last['id']! as String;
      for (final task in section.tasks) {
        await data.add(
          task.title,
          difficulty: task.difficulty,
          dueDate: task.dueDate,
          categoryId: draft.categoryId,
          questlineId: id,
          sectionId: sectionId,
        );
      }
    }
    return id;
  }

  @override
  Future<void> edit(
    String id, {
    required String name,
    required String goal,
    required String? categoryId,
    required DateTime? dueDate,
    required String? icon,
  }) async => data.write(() {
    final before = data.questlines[id]!['category_id'];
    data.questlines[id]!
      ..['name'] = name
      ..['goal'] = goal
      ..['category_id'] = categoryId
      ..['icon'] = icon
      ..['due_date'] = dueDate?.toIso8601String();
    for (final row in data.tasks.values) {
      if (row['questline_id'] == id &&
          (row['category_id'] == null || row['category_id'] == before)) {
        row['category_id'] = categoryId;
      }
    }
  });

  @override
  Future<void> setDone(String id, {required bool done}) async => data.write(
    () => data.questlines[id]!['completed_at'] = done
        ? DateTime.now().toIso8601String()
        : null,
  );

  @override
  Future<void> delete(String id) async => data.write(() {
    data.questlines.remove(id);
    data.tasks.removeWhere((_, row) => row['questline_id'] == id);
    sections.removeWhere((row) => row['questline_id'] == id);
  });

  @override
  Future<void> addSection(String questlineId, String name) async => data.write(
    () => sections.add({
      'id': 'm${_nextId++}',
      'questline_id': questlineId,
      'name': name,
    }),
  );

  @override
  Future<void> renameSection(String id, String name) async => data.write(
    () => sections.firstWhere((row) => row['id'] == id)['name'] = name,
  );

  @override
  Future<void> reorderSections(List<String> ids) async => data.write(
    () => sections.sort(
      (a, b) =>
          ids.indexOf(a['id']! as String) - ids.indexOf(b['id']! as String),
    ),
  );

  @override
  Future<void> deleteSection(String id) async => data.write(() {
    data.tasks.removeWhere((_, row) => row['section_id'] == id);
    sections.removeWhere((row) => row['id'] == id);
  });
}
