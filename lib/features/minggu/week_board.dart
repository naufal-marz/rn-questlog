import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/strike_text.dart';
import '../tugas/quick_add_sheet.dart';
import '../questline/questline_icons.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import 'draggable_task.dart';
import 'viewed_week.dart';
import 'week_plan.dart';

/// Tujuh hari berdampingan di tampilan komputer. Tugas bisa ditarik ke hari
/// lain, dan mengetuknya tetap membuka Detail Tugas.
class WeekBoard extends ConsumerWidget {
  const WeekBoard({super.key, required this.plan, required this.today});

  final WeekPlan plan;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final week = ref.read(viewedWeekProvider.notifier);

    Future<void> move(Task task, DateTime? day) async {
      ChangeTimer.start();
      final tasks = await ref.read(taskRepositoryProvider.future);
      await tasks.planDays(plan.monday, {task.id: day});
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final (icon, tooltip, step) in [
              (Icons.chevron_left, l10n.previousWeek, -1),
              (Icons.chevron_right, l10n.followingWeek, 1),
            ]) ...[
              if (step > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    weekRange(plan.monday, l10n.localeName),
                    style: TextStyle(
                      color: c.goldTitle,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              IconButton(
                tooltip: tooltip,
                onPressed: () => week.show(week.offset + step),
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(28),
                  fixedSize: const Size.square(28),
                  padding: EdgeInsets.zero,
                  backgroundColor: c.panel,
                  foregroundColor: c.accent,
                  shape: cutCorners(8),
                  side: BorderSide(color: c.gold, width: 1.2),
                ),
                icon: Icon(icon, size: 18),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: c.panel,
                    shape: cutCorners(12, color: c.goldPale, width: 1.3),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, day) in plan.days.indexed)
                    Expanded(
                      // Yang sudah lewat menyempit, hari ini paling lebar.
                      flex: day.day.isBefore(today)
                          ? 5
                          : day.day == today
                          ? 13
                          : 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border:
                              i > 0 &&
                                  day.day != today &&
                                  plan.days[i - 1].day != today
                              ? Border(left: BorderSide(color: c.divider))
                              : null,
                        ),
                        child: _Day(day, today: today, onMove: move),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        TaskDropArea(
          accepts: (task) => task.plannedDate != null && task.isOpen,
          onDrop: (task) => move(task, null),
          builder: (context, over) => DecoratedBox(
            decoration: ShapeDecoration(
              color: over ? c.glow : c.glow.withValues(alpha: 0),
              shape: cutCorners(9),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  SizedBox(
                    width: 170,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.unscheduled,
                          style: TextStyle(
                            color: c.text,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.dragHint,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: DraggableChips(
                      showQuest: true,
                      plan.unscheduled,
                      onTap: (task) => showTaskDetailSheet(context, task.id),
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

class _Day extends StatefulWidget {
  const _Day(this.plan, {required this.today, required this.onMove});

  final DayPlan plan;
  final DateTime today;
  final Future<void> Function(Task task, DateTime day) onMove;

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> {
  /// Sisanya dibuka lewat "3 tugas lagi".
  static const _short = 6;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final DayPlan(:day, :open, :done, :missed) = widget.plan;
    final now = day == widget.today;
    final past = day.isBefore(widget.today);
    final tasks = widget.plan.all;
    final hidden = tasks.length - _short;

    final date = DateFormat.E(l10n.localeName).format(day);
    final content = Padding(
      padding: EdgeInsets.fromLTRB(now ? 12 : 6, 14, now ? 12 : 6, 10),
      child: Column(
        children: [
          Semantics(
            label: DateFormat.MMMMEEEEd(l10n.localeName).format(day),
            excludeSemantics: true,
            child: now
                ? _TodayTitle(day)
                : Column(
                    children: [
                      Text(
                        date,
                        style: TextStyle(color: c.textSecondary, fontSize: 13),
                      ),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontFamily: titleFont,
                          color: past ? c.textSecondary : c.text,
                          fontSize: 21,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 14),
          if (past) ...[
            if (done.isNotEmpty) ...[
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: c.glow,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, size: 17, color: c.accent),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.countDone(done.length),
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 6),
            ],
            if (missed.isNotEmpty) ...[
              SizedBox.square(
                dimension: 28,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: c.dangerSoft,
                    shape: cutCorners(8),
                  ),
                  child: Icon(Icons.remove, size: 17, color: c.missedText),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.countMissed(missed.length),
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 6),
            ],
            if (open.isNotEmpty)
              Text(
                l10n.countOpen(open.length),
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
          ] else ...[
            for (final task in _all ? tasks : tasks.take(_short))
              _TaskLine(task, key: ValueKey(task.id), wide: now),
            if (hidden > 0)
              TextButton(
                onPressed: () => setState(() => _all = !_all),
                child: Text(
                  _all ? l10n.showLess : l10n.moreTasks(hidden),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
          const Spacer(),
          if (now) ...[
            Divider(height: 14, color: c.divider),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => showQuickAddSheet(context),
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      foregroundColor: c.accent,
                    ),
                    icon: const Icon(Icons.add, size: 20),
                    label: Text(l10n.addTask),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );

    return TaskDropArea(
      accepts: (task) => !past && task.isOpen && task.plannedDate != day,
      onDrop: (task) => widget.onMove(task, day),
      builder: (context, over) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 400),
        child: now
            ? CustomPaint(
                painter: _TodayFrame(c, over: over),
                child: content,
              )
            : AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: ShapeDecoration(
                  color: over ? c.glow : c.glow.withValues(alpha: 0),
                  shape: cutCorners(
                    9,
                    color: over ? c.accentSoft : null,
                    width: 1.4,
                  ),
                ),
                child: content,
              ),
      ),
    );
  }
}

class _TodayTitle extends StatelessWidget {
  const _TodayTitle(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return InkWell(
      onTap: () => context.go('/hari-ini'),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: c.button,
              shape: cutCorners(10, color: c.gold, width: 1.3),
            ),
            child: Text(
              '${day.day}',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: c.onButton,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.EEEE(l10n.localeName).format(day),
                  style: TextStyle(
                    color: c.accent,
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l10n.dayToday,
                  style: TextStyle(color: c.textSecondary, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskLine extends ConsumerWidget {
  const _TaskLine(this.task, {super.key, required this.wide});

  final Task task;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    return DraggableTask(
      task: task,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
            child: InkWell(
              onTap: () => showTaskDetailSheet(context, task.id),
              child: Container(
                constraints: const BoxConstraints(minHeight: 38),
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.centerLeft,
                child: StrikeText(
                  task.title,
                  struck: task.isDone,
                  struckColor: c.textSecondary,
                  maxLines: 2,
                  style: TextStyle(
                    color: task.isMissed ? c.textSecondary : c.text,
                    fontSize: wide ? 15 : 14,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          if (task.questlineName case final quest? when !task.isDone)
            Padding(
              // Sejajar dengan baris pertama nama tugasnya.
              padding: const EdgeInsets.only(left: 4, top: 8),
              child: QuestBadge(task.questlineIcon, name: quest, size: 22),
            ),
        ],
      ),
    );
  }
}

/// Bingkai emas ganda di kolom hari ini, sedikit menonjol dari lembarnya.
class _TodayFrame extends CustomPainter {
  _TodayFrame(this.colors, {required this.over});

  final RelicColors colors;
  final bool over;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final frame = Rect.fromLTRB(0, -4, size.width, size.height + 4);
    void box(Rect rect, double cut, {Color? fill, Color? line, double w = 1}) {
      final path = cutCorners(cut).getOuterPath(rect);
      if (fill != null) canvas.drawPath(path, Paint()..color = fill);
      if (line != null) {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w
            ..color = line,
        );
      }
    }

    box(frame.inflate(4), 15, fill: c.glow);
    box(frame, 12, fill: over ? c.glow : c.panel, line: c.gold, w: 1.8);
    box(frame.deflate(4), 9, line: c.gold, w: 0.8);
  }

  @override
  bool shouldRepaint(_TodayFrame old) =>
      old.colors != colors || old.over != over;
}
