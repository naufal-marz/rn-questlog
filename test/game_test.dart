import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/game/daily_quest.dart';
import 'package:rn_questlog/game/level.dart';
import 'package:rn_questlog/game/xp.dart';

void main() {
  final today = DateTime(2026, 12, 25);

  XpEvent task(String id, {int xp = 10, DateTime? day}) => XpEvent(
    source: XpSource.task,
    sourceId: id,
    day: day ?? today,
    amount: xp,
  );
  XpEvent quest(DateTime day) =>
      XpEvent(source: XpSource.dailyQuest, day: day, amount: dailyQuestXp);
  List<XpEvent> check(
    List<XpEvent> events,
    String id, {
    Difficulty difficulty = Difficulty.easy,
    DateTime? day,
  }) =>
      rewardsFor(events, taskId: id, day: day ?? today, difficulty: difficulty);

  group('XP tugas', () {
    test('sesuai kesulitan', () {
      expect([for (final d in Difficulty.values) taskXp(d)], [10, 25, 50]);
    });

    test('class yang cocok menambah 20%', () {
      int xp(Difficulty difficulty, QuestClass? player, QuestClass? category) =>
          taskXp(difficulty, playerClass: player, categoryClass: category);
      expect(
        [
          for (final d in Difficulty.values)
            xp(d, QuestClass.scholar, QuestClass.scholar),
        ],
        [12, 30, 60],
      );
      expect(xp(Difficulty.hard, QuestClass.scholar, QuestClass.monk), 50);
      expect(xp(Difficulty.hard, QuestClass.scholar, null), 50);
      // Novice, walau kategorinya juga tanpa class.
      expect(xp(Difficulty.hard, null, null), 50);
    });

    test('batas harian 200, hanya untuk tugas dan habit', () {
      final events = [
        task('a', xp: 150),
        XpEvent(source: XpSource.habit, day: today, amount: 40),
        XpEvent(source: XpSource.weeklyReview, day: today, amount: 50),
        quest(today),
        task('kemarin', xp: 200, day: addDays(today, -1)),
      ];
      expect(withinDailyCap(50, events, today), 10);
      expect(withinDailyCap(5, events, today), 5);
      expect(withinDailyCap(10, [...events, task('b')], today), 0);
      expect(withinDailyCap(50, events, addDays(today, 1)), 50);
    });
  });

  group('level', () {
    test('total XP tiap level sama dengan tabel yang disetujui', () {
      expect(
        [
          for (final level in [1, 2, 3, 4, 5, 10, 20]) xpAtLevel(level),
        ],
        [0, 50, 250, 550, 950, 4450, 18950],
      );
      for (var level = 1; level < 60; level++) {
        expect(xpAtLevel(level + 1) - xpAtLevel(level), xpToNext(level));
      }
    });

    test('kemajuan menuju level berikutnya', () {
      (int, int, int) at(int xp) {
        final p = LevelProgress.of(xp);
        return (p.level, p.current, p.needed);
      }

      expect(at(0), (1, 0, 50));
      expect(at(49), (1, 49, 50));
      expect(at(50), (2, 0, 200));
      expect(at(949), (4, 399, 400));
      expect(at(950), (classLevel, 0, 500));
      expect(LevelProgress.of(150).fraction, 0.5);
    });
  });

  group('mencentang dan membatalkan', () {
    test('tugas ketiga memenuhi Daily Quest, sekali saja', () {
      final events = <XpEvent>[];
      for (final id in ['a', 'b', 'c', 'd']) {
        events.addAll(check(events, id));
      }
      expect(events.where((e) => e.source == XpSource.dailyQuest).length, 1);
      expect(totalXp(events), 4 * 10 + dailyQuestXp);
      expect(tasksDoneOn(events, today), 4);
    });

    test('tugas yang sudah tercatat tidak mendapat XP lagi', () {
      expect(check([task('a')], 'a'), isEmpty);
    });

    test('di atas batas harian: 0 XP, tetapi tetap dihitung', () {
      final events = [task('a', xp: 100), task('b', xp: 100)];
      final added = check(events, 'c', difficulty: Difficulty.hard);
      expect([for (final e in added) e.amount], [0, dailyQuestXp]);
      expect(tasksDoneOn([...events, ...added], today), 3);
    });

    test('membatalkan menarik XP yang dulu didapat', () {
      final events = [task('a', xp: 50), task('b')];
      final taken = takenBackFor(events, taskId: 'a');
      expect(taken.single.amount, 50);
    });

    test('bonus Daily Quest ikut ditarik kalau tugasnya jadi kurang', () {
      final three = [task('a'), task('b'), task('c'), quest(today)];
      expect(totalXp(takenBackFor(three, taskId: 'c')), 10 + dailyQuestXp);
      final four = [...three, task('d')];
      expect(totalXp(takenBackFor(four, taskId: 'c')), 10);
    });

    test('yang ditarik adalah bonus di hari tugasnya selesai', () {
      final yesterday = addDays(today, -1);
      final events = [
        for (final id in ['a', 'b', 'c']) task(id, day: yesterday),
        quest(yesterday),
        for (final id in ['d', 'e', 'f']) task(id),
        quest(today),
      ];
      final taken = takenBackFor(events, taskId: 'a');
      expect({for (final e in taken) e.day}, {yesterday});
      expect(taken, hasLength(2));
    });

    test('tugas yang selesai sebelum ada XP tidak menarik apa pun', () {
      expect(takenBackFor([task('a')], taskId: 'lama'), isEmpty);
    });

    test('dicentang lagi setelah dibatalkan mendapat XP dan bonus lagi', () {
      final events = [task('a'), task('b'), task('c'), quest(today)];
      takenBackFor(events, taskId: 'c').forEach(events.remove);
      expect(totalXp(events), 20);
      expect(totalXp(check(events, 'c')), 10 + dailyQuestXp);
    });
  });

  group('Api semangat', () {
    List<XpEvent> on(List<int> daysAgo) => [
      for (final n in daysAgo) quest(addDays(today, -n)),
    ];

    test('hari beruntun, dan hari ini belum memutusnya', () {
      expect(questStreak(const [], today), 0);
      expect(questStreak(on([0]), today), 1);
      expect(questStreak(on([0, 1, 2]), today), 3);
      expect(questStreak(on([1, 2]), today), 2);
    });

    test('putus kalau sehari terlewat', () {
      expect(questStreak(on([2, 3, 4]), today), 0);
      expect(questStreak(on([0, 2, 3]), today), 1);
    });

    test('rekornya tetap tersimpan setelah putus', () {
      expect(longestQuestStreak(const []), 0);
      expect(longestQuestStreak(on([0, 5, 6, 7, 10, 11])), 3);
      // Urutan riwayatnya bebas.
      expect(longestQuestStreak(on([7, 5, 6])), 3);
    });

    test('melewati pergantian bulan dan tahun', () {
      final newYear = DateTime(2027, 1, 1);
      final events = [for (var n = 0; n < 40; n++) quest(addDays(newYear, -n))];
      expect(questStreak(events, newYear), 40);
    });
  });

  test('bonus yang belum tercatat, dari dua perangkat offline', () {
    final yesterday = addDays(today, -1);
    final events = [
      for (final id in ['a', 'b', 'c']) task(id, day: yesterday),
      task('d'),
      task('e'),
    ];
    expect([for (final e in missingQuests(events)) e.day], [yesterday]);
    expect(missingQuests([...events, quest(yesterday)]), isEmpty);
  });

  test('ringkasan seminggu, tanpa bonus review', () {
    final monday = mondayOf(today);
    final events = [
      task('a', xp: 25, day: monday),
      task('b', xp: 50, day: addDays(monday, 6)),
      quest(addDays(monday, 6)),
      XpEvent(source: XpSource.weeklyReview, day: monday, amount: 50),
      task('c', day: addDays(monday, 7)),
      task('d', day: addDays(monday, -1)),
    ];
    expect(weekXp(events, monday), (xp: 105, quests: 1));
  });
}
