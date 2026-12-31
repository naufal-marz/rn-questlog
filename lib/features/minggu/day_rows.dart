import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/dashed_box.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import '../tugas/task.dart';
import '../tugas/task_repository.dart';
import '../tugas/task_row.dart';
import 'draggable_task.dart';
import 'unscheduled_chips.dart';
import 'week_plan.dart';

/// Panel berisi tujuh hari, dan "Belum dijadwalkan" di bawahnya. Mengetuk hari
/// ini membuka Hari Ini, dan mengetuk hari lain membuka daftar tugasnya di
/// tempat. Tugas ditekan dan ditahan, lalu diseret ke hari lain.
class DayRows extends ConsumerStatefulWidget {
  const DayRows({super.key, required this.plan, required this.today});

  final WeekPlan plan;
  final DateTime today;

  @override
  ConsumerState<DayRows> createState() => _DayRowsState();
}

class _DayRowsState extends ConsumerState<DayRows> {
  final _open = <DateTime>{};
  var _dragging = false;
  EdgeDraggingAutoScroller? _scroller;

  @override
  void dispose() {
    _scroller?.stopAutoScroll();
    super.dispose();
  }

  Future<void> _move(Task task, DateTime? day) async {
    ChangeTimer.start();
    final tasks = await ref.read(taskRepositoryProvider.future);
    await tasks.planDays(widget.plan.monday, {task.id: day});
  }

