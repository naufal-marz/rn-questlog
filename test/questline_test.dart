import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/minggu/week_plan.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/questline/questline_view.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

/// Memakai database sungguhan di folder sementara, tanpa jaringan.
void main() {
  late Directory folder;
  late PowerSyncDatabase db;
  late QuestlineRepository questlines;
  late TaskRepository tasks;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('questlog-tes');
    db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
    await db.initialize();
    questlines = QuestlineRepository(db, 'akun-tes');
    tasks = TaskRepository(db, '3f0c8a52-6d1b-4b7e-9a57-0f4f4f1f2a11');
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  QuestlineDraft draft({QuestShape shape = QuestShape.staged}) =>
      QuestlineDraft()
        ..name = ' Skripsi '
        ..goal = 'Lulus sidang'
        ..categoryId = 'k1'
        ..shape = shape
        ..dueDate = DateTime(2027, 6, 30)
        ..sections = [
          DraftSection('Bab 1')
            ..tasks.addAll([DraftTask('Judul'), DraftTask('Jurnal')]),
          DraftSection('Bab 2')..tasks.add(DraftTask('Teori')),
          DraftSection('Sidang'),
        ];

  Future<List<QuestlineView>> read() async => questlineViews(
    await questlines.watchAll().first,
    await tasks.watchAll().first,
  );

  test('questline tersimpan bersama milestone dan tugasnya', () async {
    final id = await questlines.create(draft());
    final view = (await read()).single;
    expect(view.questline.id, id);
    expect(view.questline.name, 'Skripsi');
    expect(view.questline.dueDate, DateTime(2027, 6, 30));
    expect(
      [for (final s in view.sections) (s.section!.name, s.tasks.length)],
      [('Bab 1', 2), ('Bab 2', 1), ('Sidang', 0)],
    );
    expect(view.next!.title, 'Judul');
    expect(view.next!.questlineName, 'Skripsi');
    expect(view.next!.categoryId, 'k1');

    // Induknya harus dikirim lebih dulu, supaya server tidak menolak isinya.
    final tables = [
      for (final change in (await db.getCrudBatch())!.crud) change.table,
    ];
    expect(tables.first, 'questlines');
    expect(tables.sublist(1, 5), [
      'questline_sections',
      'tasks',
      'tasks',
      'questline_sections',
    ]);
  });

  test('langkah berikutnya pindah saat milestone selesai', () async {
    final id = await questlines.create(draft());
    var view = (await read()).single;
    for (final task in view.sections.first.tasks) {
      await tasks.setDone(task.id, done: true);
    }
    view = (await read()).single;
    expect(view.current!.section!.name, 'Bab 2');
    expect(view.next!.title, 'Teori');
    expect((view.done, view.total, view.percent), (2, 3, 67));

    await tasks.setDone(view.next!.id, done: true);
    view = (await read()).single;
    // Sidang masih kosong, jadi questline-nya belum bisa dianggap tuntas.
    expect(view.current!.section!.name, 'Sidang');
    expect(view.next, isNull);
    expect(view.isReadyToClose, isFalse);

    await questlines.deleteSection(view.current!.section!.id);
    expect((await read()).single.isReadyToClose, isTrue);
    await questlines.setDone(id, done: true);
    expect((await read()).single.questline.isDone, isTrue);
  });

  test('tugas bertahap baru muncul di Weekly setelah dikirim', () async {
    final day = today();
    final monday = mondayOf(day);
    await questlines.create(draft());
    List<String> unscheduled(List<Task> all) => [
      for (final task in WeekPlan.of(all, monday, day).unscheduled) task.title,
    ];
    expect(unscheduled(await tasks.watchAll().first), isEmpty);
    expect(focusChoices(await tasks.watchAll().first, monday), isEmpty);

    final send = (await read()).single.toSend(monday);
    expect([for (final task in send) task.title], ['Judul', 'Jurnal']);
    await tasks.settle(monday, toWeek: [for (final task in send) task.id]);
    expect(unscheduled(await tasks.watchAll().first), ['Judul', 'Jurnal']);
    expect((await read()).single.toSend(monday), isEmpty);
  });

  test(
    'tugas berbentuk daftar tidak memenuhi Weekly, tetapi bisa dipilih',
    () async {
      await questlines.create(draft(shape: QuestShape.list));
      final all = await tasks.watchAll().first;
      final monday = mondayOf(today());
      expect(WeekPlan.of(all, monday, today()).unscheduled, isEmpty);
      expect(focusChoices(all, monday), hasLength(3));
    },
  );

  test('menghapus questline menghapus semua isinya', () async {
    final id = await questlines.create(draft());
    await tasks.add('Lain');
    final view = (await read()).single;
    await tasks.addSubtask(view.next!.id, 'Langkah');
    await questlines.delete(id);
    expect(await read(), isEmpty);
    expect([for (final t in await tasks.watchAll().first) t.title], ['Lain']);
    for (final table in ['questline_sections', 'subtasks']) {
      expect(await db.getAll('SELECT id FROM $table'), isEmpty);
    }
  });

  test('milestone bisa ditambah, diurutkan, dan diganti namanya', () async {
    final id = await questlines.create(draft());
    await questlines.addSection(id, 'Revisi');
    var sections = (await read()).single.questline.sections;
    expect(sections.last.name, 'Revisi');
    await questlines.reorderSections([
      for (final section in sections.reversed) section.id,
    ]);
    await questlines.renameSection(sections.last.id, 'Perbaikan');
    sections = (await read()).single.questline.sections;
    expect(
      [for (final section in sections) section.name],
      ['Perbaikan', 'Sidang', 'Bab 2', 'Bab 1'],
    );
  });

  test('tugas baru masuk di urutan terakhir milestone-nya', () async {
    final id = await questlines.create(draft());
    final section = (await read()).single.questline.sections.first.id;
    await tasks.add('Revisi', questlineId: id, sectionId: section);
    await tasks.add('Bebas');
    final free = (await tasks.watchAll().first).firstWhere(
      (task) => task.title == 'Bebas',
    );
    await tasks.setQuestline(free.id, questlineId: id, sectionId: section);
    final view = (await read()).single;
    expect(
      [for (final task in view.sections.first.tasks) task.title],
      ['Judul', 'Jurnal', 'Revisi', 'Bebas'],
    );
    expect(view.sections.first.tasks.last.categoryId, 'k1');
  });

  test('tugas yang dipulihkan tidak menunjuk milestone yang hilang', () async {
    await questlines.create(draft());
    final view = (await read()).single;
    final deleted = await tasks.delete(view.next!.id);
    await questlines.deleteSection(view.sections.first.section!.id);
    await tasks.restore(deleted!);
    final task = (await read()).single.sections.last.tasks.single;
    expect((task.title, task.sectionId), ('Judul', null));
  });

  test('questline dan tugas berbagi batas lima fokus minggu', () async {
    final monday = mondayOf(today());
    final id = await questlines.create(draft());
    await tasks.add('Belanja');
    final task = (await tasks.watchAll().first).firstWhere(
      (task) => task.title == 'Belanja',
    );
    await tasks.setWeekFocus(monday, [task.id], questlines: [id]);
    expect(focusQuests(await read(), monday).single.questline.id, id);
    expect(
      () => tasks.setWeekFocus(
        monday,
        ['a', 'b', 'c'],
        questlines: ['d', 'e', 'f'],
      ),
      throwsArgumentError,
    );
    await tasks.setWeekFocus(monday, []);
    expect(focusQuests(await read(), monday), isEmpty);
  });

  test('ikon tersimpan dan ikut terbaca di tugasnya', () async {
    final id = await questlines.create(draft()..icon = 'school');
    var view = (await read()).single;
    expect(view.questline.icon, 'school');
    expect(view.next!.questlineIcon, 'school');

    await questlines.edit(
      id,
      name: 'Skripsi',
      goal: '',
      categoryId: 'k1',
      dueDate: null,
      icon: 'rocket',
    );
    view = (await read()).single;
    expect(view.next!.questlineIcon, 'rocket');
  });

  test(
    'kategori baru hanya diikuti tugas yang belum diganti sendiri',
    () async {
      final id = await questlines.create(draft());
      final all = (await read()).single.tasks.toList();
      await tasks.setCategory(all[0].id, 'sendiri');
      await tasks.setCategory(all[1].id, null);
      await tasks.add('Luar', categoryId: 'k1');

      Future<void> change(String? category) => questlines.edit(
        id,
        name: 'Skripsi',
        goal: '',
        categoryId: category,
        dueDate: null,
        icon: null,
      );
      Future<Map<String, String?>> categories() async => {
        for (final task in await tasks.watchAll().first)
          task.title: task.categoryId,
      };

      await change('k2');
      expect(await categories(), {
        'Judul': 'sendiri',
        'Jurnal': 'k2',
        'Teori': 'k2',
        'Luar': 'k1',
      });
      // Kategorinya dilepas: yang mengikuti ikut lepas.
      await change(null);
      expect(await categories(), {
        'Judul': 'sendiri',
        'Jurnal': null,
        'Teori': null,
        'Luar': 'k1',
      });
    },
  );

  test('questline dengan tenggat terdekat tampil lebih dulu', () async {
    final now = DateTime.now();
    for (final (name, due) in [
      ('Tanpa', null),
      ('Jauh', addDays(now, 30)),
      ('Dekat', addDays(now, 3)),
    ]) {
      await questlines.create(
        QuestlineDraft()
          ..name = name
          ..dueDate = due,
      );
    }
    expect(
      [for (final view in await read()) view.questline.name],
      ['Dekat', 'Jauh', 'Tanpa'],
    );
  });
}
