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
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/strike_text.dart';
import '../questline/questline_icons.dart';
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

    return _FocusFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 32),
                  child: Center(
                    heightFactor: 1,
                    child: RelicSectionTitle(
                      title,
                      info: now && total > 0 ? '$done / $total' : null,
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
          // Minggu yang sudah lewat tidak diajak merencanakan.
          if (total == 0 && plan.monday.isBefore(thisWeek))
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
              child: Text(
                l10n.noFocusThatWeek,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 15),
              ),
            )
          else if (total == 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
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
                        child: DecoratedBox(
                          // Garis tipis di antara dua fokus.
                          decoration: BoxDecoration(
                            border: i == at
                                ? null
                                : Border(left: BorderSide(color: c.goldPale)),
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              i == at ? 0 : 10,
                              2,
                              14,
                              4,
                            ),
                            child: rows[i],
                          ),
                        ),
                      )
                    else if (at > 0)
                      // Lebar kolomnya sama dengan baris di atasnya.
                      const Spacer(),
                ],
              )
          else
            for (final (i, row) in rows.indexed) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 44),
                  child: Divider(height: 1, color: c.divider),
                ),
              row,
            ],
        ],
      ),
    );
  }
}

/// Bingkai emas berlapis dengan sinar tipis di luarnya.
class _FocusFrame extends StatelessWidget {
  const _FocusFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _FramePainter(c.focusFill, c.gold, c.glow),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(19, 13, 19, 14),
        child: child,
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.fill, this.gold, this.glow);

  final Color fill;
  final Color gold;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    Path frame(double inset, double cut) =>
        cutCorners(cut).getOuterPath((Offset.zero & size).deflate(inset));
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(frame(2.5, 18), stroke(glow, 5))
      ..drawPath(frame(5, 16), Paint()..color = fill)
      ..drawPath(frame(6, 15.5), stroke(gold, 2))
      ..drawPath(frame(11, 12.5), stroke(gold, .8));
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.fill != fill || old.gold != gold || old.glow != glow;
}

/// Isi satu fokus: kotaknya di kiri, lalu nama dan keterangannya. Di komputer
/// ada garis kemajuan di bawahnya.
class _FocusLine extends StatelessWidget {
  const _FocusLine({
    required this.mark,
    required this.title,
    required this.info,
    required this.progress,
    required this.onTap,
    this.infoColor,
  });

  final Widget mark;
  final Widget title;
  final String info;
  final Color? infoColor;

  /// 0 sampai 1.
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final wide = wideLayout(context);
    final text = Row(
      children: [
        Expanded(flex: 3, child: title),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Text(
            info,
            textAlign: TextAlign.end,
            style: TextStyle(color: infoColor ?? c.textSecondary, fontSize: 13),
          ),
        ),
      ],
    );
    return Row(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        SizedBox(width: 40, child: Center(child: mark)),
        const SizedBox(width: 4),
        Expanded(
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  text,
                  if (wide) ...[
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 3,
                        color: c.accent,
                        backgroundColor: c.goldPale,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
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
    final l10n = AppLocalizations.of(context);
    final done = view.isFinished;
    void open() => context.push('/questline/${view.questline.id}');
    return Semantics(
      button: true,
      child: InkWell(
        onTap: open,
        child: _FocusLine(
          mark: QuestBadge(view.questline.icon, size: 27, solid: done),
          title: StrikeText(
            view.focusTitle,
            struck: done,
            struckColor: c.textSecondary,
            maxLines: 2,
            style: TextStyle(
              color: c.text,
              fontSize: 15.5,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
          info: done ? l10n.done : view.focusCount(l10n),
          progress: done ? 1 : view.focusProgress,
          onTap: open,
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
    final due = task.dueDate;
    final late = task.isOpen && due != null && due.isBefore(today);
    final info = switch (task) {
      Task(isDone: true) => l10n.done,
      Task(isMissed: true) => l10n.missed,
      _ when late => l10n.dueDay(relativeDay(due, today, l10n)).capitalized,
      Task(:final subtasksTotal) when subtasksTotal > 0 => l10n.subtaskCount(
        task.subtasksDone,
        subtasksTotal,
      ),
      Task(plannedDate: final day?) when day == today => l10n.dayToday,
      Task(plannedDate: final day?) => shortDate(day, l10n.localeName),
      _ => l10n.noDay,
    };
    return _FocusLine(
      mark: RelicCheckbox(
        value: task.isDone,
        missed: task.isMissed,
        label: task.title,
        large: true,
        box: const Size(40, 32),
        ring: task.ring(c),
        onChanged: (done) async {
          ChangeTimer.start();
          final repository = await ref.read(taskRepositoryProvider.future);
          await repository.setDone(task.id, done: done);
        },
      ),
      title: StrikeText(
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
      info: info,
      infoColor: task.isMissed
          ? c.missedText
          : late
          ? c.danger
          : null,
      progress: task.isDone
          ? 1
          : task.subtasksTotal == 0
          ? 0
          : task.subtasksDone / task.subtasksTotal,
      onTap: () => showTaskDetailSheet(context, task.id),
    );
  }
}
