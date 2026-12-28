import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/game/daily_quest.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

/// Memakai database sungguhan di folder sementara, tanpa jaringan.
const account = '3f0c8a52-6d1b-4b7e-9a57-0f4f4f1f2a11';

void main() {
  late Directory folder;
  late PowerSyncDatabase db;
  late TaskRepository tasks;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('questlog-tes');
    db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
    await db.initialize();
    tasks = TaskRepository(db, account);
  });

  tearDown(() async {
    await db.close();
    await folder.delete(recursive: true);
  });

  /// Menunggu kabar berikutnya dari [stream] dan memeriksa isinya. Perubahan
  /// berikutnya baru dibuat sesudahnya, jadi tesnya tidak bergantung pada
  /// seberapa cepat komputer yang menjalankannya.
  Future<void> expectNext<T>(StreamIterator<T> stream, T expected) async {
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, expected);
  }

  test('perubahan langsung terlihat tanpa jaringan', () async {
    final titles = StreamIterator(
      tasks.watchAll().map((all) => [for (final t in all) t.title]),
    );
    await expectNext(titles, <String>[]);
    await tasks.add('  Belajar  ');
    await expectNext(titles, ['Belajar']);
    final id = (await db.get('SELECT id FROM tasks'))['id'] as String;
    await tasks.rename(id, 'Belajar SQL');
    await expectNext(titles, ['Belajar SQL']);
    await tasks.delete(id);
    await expectNext(titles, <String>[]);
    await titles.cancel();
  });

  test('hanya kolom yang berubah yang dikirim ke server', () async {
    await tasks.add('Belajar');
    final id = (await db.get('SELECT id FROM tasks'))['id'] as String;
    await (await db.getCrudBatch())!.complete();

    await tasks.rename(id, 'Belajar SQL');
    final change = (await db.getCrudBatch())!.crud.single;
    expect(change.op, UpdateType.patch);
    expect(change.opData!.keys, ['title']);
  });

  group('XP', () {
    Future<String> add(
      String title, {
      Difficulty difficulty = Difficulty.easy,
      String? categoryId,
    }) => tasks.add(title, difficulty: difficulty, categoryId: categoryId);
    Future<List<(String, int)>> events() async => [
      for (final row in await db.getAll(
        'SELECT * FROM xp_events ORDER BY created_at, source_type DESC',
      ))
        (row['source_type']! as String, row['amount']! as int),
    ];

    test('dicatat bersama centangnya, dan ditarik lagi', () async {
      final id = await add('Laporan', difficulty: Difficulty.medium);
      await (await db.getCrudBatch())!.complete();
      await tasks.setDone(id, done: true);
      // Satu transaksi, jadi server juga menerima keduanya bersama.
      final sent = (await db.getNextCrudTransaction())!.crud;
      expect([for (final change in sent) change.table], ['tasks', 'xp_events']);
      expect(sent.first.opData!.keys, ['completed_at']);
      expect(sent.last.opData!['earned_on'], toIsoDate(today()));
      expect((await tasks.watchAll().first).single.earnedXp, 25);

      // Dicentang dua kali tidak menambah apa pun.
      await tasks.setDone(id, done: true);
      expect(await events(), [('task', 25)]);
      // Kesulitannya diubah setelah selesai: XP-nya tetap.
      await tasks.setDifficulty(id, Difficulty.hard);
      expect((await tasks.watchAll().first).single.earnedXp, 25);

      await tasks.setDone(id, done: false);
      expect(await events(), isEmpty);
      expect((await tasks.watchAll().first).single.earnedXp, isNull);
      await tasks.setDone(id, done: true);
      expect(await events(), [('task', 50)]);
    });

    test('tugas ketiga memberi bonus Daily Quest', () async {
      final ids = [
        for (final t in ['a', 'b', 'c']) await add(t),
      ];
      for (final id in ids) {
        await tasks.setDone(id, done: true);
      }
      expect((await events()).map((e) => e.$2), containsAll([10, 30]));
      expect(await events(), hasLength(4));
      await tasks.setDone(ids.first, done: false);
      expect(await events(), [('task', 10), ('task', 10)]);
    });

    test('kabar bonus hanya dari centang di perangkat ini', () async {
      var earned = 0;
      final local = TaskRepository(db, account, onQuest: () => earned++);
      final ids = [
        for (final t in ['a', 'b', 'c', 'd']) await add(t),
      ];
      await local.setDone(ids[0], done: true);
      await local.setDone(ids[1], done: true);
      expect(earned, 0);
      await local.setDone(ids[2], done: true);
      expect(earned, 1);
      // Tugas keempat dan centang yang sama tidak mengabarkan lagi.
      await local.setDone(ids[3], done: true);
      await local.setDone(ids[2], done: true);
      expect(earned, 1);
    });

    test('bonus class, dan batas harian', () async {
      await db.execute("INSERT INTO profiles (id, class) VALUES ('p', 'monk')");
      await db.execute(
        "INSERT INTO categories (id, class) VALUES ('k', 'monk')",
      );
      for (var i = 0; i < 4; i++) {
        final id = await add(
          '$i',
          difficulty: Difficulty.hard,
          categoryId: 'k',
        );
        await tasks.setDone(id, done: true);
      }
      final amounts = [
        for (final (source, amount) in await events())
          if (source == 'task') amount,
      ];
      expect(amounts, [60, 60, 60, 20]);
    });

    test('menghapus tugas yang selesai tidak menarik XP-nya', () async {
      final id = await add('Laporan');
      await tasks.setDone(id, done: true);
      await tasks.delete(id);
      expect(await events(), [('task', 10)]);
    });

    test('selesai sebelum ada XP: tidak ada yang ditarik', () async {
      final id = await add('Lama');
      await db.execute(
        "UPDATE tasks SET completed_at = '2026-12-20T03:00:00Z'",
      );
      expect((await tasks.watchAll().first).single.earnedXp, isNull);
      await tasks.setDone(id, done: false);
      expect(await events(), isEmpty);
    });

    test(
      'dua perangkat offline: ID-nya sama, dan bonusnya dilengkapi',
      () async {
        final ids = [
          for (final t in ['a', 'b', 'c']) await add(t),
        ];
        for (final id in ids) {
          await tasks.setDone(id, done: true);
        }
        final before = await db.getAll('SELECT id FROM xp_events ORDER BY id');
        final xp = XpRepository(db, account);
        // Seperti setelah dua perangkat masing-masing menyelesaikan sebagian.
        await db.execute(
          "DELETE FROM xp_events WHERE source_type = 'daily_quest'",
        );
        final missing = missingQuests(await xp.watchEvents().first);
        expect(missing.single.day, today());
        await xp.addQuests(missing);
        await xp.addQuests(missing);
        expect(await db.getAll('SELECT id FROM xp_events ORDER BY id'), before);
        expect(missingQuests(await xp.watchEvents().first), isEmpty);
      },
    );

    test('profil: tanpa class berarti Novice', () async {
      final xp = XpRepository(db, account);
      expect((await xp.watchProfile().first).name, '');
      await db.execute(
        "INSERT INTO profiles (id, character_name, class) "
        "VALUES ('p', 'Arka', 'novice')",
      );
      expect(await xp.watchProfile().first, (name: 'Arka', questClass: null));
    });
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

  Future<Map<String, Object?>> only(String table) =>
      db.get('SELECT * FROM $table');

  test('semua isian Tambah Cepat tersimpan', () async {
    await tasks.add(
      'Laporan',
      plannedDate: DateTime(2026, 12, 25),
      plannedWeek: DateTime(2026, 12, 21),
      dueDate: DateTime(2027, 1, 6),
      categoryId: 'kuliah',
      difficulty: Difficulty.hard,
    );
    final task = (await tasks.watchAll().first).single;
    expect(task.plannedDate, DateTime(2026, 12, 25));
    expect(task.plannedWeek, isNull); // harinya sudah dipilih
    expect(task.dueDate, DateTime(2027, 1, 6));
    expect(task.categoryId, 'kuliah');
    expect(task.difficulty, Difficulty.hard);
  });

  test('quest dari paket tersimpan sesuai urutannya', () async {
    final day = DateTime(2026, 12, 28);
    await tasks.addAll([
      for (final title in ['C', 'A', 'B'])
        (
          title: title,
          day: day,
          categoryId: null,
          difficulty: Difficulty.medium,
        ),
    ]);
    final all = await tasks.watchAll().first;
    expect([for (final task in all) task.title], ['C', 'A', 'B']);
    expect(all.first.plannedDate, day);
    expect(all.first.difficulty, Difficulty.medium);
  });

  test('dari Weekly, tugas masuk ke minggu itu tanpa hari', () async {
    await tasks.add('Laporan', plannedWeek: DateTime(2026, 12, 21));
    final task = (await tasks.watchAll().first).single;
    expect(task.plannedDate, isNull);
    expect(task.plannedWeek, DateTime(2026, 12, 21));

    await tasks.setPlannedDate(task.id, DateTime(2026, 12, 23));
    final planned = (await tasks.watch(task.id).first)!;
    expect(planned.plannedDate, DateTime(2026, 12, 23));
    expect(planned.plannedWeek, isNull);
    // Memilih hari untuk pertama kali bukan jadwal ulang.
    expect((await only('tasks'))['reschedule_count'], 0);
  });

  Future<Map<String, Object?>> row(String title) =>
      db.get('SELECT * FROM tasks WHERE title = ?', [title]);
  Future<String> idOf(String title) async =>
      (await row(title))['id']! as String;
  final monday = DateTime(2026, 12, 21);
  final nextWeek = DateTime(2026, 12, 28);

  test('sisa minggu: dibawa, disimpan, dihapus, lalu diurungkan', () async {
    await tasks.add('Bawa', plannedDate: DateTime(2026, 12, 23));
    await tasks.add('Simpan', plannedWeek: monday);
    await tasks.add('Hapus', plannedDate: monday, priority: Priority.high);
    final gone = await idOf('Hapus');
    await tasks.addSubtask(gone, 'Langkah');

    final deleted = await tasks.settle(
      nextWeek,
      toWeek: [await idOf('Bawa')],
      toLater: [await idOf('Simpan')],
      remove: [gone, 'sudah tidak ada'],
    );
    final bring = await row('Bawa');
    expect(bring['planned_date'], isNull);
    expect(bring['planned_week'], '2026-12-28');
    expect(bring['reschedule_count'], 1);
    final keep = await row('Simpan');
    expect(keep['planned_week'], isNull);
    expect(keep['reschedule_count'], 0);
    expect(await db.getAll('SELECT * FROM subtasks'), isEmpty);

    expect(deleted, hasLength(1));
    await tasks.restoreAll(deleted);
    expect((await row('Hapus'))['priority'], 'high');
    expect(await db.getAll('SELECT * FROM subtasks'), hasLength(1));
  });

  test('menyebar ke hari: dari minggunya sendiri bukan jadwal ulang', () async {
    await tasks.add('A', plannedWeek: monday);
    await tasks.add('B', plannedDate: DateTime(2026, 12, 22));
    await tasks.add('C', plannedDate: DateTime(2026, 12, 22));
    await tasks.planDays(monday, {
      await idOf('A'): DateTime(2026, 12, 24),
      await idOf('B'): DateTime(2026, 12, 25),
      await idOf('C'): null,
    });
    final [a, b, c] = [await row('A'), await row('B'), await row('C')];
    expect(a['planned_date'], '2026-12-24');
    expect(a['planned_week'], isNull);
    expect(a['reschedule_count'], 0);
    expect(b['reschedule_count'], 1);
    expect(c['planned_date'], isNull);
    expect(c['planned_week'], '2026-12-21');
    expect(c['reschedule_count'], 0);

    // Dari minggu lama ke hari di minggu berikutnya: dijadwalkan ulang.
    await tasks.planDays(nextWeek, {await idOf('C'): nextWeek});
    expect((await row('C'))['reschedule_count'], 1);
  });

  test('fokus minggu: yang lama dilepas, yang tanpa rencana ikut', () async {
    await tasks.add('A');
    await tasks.add('B', plannedDate: DateTime(2026, 12, 24));
    await tasks.add('C');
    final [a, b, c] = [await idOf('A'), await idOf('B'), await idOf('C')];
    await tasks.setWeekFocus(monday, [a, b]);
    expect((await row('A'))['planned_week'], '2026-12-21');
    expect((await row('B'))['planned_week'], isNull);
    await (await db.getCrudBatch())!.complete();

    // Hanya yang berubah yang dikirim.
    await tasks.setWeekFocus(monday, [b, c]);
    expect((await row('A'))['focus_week'], isNull);
    final changed = {for (final e in (await db.getCrudBatch())!.crud) e.id};
    expect(changed, {a, c});
    expect(
      () => tasks.setWeekFocus(monday, [a, b, c, 'd', 'e', 'f']),
      throwsArgumentError,
    );
  });

  test('hanya mundur ke hari yang lebih akhir dihitung jadwal ulang', () async {
    await tasks.add('Belajar', plannedDate: DateTime(2026, 12, 24));
    final id = (await only('tasks'))['id']! as String;
    Future<Object?> moveTo(DateTime? day) async {
      await tasks.setPlannedDate(id, day);
      return (await only('tasks'))['reschedule_count'];
    }

    expect(await moveTo(DateTime(2026, 12, 26)), 1);
    expect(await moveTo(DateTime(2026, 12, 25)), 1);
    expect(await moveTo(null), 1);
    expect(await moveTo(DateTime(2026, 12, 31)), 1);
    expect(await moveTo(DateTime(2027)), 2);
  });

  test('rincian bisa diubah dan dikosongkan lagi', () async {
    await tasks.add('Belajar');
    final id = (await only('tasks'))['id']! as String;
    await tasks.setPriority(id, Priority.high);
    await tasks.setDifficulty(id, Difficulty.medium);
    await tasks.setDueDate(id, DateTime(2026, 12, 31));
    await tasks.setCategory(id, 'kerja');
    await tasks.setNotes(id, '  Bab 1  ');
    var task = (await tasks.watch(id).first)!;
    expect(task.priority, Priority.high);
    expect(task.difficulty, Difficulty.medium);
    expect(task.dueDate, DateTime(2026, 12, 31));
    expect(task.categoryId, 'kerja');
    expect(task.notes, 'Bab 1');

    await tasks.setPriority(id, null);
    await tasks.setDueDate(id, null);
    await tasks.setCategory(id, null);
    await tasks.setNotes(id, ' ');
    task = (await tasks.watch(id).first)!;
    expect([
      task.priority,
      task.dueDate,
      task.categoryId,
      task.notes,
    ], everyElement(isNull));
  });

  test('urutan sub-tugas bisa diubah', () async {
    await tasks.add('Belajar');
    final id = (await only('tasks'))['id']! as String;
    for (final title in ['a', 'b', 'c']) {
      await tasks.addSubtask(id, title);
    }
    final steps = await tasks.watchSubtasks(id).first;
    expect([for (final s in steps) s.title], ['a', 'b', 'c']);
    await (await db.getCrudBatch())!.complete();

    await tasks.reorderSubtasks([steps[1].id, steps[0].id, steps[2].id]);
    expect(
      [for (final s in await tasks.watchSubtasks(id).first) s.title],
      ['b', 'a', 'c'],
    );
    // Hanya dua baris yang berpindah yang dikirim ke server.
    expect((await db.getCrudBatch())!.crud, hasLength(2));
  });

  test('Urungkan mengembalikan tugas dan sub-tugas dengan utuh', () async {
    await tasks.add('Belajar', plannedDate: DateTime(2026, 12, 24));
    final id = (await only('tasks'))['id']! as String;
    await tasks.setNotes(id, 'Bab 1');
    await tasks.addSubtask(id, 'a');
    await tasks.addSubtask(id, 'b');
    final first = (await tasks.watchSubtasks(id).first).first;
    await tasks.setSubtaskDone(first.id, done: true);
    final task = await only('tasks');
    final steps = await db.getAll('SELECT * FROM subtasks ORDER BY position');

    final deleted = await tasks.delete(id);
    expect(await db.getAll('SELECT * FROM tasks'), isEmpty);
    await tasks.restore(deleted!);
    expect(await only('tasks'), task);
    expect(await db.getAll('SELECT * FROM subtasks ORDER BY position'), steps);
    // Tugasnya harus sampai di server sebelum sub-tugasnya.
    final sent = (await db.getCrudBatch())!.crud;
    expect(
      [for (final c in sent.skip(sent.length - 3)) c.table],
      ['tasks', 'subtasks', 'subtasks'],
    );
  });

  test(
    'menghapus tugas yang sudah tidak ada tidak berakibat apa pun',
    () async {
      expect(await tasks.delete('tidak-ada'), isNull);
    },
  );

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

  group('fokus', () {
    final day = DateTime(2026, 12, 24);

    // ID-nya sesuai urutan [titles]. Urutan daftar tugas tidak bisa dipakai:
    // dua tugas bisa tercatat pada waktu yang persis sama.
    Future<List<String>> addAll(List<String> titles) async => [
      for (final title in titles) await tasks.add(title, plannedDate: day),
    ];

    Future<Map<String, int?>> focus() async => {
      for (final task in await tasks.watchAll().first)
        if (task.focusDate == day) task.title: task.focusOrder,
    };

    test('mengikuti urutan pilihan, dan yang lama dilepas', () async {
      final [a, b, c, d] = await addAll(['A', 'B', 'C', 'D']);
      await tasks.setFocus(day, [c, a, b]);
      expect(await focus(), {'C': 1, 'A': 2, 'B': 3});
      await tasks.setFocus(day, [d, a]);
      expect(await focus(), {'D': 1, 'A': 2});
      await tasks.setFocus(day, []);
      expect(await focus(), isEmpty);
    });

    test('lebih dari tiga ditolak', () async {
      final ids = await addAll(['A', 'B', 'C', 'D']);
      expect(() => tasks.setFocus(day, ids), throwsArgumentError);
      expect(await focus(), isEmpty);
    });

    test('fokus yang tidak berubah tidak dikirim ulang', () async {
      final [a, b] = await addAll(['A', 'B']);
      await tasks.setFocus(day, [a]);
      await (await db.getCrudBatch())!.complete();
      await tasks.setFocus(day, [a, b]);
      expect((await db.getCrudBatch())!.crud.single.id, b);
    });

    test('dipindah ke hari lain: bukan fokus lagi', () async {
      final [a, b] = await addAll(['A', 'B']);
      await tasks.setFocus(day, [a, b]);
      await tasks.setPlannedDate(a, DateTime(2026, 12, 25));
      await tasks.setPlannedDate(b, day);
      expect(await focus(), {'B': 2});
    });
  });

  test('daftar tugas membawa hitungan sub-tugasnya', () async {
    await tasks.add('Skripsi');
    final id = (await tasks.watchAll().first).single.id;
    await tasks.addSubtask(id, 'Bab 1');
    await tasks.addSubtask(id, 'Bab 2');
    final step = (await tasks.watchSubtasks(id).first).first;

    // Dicentang di Detail Tugas, dan daftarnya ikut berubah.
    final counts = StreamIterator(
      tasks.watchAll().map(
        (all) => (all.single.subtasksDone, all.single.subtasksTotal),
      ),
    );
    await expectNext(counts, (0, 2));
    await tasks.setSubtaskDone(step.id, done: true);
    await expectNext(counts, (1, 2));
    await counts.cancel();
  });

  // Batasnya dibuat longgar (2 detik), supaya kabar pertama pasti datang
  // sebelum batas itu walau komputernya lambat.
  const offlineAfter = Duration(seconds: 2);

  test('baru tersambung: "menyambung" dulu, baru offline', () async {
    final sync = SyncService(db, offlineAfter: offlineAfter);
    final states = sync.watchState().map((s) => (s.connecting, s.offline));
    await expectLater(states, emitsThrough((true, false)));
    await Future<void>.delayed(offlineAfter);
    expect((await sync.watchState().first).offline, isTrue);
  });

  test('kabar offline datang sendiri setelah batas waktunya', () async {
    final sync = SyncService(db, offlineAfter: offlineAfter);
    await expectLater(
      sync.watchState().map((state) => state.offline),
      emitsInOrder([false, emitsThrough(true)]),
    );
  });
}
