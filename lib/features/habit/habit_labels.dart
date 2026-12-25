import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/time/dates.dart';
import '../../game/habit_history.dart';
import '../kategori/category.dart';
import 'habit.dart';

/// Ikon yang bisa dipilih. Kuncinya disimpan di database, jadi jangan diganti.
const habitIcons = <String, IconData>{
  'star': Icons.star_border,
  'book': Icons.menu_book_outlined,
  'dumbbell': Icons.fitness_center,
  'run': Icons.directions_run,
  'pill': Icons.medication_outlined,
  'sun': Icons.wb_sunny_outlined,
  'moon': Icons.bedtime_outlined,
  'meditate': Icons.self_improvement,
  'heart': Icons.favorite_border,
  'water': Icons.water_drop_outlined,
  'food': Icons.restaurant,
  'coffee': Icons.coffee_outlined,
  'smoke': Icons.smoking_rooms,
  'phone': Icons.smartphone,
  'game': Icons.sports_esports_outlined,
  'money': Icons.savings_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'clean': Icons.cleaning_services_outlined,
  'write': Icons.edit_note,
  'code': Icons.code,
  'language': Icons.translate,
  'brush': Icons.brush_outlined,
  'music': Icons.music_note_outlined,
  'plant': Icons.eco_outlined,
};

IconData habitIcon(String key) => habitIcons[key] ?? Icons.star_border;

extension HabitTypeLabel on HabitType {
  String label(AppLocalizations l10n) => switch (this) {
    HabitType.training => l10n.habitTraining,
    HabitType.vow => l10n.habitVow,
    HabitType.temptation => l10n.habitTemptation,
  };

  String info(AppLocalizations l10n) => switch (this) {
    HabitType.training => l10n.habitTrainingInfo,
    HabitType.vow => l10n.habitVowInfo,
    HabitType.temptation => l10n.habitTemptationInfo,
  };

  /// Kapan tombolnya ditekan.
  String hint(AppLocalizations l10n) => switch (this) {
    HabitType.training => l10n.habitTrainingHint,
    HabitType.vow => l10n.habitVowHint,
    HabitType.temptation => l10n.habitTemptationHint,
  };
}

/// Nama hari pendek, 1 adalah Senin.
String weekdayName(int weekday, String locale) =>
    DateFormat.E(locale).format(DateTime(2024, 1, weekday));

/// Misalnya "Ikrar · Sen, Rab, Jum · Diri".
String habitInfo(
  Habit habit,
  AppLocalizations l10n, {
  required List<Category> categories,
}) {
  final category = categories
      .where((category) => category.id == habit.categoryId)
      .firstOrNull;
  return [
    habit.type.label(l10n),
    if (habit.type == HabitType.vow)
      habit.isDaily
          ? l10n.everyDay
          : [
              for (final day in habit.days.toList()..sort())
                weekdayName(day, l10n.localeName),
            ].join(', '),
    ?category?.label(l10n),
  ].join(' · ');
}

extension HabitHistoryLabel on HabitHistory {
  /// Streak Ikrar di hari tertentu dihitung per jadwal, bukan per hari.
  bool get countsTimes => !habit.isDaily;

  String bestLabel(AppLocalizations l10n) =>
      countsTimes ? l10n.bestTimes(best) : l10n.bestDays(best);

  String longestLabel(AppLocalizations l10n) => countsTimes
      ? l10n.longestStreakTimesOf(habit.name, streak)
      : l10n.longestStreakOf(habit.name, streak);

  /// Misalnya "Berikutnya Jum".
  String nextLabel(AppLocalizations l10n) =>
      l10n.nextHabitDay(weekdayName(nextDue.weekday, l10n.localeName));
}

/// Hari [day] dan artinya, untuk pembaca layar.
String habitDayLabel(
  HabitHistory history,
  DateTime day,
  AppLocalizations l10n,
) {
  final slip = history.habit.type == HabitType.temptation;
  return [
    longDay(day, l10n.localeName),
    ?switch (history.on(day)) {
      HabitDay.kept => slip ? l10n.markClean : l10n.markKept,
      HabitDay.missed => slip ? l10n.markSlipped : l10n.markMissed,
      HabitDay.pending || HabitDay.open => l10n.markPending,
      HabitDay.off => null,
    },
  ].join(', ');
}