  void _start() {
    unawaited(HapticFeedback.vibrate());
    // Sudah pernah menarik, jadi petunjuknya tidak perlu lagi.
    unawaited(markHint(ref.read(hintRepositoryProvider.future), Hint.dragDrop));
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null) {
      _scroller = EdgeDraggingAutoScroller(scrollable, velocityScalar: 20);
    }
    setState(() => _dragging = true);
  }

  /// Layar ikut bergulir saat tugas dibawa ke tepi atas atau bawah. Tepi atas
  /// tertutup header, jadi daerahnya dibuat lebih tinggi.
  void _update(DragUpdateDetails details) {
    final Offset(:dx, :dy) = details.globalPosition;
    _scroller?.startAutoScrollIfNecessary(
      Rect.fromLTRB(dx, dy - 190, dx + 1, dy + 50),
    );
  }

  void _end() {
    _scroller?.stopAutoScroll();
    _scroller = null;
    if (mounted) setState(() => _dragging = false);
  }

  Widget _draggable(Task task, Widget child) => LongPressDraggable<Task>(
    key: ValueKey(task.id),
    data: task,
    maxSimultaneousDrags: task.isOpen ? 1 : 0,
    // Getarnya diatur sendiri, yang bawaan terlalu halus.
    hapticFeedbackOnStart: false,
    dragAnchorStrategy: pointerDragAnchorStrategy,
    // Di atas jari, supaya tidak tertutup.
    feedback: DraggedTask(
      task.title,
      colors: context.relic,
      offset: const Offset(-40, -62),
    ),
    childWhenDragging: Opacity(opacity: 0.35, child: child),
    onDragStarted: _start,
    onDragUpdate: _update,
    onDragCompleted: _end,
    onDraggableCanceled: (_, _) => _end(),
    child: child,
  );

  /// Hari yang dibuka dan berisi tugas belum selesai bisa disorot petunjuk
  /// tarik dan lepas. Gambarnya memakai hari sesudahnya sebagai tujuan.
  Widget _hinted(List<DayPlan> days, int i, Widget child) {
    final plan = days[i];
    final task = plan.all.where((task) => task.isOpen).lastOrNull;
    final next = days[i + 1 < days.length ? i + 1 : i - 1].day;
    final locale = AppLocalizations.of(context).localeName;
    return HintAnchor(
      Hint.dragDrop,
      enabled: _open.contains(plan.day) && task != null,
      subject: task?.title,
      detail: '${DateFormat('E', locale).format(next)}    ${next.day}',
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    final today = widget.today;
    final days = widget.plan.days;
    final unscheduled = widget.plan.unscheduled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RelicPanel(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              for (final (i, plan) in days.indexed) ...[
                // Hari ini sudah punya kotak sendiri, jadi tanpa garis pemisah.
                if (i > 0 && plan.day != today && days[i - 1].day != today)
                  Divider(
                    height: 1,
                    indent: 10,
                    endIndent: 10,
                    color: c.divider,
                  ),
                TaskDropArea(
                  accepts: (task) =>
                      !plan.day.isBefore(today) &&
                      task.isOpen &&
                      task.plannedDate != plan.day,
                  onDrop: (task) => _move(task, plan.day),
                  builder: (context, over) => _hinted(
                    days,
                    i,
                    _DayRow(
                      plan,
                      today: today,
                      over: over,
                      open: _open.contains(plan.day),
                      draggable: _draggable,
                      onToggle: () => setState(
                        () => _open.remove(plan.day) || _open.add(plan.day),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (unscheduled.isNotEmpty || _dragging) ...[
          const SizedBox(height: 20),
          TaskDropArea(
            accepts: (task) => task.isOpen && task.plannedDate != null,
            onDrop: (task) => _move(task, null),
            builder: (context, over) => DecoratedBox(
              decoration: ShapeDecoration(
                color: over ? c.glow : c.glow.withValues(alpha: 0),
                shape: cutCorners(9),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  UnscheduledChips(unscheduled, wrap: _draggable),
                  if (_dragging)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: DashedBox(
                        color: c.chipBorder,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            l10n.dropUnscheduled,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow(
    this.plan, {
    required this.today,
    required this.open,
    required this.over,
    required this.draggable,
    required this.onToggle,
  });

  final DayPlan plan;
  final DateTime today;
  final bool open;

  /// Ada tugas yang sedang diseret di atasnya.
  final bool over;
  final Widget Function(Task task, Widget child) draggable;
  final VoidCallback onToggle;

  /// Keterangan satu baris, dan angka di kanan. Tanpa angka berarti semua
  /// tugasnya sudah selesai.
  static (String, int?) _summary(
    DayPlan plan,
    AppLocalizations l10n, {
    required bool past,
  }) {
    final DayPlan(:open, :done, :missed) = plan;
    if (plan.all.isEmpty) {
      return (past ? l10n.noTasksThatDay : l10n.noTasksYet, 0);
    }
    if (open.isEmpty && missed.isEmpty) {
      return (l10n.countDone(done.length), null);
    }
    if (past || open.isEmpty) {
      return (
        [
          if (done.isNotEmpty) l10n.countDone(done.length),
          if (open.isNotEmpty) l10n.countOpen(open.length),
          if (missed.isNotEmpty) l10n.countMissed(missed.length),
        ].join(', '),
        open.length + missed.length,
      );
    }
    return (
      open.length <= 2
          ? open.map((Task task) => task.title).join(', ')
          : l10n.andOthers(open.first.title, open.length - 1),
      open.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final now = plan.day == today;
    final past = plan.day.isBefore(today);
    final (text, count) = _summary(plan, l10n, past: past);
    final dim = past || count == 0;
    final empty = count == 0;

    final row = Material(
      color: now || over ? c.glow : c.glow.withValues(alpha: 0),
      shape: cutCorners(
        7,
        color: over
            ? c.accent
            : now
            ? c.accentSoft
            : null,
        width: over ? 1.6 : 1.1,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: now
            ? () => context.go('/hari-ini')
            : empty
            ? null
            : onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 18, 4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Row(
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.5,
                  child: SizedBox(
                    // Dihitung dari ukuran hurufnya. Android memperbesar angka
                    // besar lebih sedikit, jadi scale(60) tidak cukup lebar.
                    width:
                        MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 1.5)
                            .scale(14) *
                        60 /
                        14,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: DateFormat.E(l10n.localeName)
                                .format(plan.day),
                            style: TextStyle(
                              color: dim ? c.textSecondary : c.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: '  ${plan.day.day}',
                            style: TextStyle(color: c.textSecondary),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      semanticsLabel: DateFormat.MMMMEEEEd(l10n.localeName)
                          .format(plan.day),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: dim ? c.textSecondary : c.text,
                      fontSize: 14,
                      fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (count == null)
                  Icon(Icons.check, size: 17, color: c.accent)
                else if (count > 0)
                  Text(
                    '$count',
                    style: TextStyle(
                      color: now
                          ? c.accent
                          : past
                          ? c.textSecondary
                          : c.text,
                      fontSize: 14,
                      fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                // Mengetuk hari ini membuka Hari Ini, jadi daftarnya (untuk
                // diseret) punya tombol sendiri.
                if (now && plan.all.isNotEmpty)
                  IconButton(
                    tooltip: l10n.showDayTasks,
                    onPressed: onToggle,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 28,
                    ),
                    color: c.accent,
                    icon: Icon(
                      open
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            button: !empty || now,
            expanded: now || empty ? null : open,
            child: row,
          ),
        ),
        Fold(
          visible: open && !empty,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                for (final task in plan.all) draggable(task, TaskRow(task)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
