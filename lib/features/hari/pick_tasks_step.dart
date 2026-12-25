import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/two_columns.dart';
import '../../core/widgets/write_box.dart';
import '../kategori/category_repository.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_labels.dart';
import 'day_choices.dart';

/// Langkah kedua Rencanakan Hari Ini: mencentang yang mau dikerjakan.
class PickTasksStep extends StatefulWidget {
  const PickTasksStep({
    super.key,
    required this.choices,
    required this.isPicked,
    required this.isLocked,
    required this.onChanged,
  });

  final DayChoices choices;
  final bool Function(Task task) isPicked;

  /// Tenggatnya hari ini, jadi pasti tampil di Hari Ini.
  final bool Function(Task task) isLocked;
  final void Function(Task task, bool picked) onChanged;

  @override
  State<PickTasksStep> createState() => _PickTasksStepState();
}

class _PickTasksStepState extends State<PickTasksStep> {
  /// Yang belum dijadwalkan dipotong dulu, supaya rencana minggunya yang
  /// terlihat.
  static const _short = 3;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final choices = widget.choices;
    final count = choices.all.where(widget.isPicked).length;
    final unscheduled = choices.unscheduled;
    final hidden = _all
        ? 0
        : unscheduled.skip(_short).where((t) => !widget.isPicked(t)).length;

    Widget group(String title, List<Task> tasks, [int more = 0]) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: RelicPanel(
        padding: const EdgeInsets.fromLTRB(4, 10, 14, 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 2),
              child: RelicSectionTitle(
                title,
                info: l10n.pickedOf(
                  tasks.where(widget.isPicked).length,
                  tasks.length + more,
                ),
              ),
            ),
            for (final (i, task) in tasks.indexed) ...[
              if (i > 0) Divider(height: 1, indent: 48, color: c.divider),
              _Row(
                key: ValueKey(task.id),
                task,
                picked: widget.isPicked(task),
                onChanged: widget.isLocked(task)
                    ? null
                    : (picked) => widget.onChanged(task, picked),
              ),
            ],
            if (more > 0)
              TextButton(
                onPressed: () => setState(() => _all = true),
                child: Text(
                  l10n.seeMore(more),
                  style: TextStyle(
                    color: c.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final week = [
      if (choices.week.isNotEmpty) group(l10n.fromWeekPlan, choices.week),
    ];
    final others = [
      if (choices.dueSoon.isNotEmpty) group(l10n.dueSoonTitle, choices.dueSoon),
      if (unscheduled.isNotEmpty)
        group(l10n.unscheduled, [
          for (final (i, task) in unscheduled.indexed)
            if (_all || i < _short || widget.isPicked(task)) task,
        ], hidden),
    ];
    final add = DashedButton(
      label: l10n.addNewTask,
      onTap: () => showQuickAddSheet(context),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (choices.isEmpty)
          RelicPanel(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
            child: Text(
              l10n.nothingToPick,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 15),
            ),
          ),
        if (choices.isEmpty) const SizedBox(height: 18),
        if (week.isEmpty || !wideLayout(context)) ...[
          ...week,
          ...others,
          add,
        ] else
          TwoColumns(
            left: Column(children: week),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [...others, add],
            ),
          ),
        const SizedBox(height: 18),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.tasksForToday(count),
            textAlign: TextAlign.center,
            style: TextStyle(color: c.text, fontSize: 14.5),
          ),
        ),
      ],
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row(this.task, {super.key, required this.picked, this.onChanged});

  final Task task;
  final bool picked;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final today = ref.watch(currentDayProvider);
    final planned = task.plannedDate;
    final category = (ref.watch(categoriesProvider).value ?? const [])
        .where((category) => category.id == task.categoryId)
        .firstOrNull;
    final info = [
      ?task.questlineName ?? category?.label(l10n),
      if (task.dueDate case final due?)
        l10n.dueDay(relativeDay(due, today, l10n)),
      if (planned != null && planned.isAfter(today))
        l10n.plannedDay(relativeDay(planned, today, l10n)),
      if (task.dueDate == null) task.difficulty.label(l10n).toLowerCase(),
    ].join(' · ').capitalized;

    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!picked),
        child: Row(
          children: [
            RelicCheckbox(value: picked, label: '', onChanged: onChanged),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 15.5,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      info,
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 13,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
