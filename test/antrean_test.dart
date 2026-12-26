import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/sync/pending_change.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/habit/habit.dart';
import 'package:rn_questlog/features/habit/habit_repository.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

const _account = '00000000-0000-4000-8000-000000000001';

/// Daftar "Menunggu dikirim", dengan database sungguhan.
void main() {
  late Directory folder;
  late PowerSyncDatabase db;
  late TaskRepository tasks;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('questlog-tes');
    db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
    await db.initialize();
    tasks = TaskRepository(db, _account);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  Future<List<(String, ChangeKind, String?)>> changes() async => [
    for (final change in (await readPendingChanges(db)).changes)
      (change.table, change.kind, change.name),
  ];

  Future<void> sent() async {
    await (await db.getCrudBatch())!.complete();
  }

  test('beberapa perubahan pada tugas yang sama dihitung satu', () async {
    expect((await readPendingChanges(db)).count, 0);
    final id = await tasks.add('Laporan');
    await tasks.rename(id, 'Laporan akhir');
    await db.execute(
      "INSERT INTO subtasks (id, task_id, title) VALUES (uuid(), ?, 'Bab 1')",
      [id],
    );
    expect(await changes(), [('tasks', ChangeKind.added, 'Laporan akhir')]);

    await sent();
    expect((await readPendingChanges(db)).count, 0);
    // XP dan bonusnya ikut dengan tugasnya, tidak disebut sendiri.
    await tasks.setDone(id, done: true);
    expect(await changes(), [('tasks', ChangeKind.done, 'Laporan akhir')]);
    await tasks.setDone(id, done: false);
    expect(await changes(), [('tasks', ChangeKind.edited, 'Laporan akhir')]);
    await tasks.delete(id);
    expect(await changes(), [('tasks', ChangeKind.removed, null)]);
  });

  test('dibuat lalu dihapus lagi: tidak ada yang menunggu', () async {
    final id = await tasks.add('Salah ketik');
    await tasks.delete(id);
    expect((await readPendingChanges(db)).count, 0);
  });

  test('paling banyak lima nama, yang terbaru dulu', () async {
    for (var i = 1; i <= 7; i++) {
      await tasks.add('$i');
    }
    final pending = await readPendingChanges(db);
    expect(pending.count, 7);
    expect(
      [for (final change in pending.changes) change.name],
      ['7', '6', '5', '4', '3'],
    );
  });

  test('catatan habit dan class', () async {
    final habits = HabitRepository(db, _account);
    final id = await habits.add(
      HabitDraft(
        name: 'Membaca',
        type: HabitType.training,
        categoryId: 'k',
        days: everyDay,
      ),
    );
    await db.execute(
      "INSERT INTO profiles (id, character_name) VALUES (?, 'Arka')",
      [_account],
    );
    await sent();
    await habits.mark(id, today(), HabitMark.plus);
    await XpRepository(db, _account).choose(QuestClass.monk);
    final pending = (await readPendingChanges(db)).changes;
    expect(
      [for (final c in pending) (c.table, c.name, c.value)],
      [('profiles', null, 'monk'), ('habit_logs', 'Membaca', 'plus')],
    );
  });
}
