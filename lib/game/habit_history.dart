import 'dart:math' as math;

import '../core/time/dates.dart';
import '../features/habit/habit.dart';

/// XP untuk satu catatan +, sebelum dibatasi batas harian.
const habitXp = 5;

/// Bonus XP saat streak Ikrar atau Godaan mencapai angka ini.
const habitBonuses = {7: 50, 30: 200};

/// Keadaan satu habit di satu hari.
enum HabitDay {
  /// Tidak dihitung: di luar jadwal, sebelum habitnya dibuat, belum terjadi,
  /// atau untuk Godaan, hari saat aplikasinya tidak dibuka.
  off,
  kept,
  missed,

  /// Kemarin yang belum diisi. Belum memutus streak sampai hari ini berakhir.
  pending,

  /// Hari ini yang belum diisi.
  open,
}

/// Perjalanan satu habit sampai [today]. Semuanya dihitung dari catatannya,
/// jadi tidak ada angka streak yang disimpan.
class HabitHistory {
  HabitHistory({
    required this.habit,
    required this.marks,
    required this.opened,
    required this.today,
  }) {
    var run = 0;
    for (var day = habit.start; !day.isAfter(today); day = addDays(day, 1)) {
      switch (on(day)) {
        case HabitDay.kept:
          run++;
          best = math.max(best, run);
          if (habit.type.hasBonus) {
            if (habitBonuses[run] case final xp?) _bonuses[day] = xp;
          }
        case HabitDay.missed:
          if (run > 0) hasBroken = true;
          run = 0;
        case _:
      }
    }
    streak = run;
  }

  final Habit habit;
  final Map<DateTime, HabitMark> marks;

  /// Hari saat aplikasinya dibuka, dari `daily_logs`.
  final Set<DateTime> opened;
  final DateTime today;

  late final int streak;

  /// Rekor terbaik.
  int best = 0;

  /// Streaknya pernah putus.
  bool hasBroken = false;

  final _bonuses = <DateTime, int>{};

  /// Bonus XP yang seharusnya didapat, menurut harinya.
  Map<DateTime, int> get bonuses => _bonuses;

  DateTime get yesterday => addDays(today, -1);

  /// Hari [day] termasuk yang perlu dicatat, menurut jadwal yang sekarang.
  bool isDue(DateTime day) =>
      !day.isBefore(habit.start) && habit.days.contains(day.weekday);

  HabitDay on(DateTime day) {
    if (day.isBefore(habit.start) || day.isAfter(today)) return HabitDay.off;
    switch (marks[day]) {
      case HabitMark.plus:
        return HabitDay.kept;
      case HabitMark.minus:
        return HabitDay.missed;
      case null:
    }
    if (!isDue(day)) return HabitDay.off;
    if (day == today) return HabitDay.open;
    if (habit.type == HabitType.temptation) {
      return opened.contains(day) ? HabitDay.kept : HabitDay.off;
    }
    return day == yesterday ? HabitDay.pending : HabitDay.missed;
  }

  /// Bonus terdekat yang belum tercapai di streak ini.
  int? get nextBonus => habit.type.hasBonus
      ? habitBonuses.keys.where((goal) => goal > streak).firstOrNull
      : null;

  /// Hari jadwal pertama setelah hari ini.
  DateTime get nextDue {
    var day = addDays(today, 1);
    while (!habit.days.contains(day.weekday)) {
      day = addDays(day, 1);
    }
    return day;
  }

  /// Banyaknya hari di minggu [monday] yang tercapai, dan yang dijadwalkan
  /// sampai hari ini. Hari ini yang belum diisi tidak ikut. Untuk Godaan,
  /// [count] adalah berapa kali terlanjur. Kosong kalau habitnya belum ada.
  ({int count, int due})? recap(DateTime monday) {
    if (habit.start.isAfter(addDays(monday, 6))) return null;
    var count = 0;
    var due = 0;
    for (var i = 0; i < 7; i++) {
      final day = addDays(monday, i);
      final state = on(day);
      if (habit.type == HabitType.temptation) {
        if (state == HabitDay.missed) count++;
      } else if (state == HabitDay.kept) {
        count++;
      }
      if (state != HabitDay.off && state != HabitDay.open) due++;
    }
    return (count: count, due: due);
  }

  /// Bonus hanya ditambah atau ditarik sejak hari ini, supaya mengganti jadwal
  /// tidak mengubah XP yang sudah lama didapat. Hari bersih Godaan baru pasti
  /// saat aplikasinya dibuka lagi, jadi hari terakhir dibuka ikut diperiksa.
  DateTime get settledFrom {
    if (habit.type != HabitType.temptation) return yesterday;
    final before = opened.where((day) => day.isBefore(today));
    final last = before.isEmpty
        ? yesterday
        : before.reduce((a, b) => a.isAfter(b) ? a : b);
    return last.isBefore(yesterday) ? last : yesterday;
  }
}

/// Banyaknya habit yang tercapai dan yang perlu dicatat di hari [day]. Godaan
/// tidak ikut dihitung.
({int kept, int due}) habitsOn(Iterable<HabitHistory> habits, DateTime day) {
  var kept = 0;
  var due = 0;
  for (final history in habits) {
    if (history.habit.type == HabitType.temptation) continue;
    final state = history.on(day);
    if (state == HabitDay.off) continue;
    due++;
    if (state == HabitDay.kept) kept++;
  }
  return (kept: kept, due: due);
}

/// Yang tampil di Hari Ini, berurutan menurut tipenya. Ikrar di luar jadwal
/// hanya tampil kalau tetap dicatat.
List<HabitHistory> habitsShownOn(Iterable<HabitHistory> habits, DateTime day) =>
    [
      for (final type in HabitType.values)
        for (final history in habits)
          if (history.habit.type == type &&
              (history.isDue(day) || history.marks.containsKey(day)))
            history,
    ];

/// Ikrar kemarin yang belum diisi, jadi streaknya terancam putus malam ini.
List<HabitHistory> unfilledVows(Iterable<HabitHistory> habits) => [
  for (final history in habits)
    if (history.habit.type == HabitType.vow &&
        history.on(history.yesterday) == HabitDay.pending)
      history,
];

/// Semua habit hari itu tercapai.
bool allKeptOn(Iterable<HabitHistory> habits, DateTime day) {
  final (:kept, :due) = habitsOn(habits, day);
  return due > 0 && kept == due;
}

/// Habit dengan streak terpanjang saat ini. Kosong kalau semuanya 0.
HabitHistory? longestStreak(Iterable<HabitHistory> habits) {
  HabitHistory? longest;
  for (final history in habits) {
    if (history.streak > (longest?.streak ?? 0)) longest = history;
  }
  return longest;
}
