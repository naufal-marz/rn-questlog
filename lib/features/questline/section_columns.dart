import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/strike_text.dart';
import '../../core/widgets/write_box.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import 'questline_actions.dart';
import 'questline_labels.dart';
import 'questline_view.dart';

/// Milestone atau kelompok sebagai kolom berdampingan, di tampilan komputer.
/// Yang tidak muat bisa digeser ke samping.
class SectionColumns extends ConsumerStatefulWidget {
  const SectionColumns(this.view, {super.key, required this.today});

  final QuestlineView view;
  final DateTime today;

  @override
  ConsumerState<SectionColumns> createState() => _SectionColumnsState();
}

class _SectionColumnsState extends ConsumerState<SectionColumns> {
  static const _narrowest = 220.0;
  static const _gap = 14.0;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = widget.view;
    final questline = view.questline;
    final named = [...view.sections.where((s) => s.section != null)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RelicSectionTitle(
          questline.isStaged ? l10n.milestone : l10n.group,
          info: questline.isStaged
              ? l10n.sectionsFinished(
                  named.where((s) => s.isFinished).length,
                  named.length,
                )
              : l10n.groupCount(named.length),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (_, box) {
            final count = view.sections.length + 1;
            final width = math.max(
              _narrowest,
              (box.maxWidth - _gap * (count - 1)) / math.max(count, 3),
            );
            return Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  scrollbars: false,
                  dragDevices: PointerDeviceKind.values.toSet(),
                ),
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.fromLTRB(3, 4, 3, 16),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, section) in view.sections.indexed)
                          Padding(
                            padding: const EdgeInsets.only(right: _gap),
                            child: SizedBox(
                              width: width,
                              child: _Section(
                                view,
                                section,
                                number: i + 1,
                                today: widget.today,
                              ),
                            ),
                          ),
                        SizedBox(
                          width: width,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: WriteBox(
                              label: questline.isStaged
                                  ? l10n.addMilestone
                                  : l10n.addGroup,
                              onAdd: (name) => changeQuestline(
                                ref,
                                (r) => r.addSection(questline.id, name),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Section extends ConsumerWidget {
  const _Section(
    this.view,
    this.section, {
    required this.number,
    required this.today,
  });

  final QuestlineView view;
  final SectionView section;
  final int number;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final questline = view.questline;
    final target = section.section;
    final tasks = section.tasks;
    final now =
        questline.isStaged && !questline.isDone && section == view.current;
    final name = target?.name ?? l10n.withoutSection;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.panel,
        shadows: [if (now) BoxShadow(color: c.glow, spreadRadius: 4)],
        shape: cutCorners(
          12,
          color: now ? c.gold : c.goldPale,
          width: now ? 1.8 : 1.3,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (questline.isStaged) ...[
                  if (target == null)
                    const RelicBadge.icon(Icons.more_horiz)
                  else if (section.isFinished)
                    const RelicBadge.icon(Icons.check, lit: true)
                  else
                    RelicBadge.number(number, lit: now),
                  const SizedBox(width: 6),
                ] else
                  const SizedBox(width: 4, height: 34),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          name,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: titleFont,
                            color: c.goldTitle,
                            fontSize: 13.5,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        l10n.countOf(section.done, tasks.length),
                        style: TextStyle(color: c.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (target != null)
                  IconButton(
                    tooltip: l10n.sectionMenu(name),
                    onPressed: () =>
                        showSectionMenu(context, ref, questline, section),
                    color: c.text,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 40,
                    ),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.more_horiz, size: 20),
                  ),
              ],
            ),
            RelicProgressLine(
              value: tasks.isEmpty ? 0 : section.done / tasks.length,
            ),
            const SizedBox(height: 4),
            for (final task in tasks)
              _TaskCard(
                task,
                key: ValueKey(task.id),
                info: _info(task, l10n),
                next: now && task.id == view.next?.id,
                late: task.isOpen && (task.dueDate?.isBefore(today) ?? false),
              ),
            if (tasks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 18,
                ),
                child: Text(
                  l10n.noTasksYet,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary, fontSize: 13.5),
                ),
              ),
            const Spacer(),
            if (target != null) ...[
              const SizedBox(height: 6),
              DashedButton(
                label: l10n.addTaskHere,
                onTap: () => showQuickAddSheet(
                  context,
                  questlineId: questline.id,
                  sectionId: target.id,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _info(Task task, AppLocalizations l10n) {
    if (task.isMissed) return l10n.missed;
    if (view.questline.isStaged) {
      return task.isDone ? null : planLabel(task, today, l10n);
    }
    final due = task.dueDate;
    return due == null ? null : shortDate(due, l10n.localeName);
  }
}

class _TaskCard extends ConsumerWidget {
  const _TaskCard(
    this.task, {
    super.key,
    required this.info,
    required this.next,
    required this.late,
  });

  final Task task;
  final String? info;

  /// Langkah berikutnya, dibingkai biru.
  final bool next;
  final bool late;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Material(
        color: !task.isOpen
            ? c.mutedPanel
            : next
            ? Color.lerp(c.panel, c.glow, 0.5)
            : c.panel,
        shape: cutCorners(
          8,
          color: task.isMissed
              ? c.missedLine
              : task.isDone
              ? c.mutedLine
              : next
              ? c.accent
              : c.goldPale,
          width: next ? 1.6 : 1.2,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showTaskDetailSheet(context, task.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(2, 4, 10, 4),
            child: Row(
              children: [
                RelicCheckbox(
                  value: task.isDone,
                  missed: task.isMissed,
                  label: task.title,
                  dense: true,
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
                      StrikeText(
                        task.title,
                        struck: task.isDone,
                        struckColor: c.textSecondary,
                        maxLines: 3,
                        style: TextStyle(
                          color: task.isMissed ? c.textSecondary : c.text,
                          fontSize: 14.5,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (info case final info?)
                        Text(
                          info,
                          style: TextStyle(
                            color: task.isMissed
                                ? c.missedText
                                : late
                                ? c.danger
                                : next
                                ? c.accent
                                : c.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                    ],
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
