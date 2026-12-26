import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/habit/habit.dart';
import 'package:rn_questlog/features/habit/habit_repository.dart';
import 'package:rn_questlog/game/habit_history.dart';

const account = '3f0c8a52-6d1b-4b7e-9a57-0f4f4f1f2a11';
const plus = HabitMark.plus;
const minus = HabitMark.minus;

void main() {
  group('aturan', () {
    // Hari Jumat.
    final day = DateTime(2026, 12, 25);

    /// [marks] dan [opened] ditulis menurut berapa hari yang lalu.
    HabitHistory history(
      HabitType type,
      Map<int, HabitMark> marks, {
      Set<int> days = everyDay,
      Set<int> opened = const {},
      int age = 60,
    }) => HabitHistory(
      habit: Habit(
        id: 'a',
        name: 'Tes',
        icon: 'star',
        type: type,
        start: addDays(day, -age),
        days: days,
      ),
      marks: {
        for (final MapEntry(:key, :value) in marks.entries)
          addDays(day, -key): value,
      },
      opened: {for (final ago in opened) addDays(day, -ago)},
      today: day,
    );
    Map<int, HabitMark> run(int from, int to) => {
      for (var ago = from; ago >= to; ago--) ago: plus,
    };

    test('hari ini yang belum diisi tidak memutus streak', () {
      expect(history(HabitType.vow, run(3, 1)).streak, 3);
      expect(history(HabitType.vow, run(3, 0)).streak, 4);
    });

    test('kemarin yang belum diisi aman sampai malam ini', () {
      final late = history(HabitType.vow, run(4, 2));
      expect(late.streak, 3);
      expect(late.on(late.yesterday), HabitDay.pending);
      expect(history(HabitType.vow, run(5, 3)).streak, 0);
    });

    test('tombol - membuat streak 0, rekornya tetap', () {
      final broken = history(HabitType.vow, {...run(5, 1), 0: minus});
      expect((broken.streak, broken.best, broken.hasBroken), (0, 5, true));
    });

    test('hari di luar jadwal tidak dihitung', () {
      // Jumat, Rabu, Senin, dan Jumat minggu lalu.
      final marks = {0: plus, 2: plus, 4: plus, 7: plus};
      final vow = history(HabitType.vow, marks, days: {1, 3, 5});
      expect(vow.streak, 4);
      expect(vow.on(addDays(day, -1)), HabitDay.off);
      expect(vow.nextDue, addDays(day, 3));
    });

    test('Godaan bertambah hanya di hari aplikasinya dibuka', () {
      final clean = history(
        HabitType.temptation,
        const {},
        opened: {0, 1, 2, 5, 6},
      );
      // Hari ini belum lewat. Hari ke-3 dan ke-4 tidak memutus.
      expect((clean.streak, clean.hasBroken), (4, false));
      final slipped = history(
        HabitType.temptation,
        {2: minus},
        opened: {0, 1, 2, 5, 6},
      );
      expect((slipped.streak, slipped.best), (1, 2));
    });

    test('bonus di streak ke-7 dan ke-30, bisa didapat lagi', () {
      expect(history(HabitType.vow, run(29, 0)).bonuses, {
        addDays(day, -23): 50,
        day: 200,
      });
      final again = history(HabitType.vow, {
        ...run(20, 14),
        13: minus,
        ...run(12, 0),
      });
      expect(again.bonuses, {addDays(day, -14): 50, addDays(day, -6): 50});
      expect(again.nextBonus, 30);
      expect(history(HabitType.training, run(29, 0)).bonuses, isEmpty);
    });

    test('semua habit tercapai tanpa menghitung Godaan', () {
      final done = history(HabitType.training, {0: plus});
      final godaan = history(HabitType.temptation, {0: minus});
      final off = history(HabitType.vow, const {}, days: {1});
      expect(allKeptOn([done, godaan, off], day), isTrue);
      expect(habitsOn([done, godaan, off], day), (kept: 1, due: 1));
      expect(allKeptOn([godaan], day), isFalse);
      expect(allKeptOn([done, history(HabitType.vow, const {})], day), isFalse);
    });

    test('rekap seminggu', () {
      final monday = addDays(day, -4);
      final vow = history(HabitType.vow, {4: plus, 3: minus, 2: plus, 8: plus});
      // Kemarin belum diisi tetap dihitung, hari ini belum.
      expect(vow.recap(monday), (count: 2, due: 4));
      final some = history(HabitType.vow, {4: plus, 0: plus}, days: {1, 5});
      expect(some.recap(monday), (count: 2, due: 2));
      final slips = history(HabitType.temptation, {1: minus, 2: minus});
      expect(slips.recap(monday)!.count, 2);
      expect(
        history(HabitType.vow, const {}, age: 2).recap(addDays(monday, -7)),
        isNull,
      );
    });

    test('sebelum habitnya dibuat tidak dihitung', () {
      final fresh = history(HabitType.vow, {0: plus}, age: 0);
      expect(fresh.on(fresh.yesterday), HabitDay.off);
      expect((fresh.streak, fresh.hasBroken), (1, false));
    });
  });

  group('database', () {
    late Directory folder;
    late PowerSyncDatabase db;
    late HabitRepository habits;
    final now = today();

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('questlog-tes');
      db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
      await db.initialize();
      habits = HabitRepository(db, account);
    });

    tearDown(() async {
      await db.close();
      await folder.delete(recursive: true);
    });

    Future<String> add(
      HabitType type, {
      int age = 60,
      Set<int> days = everyDay,
    }) async {
      final id = await habits.add(
        HabitDraft(name: ' Tes ', type: type, categoryId: 'k', days: days),
      );
      await db.execute('UPDATE habits SET start_date = ? WHERE id = ?', [
        toIsoDate(addDays(now, -age)),
        id,
      ]);
      return id;
    }

    /// Catatan lama, yang tidak bisa lagi diisi lewat aplikasi.
    Future<void> past(String id, int from, int to) async {
      for (var ago = from; ago >= to; ago--) {
        await db.execute(
          'INSERT INTO habit_logs (id, habit_id, log_date, value) '
          "VALUES (uuid(), ?, ?, 'plus')",
          [id, toIsoDate(addDays(now, -ago))],
        );
      }
    }

    Future<List<(String, int, int)>> events() async => [
      for (final row in await db.getAll(
        'SELECT * FROM xp_events ORDER BY earned_on, source_type',
      ))
        (
          row['source_type'] as String,
          now.difference(parseIsoDate(row['earned_on'])!).inDays,
          row['amount'] as int,
        ),
    ];

    test('tersimpan dan terbaca kembali', () async {
      final id = await add(HabitType.vow, days: {5, 1, 3});
      final habit = (await habits.watchHabits().first).single;
      expect((habit.id, habit.name, habit.type), (id, 'Tes', HabitType.vow));
      expect(habit.days, {1, 3, 5});
      final row = await db.get('SELECT * FROM habits');
      expect(row['schedule_days'], '1,3,5');
      await add(HabitType.training, days: {1});
      expect((await habits.watchHabits().first).last.isDaily, isTrue);
    });

    test('+ memberi 5 XP, dibatalkan atau diganti - menariknya', () async {
      final id = await add(HabitType.vow);
      await habits.mark(id, now, plus);
      await habits.mark(id, now, plus);
      expect(await events(), [('habit', 0, 5)]);
      await habits.mark(id, now, minus);
      expect(await events(), isEmpty);
      expect((await habits.watchMarks().first)[id], {now: minus});
      await habits.mark(id, now, null);
      expect((await habits.watchMarks().first)[id], isNull);
    });

    test('kemarin bisa diisi dengan tanggalnya, lusa tidak', () async {
      final id = await add(HabitType.training);
      await habits.mark(id, addDays(now, -1), plus);
      await habits.mark(id, addDays(now, -2), plus);
      await habits.mark(id, addDays(now, 1), plus);
      expect(await events(), [('habit', 1, 5)]);
    });

    test('XP-nya ikut batas harian 200', () async {
      final id = await add(HabitType.training);
      await db.execute(
        'INSERT INTO xp_events (id, source_type, source_id, amount, '
        "earned_on) VALUES (uuid(), 'task', 't', 198, ?)",
        [toIsoDate(now)],
      );
      await habits.mark(id, now, plus);
      expect((await events()).first, ('habit', 0, 2));
    });

    test('bonus streak ke-7 datang dan ditarik bersama catatannya', () async {
      final id = await add(HabitType.vow);
      await past(id, 6, 1);
      await habits.mark(id, now, plus);
      expect(await events(), [('habit', 0, 5), ('habit_bonus', 0, 50)]);
      await habits.mark(id, now, null);
      expect(await events(), isEmpty);
    });

    test('mengisi kemarin menyambung streak sampai bonusnya', () async {
      final id = await add(HabitType.vow);
      await past(id, 6, 2);
      await habits.mark(id, now, plus);
      await habits.mark(id, addDays(now, -1), plus);
      expect(await events(), [
        ('habit', 1, 5),
        ('habit', 0, 5),
        ('habit_bonus', 0, 50),
      ]);
    });

    test('bonus Godaan diberikan setelah harinya lewat', () async {
      final id = await add(HabitType.temptation, age: 7);
      for (var ago = 7; ago >= 0; ago--) {
        await db.execute(
          'INSERT INTO daily_logs (id, log_date) VALUES (uuid(), ?)',
          [toIsoDate(addDays(now, -ago))],
        );
      }
      await habits.settle();
      await habits.settle();
      expect(await events(), [('habit_bonus', 1, 50)]);
      // Ternyata kemarin terlanjur.
      await habits.mark(id, addDays(now, -1), minus);
      expect(await events(), isEmpty);
    });

    test('mengganti jadwal tidak mengubah XP yang sudah didapat', () async {
      final id = await add(HabitType.vow);
      await past(id, 6, 1);
      await habits.mark(id, now, plus);
      final before = await events();
      await habits.edit(
        id,
        HabitDraft(
          name: 'Baru',
          type: HabitType.vow,
          categoryId: 'k',
          days: {now.weekday},
        ),
      );
      expect(await events(), before);
    });

    test('menghapus habit membuang catatannya, XP-nya tetap', () async {
      final id = await add(HabitType.training);
      final other = await add(HabitType.training);
      await habits.mark(id, now, plus);
      await habits.mark(other, now, plus);
      await habits.delete(id);
      expect((await habits.watchHabits().first).single.id, other);
      expect((await habits.watchMarks().first).keys, [other]);
      expect(await events(), hasLength(2));
    });

    test('dua perangkat offline mendapat ID yang sama', () async {
      final id = await add(HabitType.training);
      Future<Set<Object?>> ids() async => {
        for (final table in ['habit_logs', 'xp_events'])
          (await db.get('SELECT id FROM $table'))['id'],
      };
      await habits.mark(id, now, plus);
      final first = await ids();
      await habits.mark(id, now, null);
      await habits.mark(id, now, plus);
      expect(await ids(), first);
    });
  });
}
