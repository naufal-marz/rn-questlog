import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_tag.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import '../tugas/today_plan.dart';
import 'task_search.dart';

/// Kapan tugasnya: "Besok · sedang", "Jum, 25 Des · tenggat", atau
/// "Selesai Sab, 19 Des".
String searchInfo(Task task, DateTime today, AppLocalizations l10n) {
  String day(DateTime date) => switch (date) {
    _ when date == today => l10n.dayTodayInline,
    _ when date == addDays(today, 1) => l10n.dayTomorrowInline,
    _ when date == addDays(today, -1) => l10n.dayYesterdayInline,
    _ => shortDate(date, l10n.localeName),
  };
  if (task.completedDay case final done?) {
    return l10n.infoDone(day(done)).capitalized;
  }
  if (task.isMissed) {
    return (task.dueDate == null
            ? l10n.missed
            : l10n.missedSince(day(task.dueDate!)))
        .capitalized;
  }
  return [
    if (task.searchDay case final date?)
      day(date)
    else if (task.plannedWeek case final week?)
      week == mondayOf(today) ? l10n.thisWeek.toLowerCase() : day(week)
    else
      l10n.unscheduled.toLowerCase(),
    task.plannedDate == null && task.dueDate != null
        ? l10n.infoDue
        : task.difficulty.label(l10n).toLowerCase(),
  ].join(' · ').capitalized;
}

/// Memotong [title] menjadi bagian yang cocok dengan [words] dan yang tidak.
List<(String, bool)> markWords(String title, List<String> words) {
  final lower = title.toLowerCase();
  // Beberapa huruf berubah panjang saat dikecilkan, jadi posisinya bergeser.
  if (words.isEmpty || lower.length != title.length) return [(title, false)];
  final found = List.filled(title.length, false);
  for (final word in words) {
    for (final match in word.allMatches(lower)) {
      found.fillRange(match.start, match.end, true);
    }
  }
  final parts = <(String, bool)>[];
  for (var start = 0, end = 1; start < title.length; start = end, end++) {
    while (end < title.length && found[end] == found[start]) {
      end++;
    }
    parts.add((title.substring(start, end), found[start]));
  }
  return parts;
}

/// Satu hasil pencarian. Mengetuknya membuka Detail Tugas.
class SearchResultCard extends ConsumerWidget {
  const SearchResultCard(
    this.task, {
    super.key,
    required this.today,
    this.words = const [],
    required this.onOpen,
  });

  final Task task;
  final DateTime today;

  /// Kata yang dicari, ditandai di nama tugasnya.
  final List<String> words;

  /// Dipanggil sebelum Detail Tugas dibuka.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    final late = task.lateSince(today) != null;
    return Opacity(
      opacity: task.isDone ? 0.75 : 1,
      child: Material(
        color: task.isDone
            ? c.mutedPanel
            : task.isMissed
            ? c.background
            : c.panel,
        shape: cutCorners(
          12,
          color: task.isDone
              ? c.mutedLine
              : task.isMissed
              ? c.missedLine
              : c.chipBorder,
          width: 1.3,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            onOpen();
            showTaskDetailSheet(context, task.id);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 9, 14, 9),
            child: Row(
              children: [
                RelicCheckbox(
                  value: task.isDone,
                  missed: task.isMissed,
                  label: task.title,
                  ring: task.ring(c),
                  onChanged: (done) async {
                    ChangeTimer.start();
                    final tasks = await ref.read(taskRepositoryProvider.future);
                    await tasks.setDone(task.id, done: done);
                  },
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            for (final (text, found) in markWords(
                              task.title,
                              words,
                            ))
                              TextSpan(
                                text: text,
                                style: found
                                    ? TextStyle(backgroundColor: c.glow)
                                    : null,
                              ),
                          ],
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: task.isOpen ? c.text : c.textSecondary,
                          fontSize: 16,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        searchInfo(task, today, l10n),
                        style: TextStyle(
                          color: task.isMissed
                              ? c.missedText
                              : late
                              ? c.danger
                              : c.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (task.questlineName case final quest?)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: RelicTag(quest),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
