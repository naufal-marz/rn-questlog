import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

/// Memakai database sungguhan di folder sementara, tanpa jaringan.
void main() {
  late Directory folder;
  late PowerSyncDatabase db;
  late TaskRepository tasks;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('questlog-tes');
    db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
    await db.initialize();
    tasks = TaskRepository(db, 'akun-tes');
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  test('perubahan langsung terlihat tanpa jaringan', () async {
    final titles = tasks.watchAll().map(
      (all) => [for (final t in all) t.title],
    );
    final seen = expectLater(
      titles,
      emitsInOrder([
        <String>[],
        ['Belajar'],
        ['Belajar SQL'],
        <String>[],
      ]),
    );
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tasks.add('  Belajar  ');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final id = (await db.get('SELECT id FROM tasks'))['id'] as String;
    await tasks.rename(id, 'Belajar SQL');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tasks.delete(id);
    await seen;
  });

  test('hanya kolom yang berubah yang dikirim ke server', () async {
    await tasks.add('Belajar');
    final id = (await db.get('SELECT id FROM tasks'))['id'] as String;
    await (await db.getCrudBatch())!.complete();

    await tasks.setDone(id, done: true);
    final change = (await db.getCrudBatch())!.crud.single;
    expect(change.op, UpdateType.patch);
    expect(change.opData!.keys, ['completed_at']);
  });

  test('menghapus tugas ikut menghapus sub-tugasnya', () async {
    await tasks.add('Belajar');
    final id = (await db.get('SELECT id FROM tasks'))['id'] as String;
    await db.execute(
      'INSERT INTO subtasks (id, task_id, title) VALUES (uuid(), ?, ?)',
      [id, 'Bab 1'],
    );
    await tasks.delete(id);
    expect(await db.getAll('SELECT * FROM subtasks'), isEmpty);
  });

  test('jumlah tertunda dihitung, dan hilang setelah dibersihkan', () async {
    final sync = SyncService(db);
    for (final title in ['a', 'b', 'c']) {
      await tasks.add(title);
    }
    expect(await sync.pendingBeforeSignOut(), 3);

    await sync.clear();
    expect(await sync.pendingCount(), 0);
    expect(await db.getAll('SELECT * FROM tasks'), isEmpty);
  });
}
