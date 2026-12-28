import '../../core/l10n/app_localizations.dart';
import '../../core/time/dates.dart';
import '../kategori/category.dart';
import '../tugas/task.dart';
import 'questline.dart';
import 'questline_view.dart';

extension QuestShapeLabel on QuestShape {
  String label(AppLocalizations l10n) =>
      this == QuestShape.staged ? l10n.shapeStaged : l10n.shapeList;
}

extension QuestlineViewLabel on QuestlineView {
  /// Yang bertahap disebut dengan milestone-nya: "Skripsi: Bab 2".
  String get focusTitle => switch (current?.section) {
    final section? when questline.isStaged =>
      '${questline.name}: ${section.name}',
    _ => questline.name,
  };

  /// Hitungan yang cocok dengan [focusTitle].
  String focusCount(AppLocalizations l10n) {
    final (done, total) = _focusNumbers;
    return l10n.questTasks(done, total);
  }

  /// Angka di [focusCount] sebagai pecahan, untuk garis kemajuannya.
  double get focusProgress {
    final (done, total) = _focusNumbers;
    return total == 0 ? 0 : done / total;
  }

  (int, int) get _focusNumbers {
    final now = questline.isStaged ? current : null;
    return now?.section == null ? (done, total) : (now!.done, now.tasks.length);
  }
}

/// "Kuliah · tenggat Jum, 8 Jan".
String questlineInfo(
  Questline questline, {
  required Iterable<Category> categories,
  required AppLocalizations l10n,
}) => [
  ?categories
      .where((category) => category.id == questline.categoryId)
      .firstOrNull
      ?.label(l10n),
  if (questline.dueDate case final due?)
    l10n.dueDay(shortDate(due, l10n.localeName))
  else
    l10n.noDueDateInline,
].join(' · ');

/// Kapan sebuah tugas dikerjakan, untuk baris di dalam questline.
String planLabel(Task task, DateTime today, AppLocalizations l10n) =>
    switch (task) {
      Task(plannedDate: final day?) when day == today => l10n.dayToday,
      Task(plannedDate: final day?) => shortDate(day, l10n.localeName),
      Task(:final plannedWeek?) when plannedWeek == mondayOf(today) =>
        l10n.thisWeek,
      Task(:final plannedWeek?)
          when plannedWeek == addDays(mondayOf(today), 7) =>
        l10n.nextWeek,
      _ => l10n.unscheduled,
    };
