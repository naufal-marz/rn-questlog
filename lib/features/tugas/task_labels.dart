import 'dart:ui';

import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../game/xp.dart';
import '../kategori/category.dart';
import 'task.dart';

extension PriorityLabel on Priority {
  String label(AppLocalizations l10n) => switch (this) {
    Priority.high => l10n.priorityHigh,
    Priority.medium => l10n.priorityMedium,
    Priority.low => l10n.priorityLow,
  };
}

extension PriorityRing on Task {
  /// Warna garis kotak centangnya. Kosong berarti emas seperti biasa.
  Color? ring(RelicColors c) => switch (priority) {
    Priority.high => c.priorityHigh,
    Priority.medium => c.priorityMedium,
    _ => null,
  };
}

extension DifficultyLabel on Difficulty {
  String label(AppLocalizations l10n) => switch (this) {
    Difficulty.easy => l10n.difficultyEasy,
    Difficulty.medium => l10n.difficultyMedium,
    Difficulty.hard => l10n.difficultyHard,
  };
}

extension XpLabel on Task {
  /// "+25 XP". Kosong kalau tugasnya selesai sebelum ada XP.
  String? xpLabel(AppLocalizations l10n) => switch (earnedXp) {
    null => null,
    0 => l10n.xpCapReached,
    final xp => l10n.xpReward(xp),
  };
}

/// Tanggal singkat di dalam kalimat: "kemarin", "besok", "Jum", atau "3 Jan".
String relativeDay(DateTime day, DateTime today, AppLocalizations l10n) {
  return switch (daysBetween(today, day)) {
    -1 => l10n.dayYesterdayInline,
    0 => l10n.dayTodayInline,
    1 => l10n.dayTomorrowInline,
    > 1 && < 7 => DateFormat.E(l10n.localeName).format(day),
    _ => DateFormat.MMMd(l10n.localeName).format(day),
  };
}

/// Keterangan di bawah nama tugas, misalnya "Kuliah · tenggat kemarin".
String taskInfo(
  Task task, {
  required DateTime today,
  required Iterable<Category> categories,
  required QuestClass? playerClass,
  required AppLocalizations l10n,
  bool? missed,
}) {
  final category = categories
      .where((category) => category.id == task.categoryId)
      .firstOrNull;
  // Yang tertulis harus sama dengan yang didapat, jadi termasuk bonus class.
  final xp = taskXp(
    task.difficulty,
    categoryClass: category?.questClass,
    playerClass: playerClass,
  );
  String day(DateTime date) => relativeDay(date, today, l10n);
  if (missed ?? task.isMissed) {
    return [
      ?category?.label(l10n),
      if (task.dueDate case final date?)
        l10n.missedSince(day(date))
      else
        l10n.missed,
    ].join(' · ').capitalized;
  }
  final due = task.isDone ? null : task.dueDate;
  final planned = task.isDone ? null : task.plannedDate;
  // Hari rencana yang lewat hanya disebut kalau itulah alasan terlambatnya.
  final plannedLate =
      planned != null &&
      planned.isBefore(today) &&
      !(due?.isBefore(today) ?? false);
  return [
    ?category?.label(l10n),
    if (task.subtasksTotal > 0)
      l10n.subtaskCount(task.subtasksDone, task.subtasksTotal),
    if (plannedLate) l10n.plannedDay(day(planned)),
    if (due != null) l10n.dueDay(day(due)),
    if (task.isDone) l10n.done.toLowerCase(),
    if (task.isDone) ?task.xpLabel(l10n),
    if (!task.isDone && !plannedLate && due == null && task.subtasksTotal == 0)
      '${task.difficulty.label(l10n).toLowerCase()}, ${l10n.xpAmount(xp)}',
  ].join(' · ').capitalized;
}

extension Capitalized on String {
  String get capitalized =>
      isEmpty ? this : this[0].toUpperCase() + substring(1);
}
