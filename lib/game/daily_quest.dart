import 'dart:math' as math;

import '../core/time/dates.dart';
import '../features/kategori/category.dart';
import '../features/tugas/task.dart';
import 'xp.dart';

/// Banyaknya tugas selesai untuk memenuhi Daily Quest.
const dailyQuestGoal = 3;

/// Tugas yang selesai di hari [day]. Dihitung dari riwayat XP, bukan dari
/// daftar tugas, supaya menghapus tugas yang sudah selesai tidak
/// menguranginya. Tugas dengan 0 XP karena batas harian tetap dihitung.
int tasksDoneOn(Iterable<XpEvent> events, DateTime day) => events
    .where((event) => event.source == XpSource.task && event.day == day)
    .length;

/// Semua tugas yang pernah selesai dan memberi XP.
int tasksDone(Iterable<XpEvent> events) =>
    events.where((event) => event.source == XpSource.task).length;

/// Api semangat: jumlah hari beruntun yang memenuhi Daily Quest. Hari ini yang
/// belum terpenuhi belum memutusnya.
int questStreak(Iterable<XpEvent> events, DateTime today) {
  final met = {
    for (final event in events)
      if (event.source == XpSource.dailyQuest) event.day,
  };
  var day = met.contains(today) ? today : addDays(today, -1);
  var streak = 0;
  while (met.contains(day)) {
    streak++;
    day = addDays(day, -1);
  }
  return streak;
}

/// Api semangat terpanjang yang pernah dicapai.
int longestQuestStreak(Iterable<XpEvent> events) {
  final days = {
    for (final event in events)
      if (event.source == XpSource.dailyQuest) event.day,
  }.toList()..sort();
  var longest = 0;
  var streak = 0;
  DateTime? last;
  for (final day in days) {
    streak = last != null && addDays(last, 1) == day ? streak + 1 : 1;
    longest = math.max(longest, streak);
    last = day;
  }
  return longest;
}

/// Baris riwayat yang perlu ditambah saat tugas [taskId] dicentang di hari
/// [day]: XP tugasnya, dan bonus Daily Quest kalau baru terpenuhi. Kosong
/// kalau tugasnya sudah tercatat, misalnya dari perangkat lain.
List<XpEvent> rewardsFor(
  Iterable<XpEvent> events, {
  required String taskId,
  required DateTime day,
  required Difficulty difficulty,
  QuestClass? categoryClass,
  QuestClass? playerClass,
}) {
  if (_ofTask(events, taskId).isNotEmpty) return const [];
  final xp = taskXp(
    difficulty,
    categoryClass: categoryClass,
    playerClass: playerClass,
  );
  final questMet =
      tasksDoneOn(events, day) + 1 >= dailyQuestGoal &&
      _questBonus(events, day).isEmpty;
  return [
    XpEvent(
      source: XpSource.task,
      sourceId: taskId,
      day: day,
      amount: withinDailyCap(xp, events, day),
    ),
    if (questMet)
      XpEvent(source: XpSource.dailyQuest, day: day, amount: dailyQuestXp),
  ];
}

/// Baris riwayat yang perlu dihapus saat centang tugas [taskId] dibatalkan: XP
/// tugasnya, dan bonus Daily Quest kalau tugas selesai di hari itu jadi kurang.
/// Kosong kalau tugasnya selesai sebelum ada XP.
List<XpEvent> takenBackFor(Iterable<XpEvent> events, {required String taskId}) {
  final own = _ofTask(events, taskId);
  return [
    ...own,
    for (final event in own)
      if (tasksDoneOn(events, event.day) - 1 < dailyQuestGoal)
        ..._questBonus(events, event.day),
  ];
}

/// Bonus Daily Quest yang seharusnya ada, tetapi belum tercatat. Ini terjadi
/// saat dua perangkat offline masing-masing menyelesaikan kurang dari tiga
/// tugas, padahal jumlahnya cukup.
List<XpEvent> missingQuests(Iterable<XpEvent> events) {
  final counts = <DateTime, int>{};
  final met = <DateTime>{};
  for (final event in events) {
    if (event.source == XpSource.dailyQuest) met.add(event.day);
    if (event.source == XpSource.task) {
      counts.update(event.day, (count) => count + 1, ifAbsent: () => 1);
    }
  }
  return [
    for (final MapEntry(key: day, value: count) in counts.entries)
      if (count >= dailyQuestGoal && !met.contains(day))
        XpEvent(source: XpSource.dailyQuest, day: day, amount: dailyQuestXp),
  ];
}

List<XpEvent> _ofTask(Iterable<XpEvent> events, String taskId) => [
  for (final event in events)
    if (event.source == XpSource.task && event.sourceId == taskId) event,
];

List<XpEvent> _questBonus(Iterable<XpEvent> events, DateTime day) => [
  for (final event in events)
    if (event.source == XpSource.dailyQuest && event.day == day) event,
];
