import '../../core/l10n/app_localizations.dart';
import '../kategori/category.dart';
import '../questline/questline.dart';
import '../tugas/task.dart';
import '../tugas/task_labels.dart';
import 'task_search.dart';

/// Satu filter: namanya, pilihannya, dan pencarian yang dihasilkannya.
typedef SearchFilter = ({
  String title,

  /// Pilihan yang sedang aktif, atau `null` kalau semuanya.
  String? current,
  int selected,
  List<({String label, TaskSearch search})> options,
});

List<SearchFilter> searchFilters(
  TaskSearch search, {
  required List<Category> categories,
  required List<Questline> questlines,
  required AppLocalizations l10n,
}) {
  SearchFilter filter<T extends Object>(
    String title,
    T? value,
    List<(T, String)> choices,
    TaskSearch Function(T? value) change,
  ) {
    final index = choices.indexWhere((choice) => choice.$1 == value);
    return (
      title: title,
      current: index < 0 ? null : choices[index].$2,
      selected: index + 1,
      options: [
        (label: l10n.filterAll, search: change(null)),
        for (final (value, label) in choices)
          (label: label, search: change(value)),
      ],
    );
  }

  return [
    filter(l10n.filterStatus, search.status, [
      (TaskStatus.open, l10n.statusOpen),
      (TaskStatus.missed, l10n.missed),
      (TaskStatus.done, l10n.statusDone),
    ], search.withStatus),
    filter(l10n.fieldCategory, search.categoryId, [
      for (final category in categories) (category.id, category.label(l10n)),
    ], search.withCategory),
    filter(l10n.fieldPriority, search.priority, [
      for (final priority in Priority.values.reversed)
        (priority, priority.label(l10n)),
    ], search.withPriority),
    if (questlines.isNotEmpty)
      filter(l10n.tabQuestline, search.questlineId, [
        for (final questline in questlines) (questline.id, questline.name),
      ], search.withQuestline),
  ];
}
