import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/dashed_box.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/strike_text.dart';
import '../questline/questline_labels.dart';
import '../questline/questline_view.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import 'viewed_week.dart';
import 'week_plan.dart';

/// Panel "Fokus minggu ini". Kalau belum ada fokus, isinya ajakan
/// merencanakan minggu.
class WeekFocusPanel extends ConsumerWidget {
  const WeekFocusPanel({
    super.key,
    required this.plan,
    required this.quests,
    required this.today,
  });

  /// Di komputer, supaya judulnya tetap terbaca.
  static const _perRow = 3;

  final WeekPlan plan;

  /// Questline yang menjadi fokus minggu itu.
  final List<QuestlineView> quests;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final thisWeek = mondayOf(today);
    final now = plan.monday == thisWeek;
    final title = now
        ? l10n.weekFocus
        : plan.monday == addDays(thisWeek, 7)
        ? l10n.nextWeekFocus
        : l10n.otherWeekFocus;

    final total = plan.focus.length + quests.length;
    final done =
        plan.focusDone + quests.where((view) => view.isFinished).length;
    final rows = [
      for (final view in quests) _QuestRow(view),
      for (final task in plan.focus) _FocusRow(task, today: today),
    ];

    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(6, 4, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Row(
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 36),
                    child: Center(
                      heightFactor: 1,
                      child: RelicSectionTitle(
                        title,
                        info: now && total > 0
                            ? l10n.focusDone(done, total)
                            : null,
                      ),
                    ),
                  ),
                ),
                if (!now)
                  TextButton(
                    onPressed: () =>
                        ref.read(viewedWeekProvider.notifier).show(0),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(left: 10),
                      foregroundColor: c.accent,
                      minimumSize: const Size(0, 36),
                    ),
                    child: Text(l10n.toThisWeek),
                  ),
              ],
            ),
          ),
          if (total == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
              child: DashedBox(
                color: c.gold,
                onTap: () =>
                    context.push('/rencana-minggu/${toIsoDate(plan.monday)}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.noWeekFocusTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.noWeekFocusBody,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (wideLayout(context))
            for (var at = 0; at < rows.length; at += _perRow)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = at; i < at + _perRow; i++)
                    if (i < rows.length)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: rows[i],
                        ),
                      )
                    else if (at > 0)
                      // Lebar kolomnya sama dengan baris di atasnya.
                      const Spacer(),
                ],
              )
          else
            ...rows,
        ],
      ),
    );
  }
}

/// Questline tidak dicentang di sini. Mengetuknya membuka detailnya.
class _QuestRow extends StatelessWidget {
  const _QuestRow(this.view);

  final QuestlineView view;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final done = view.isFinished;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.push('/questline/${view.questline.id}'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Icon(
                  done ? Icons.check : Icons.map_outlined,
                  size: 20,
                  color: done ? c.accent : c.goldTitle,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 3,
                child: Text(
                  view.focusTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: done ? c.textSecondary : c.text,
                    fontSize: 15.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Text(
                  done
                      ? AppLocalizations.of(context).done
                      : view.focusCount(AppLocalizations.of(context)),
                  textAlign: TextAlign.end,
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FocusRow extends ConsumerWidget {
  const _FocusRow(this.task, {required this.today});

  final Task task;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final info = switch (task) {
      Task(isDone: true) => l10n.done,
      Task(isMissed: true) => l10n.missed,
      Task(:final subtasksTotal) when subtasksTotal > 0 => l10n.subtaskCount(
        task.subtasksDone,
        subtasksTotal,
      ),
      Task(plannedDate: final day?) when day == today => l10n.dayToday,
      Task(plannedDate: final day?) => shortDate(day, l10n.localeName),
      _ => l10n.noDay,
    };
    return Row(
      children: [
        RelicCheckbox(
          value: task.isDone,
          missed: task.isMissed,
          label: task.title,
          dense: true,
          ring: task.ring(c),
          onChanged: (done) async {
            ChangeTimer.start();
            final repository = await ref.read(taskRepositoryProvider.future);
            await repository.setDone(task.id, done: done);
          },
        ),
        const SizedBox(width: 4),
        Expanded(
          child: InkWell(
            onTap: () => showTaskDetailSheet(context, task.id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: StrikeText(
                      task.title,
                      struck: task.isDone,
                      struckColor: c.textSecondary,
                      maxLines: 2,
                      style: TextStyle(
                        color: task.isMissed ? c.textSecondary : c.text,
                        fontSize: 15.5,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Text(
                      info,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: task.isMissed ? c.missedText : c.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
