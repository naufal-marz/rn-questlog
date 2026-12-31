import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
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
class WeekBoard extends ConsumerStatefulWidget {
  const WeekBoard({super.key, required this.plan, required this.today});

  final WeekPlan plan;
  final DateTime today;

  @override
  ConsumerState<WeekBoard> createState() => _WeekBoardState();
}

class _WeekBoardState extends ConsumerState<WeekBoard> {
  /// Hari lewat yang sedang dibuka menjadi kartu.
  DateTime? _open;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  @override
  void didUpdateWidget(WeekBoard old) {
    super.didUpdateWidget(old);
    if (old.plan.monday != widget.plan.monday) _open = null;
  }

  /// Esc menutup kartunya, kecuali ada panel atau dialog di atas halaman.
  bool _onKey(KeyEvent event) {
    if (_open == null ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape ||
        !(ModalRoute.of(context)?.isCurrent ?? false)) {
      return false;
    }
    setState(() => _open = null);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final WeekBoard(:plan, :today) = widget;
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
        LayoutBuilder(
          builder: (context, box) => _days(context, box.maxWidth, move),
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

  Widget _days(
    BuildContext context,
    double width,
    Future<void> Function(Task, DateTime) move,
  ) {
    final WeekBoard(:plan, :today) = widget;
    final c = context.relic;
    // Kartunya tertutup sendiri kalau harinya sudah kosong.
    final open = plan.days.any((d) => d.day == _open && d.all.isNotEmpty)
        ? _open
        : null;
    // Perbandingan lebarnya, dalam seperseratus. Yang sudah lewat menyempit,
    // hari ini paling lebar.
    int flexOf(DateTime day) => day == open
        ? 165
        : day.isBefore(today)
        ? 70
        : day == today
        ? (open == null ? 170 : 160)
        : 100;
    final total = plan.days.fold(0, (sum, d) => sum + flexOf(d.day));
    final narrow = open != null && width < 840;
    final still = MediaQuery.disableAnimationsOf(context);

    // Petunjuk tarik dan lepas menyorot hari yang berisi tugas dan hari di
    // sebelahnya.
    bool movable(DayPlan day) => day.all.any((task) => task.isOpen);
    var from = plan.days.indexWhere(
      (day) => !day.day.isBefore(today) && movable(day),
    );
    if (from < 0) from = plan.days.indexWhere(movable);
    final source = from < 0 ? null : plan.days[from];
    final first = math.max(0, math.min(from, plan.days.length - 2));
    double widthOf(int start, int end) =>
        plan.days.sublist(start, end).fold(0, (sum, d) => sum + flexOf(d.day)) /
        total;
    // Batas kolom tujuan di dalam bagian yang disorot, 0 sampai 1.
    var target = (0.5, 1.0);
    if (from >= 0 && plan.days.length > 1) {
      final split = widthOf(first, first + 1) / widthOf(first, first + 2);
      target = from == first ? (split, 1.0) : (0.0, split);
    }

    final board = IntrinsicHeight(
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
                TweenAnimationBuilder<double>(
                  tween: Tween(end: flexOf(day.day).toDouble()),
                  duration: still ? Duration.zero : _openTime,
                  curve: Curves.easeInOut,
                  builder: (_, flex, child) =>
                      Expanded(flex: flex.round(), child: child!),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border:
                          i > 0 &&
                              ![
                                day.day,
                                plan.days[i - 1].day,
                              ].any((d) => d == today || d == open)
                          ? Border(left: BorderSide(color: c.divider))
                          : null,
                    ),
                    child: _Day(
                      day,
                      today: today,
                      onMove: move,
                      expanded: day.day == open,
                      // Yang muat di kolom selebar itu.
                      nameSize: width * flexOf(day.day) / total < 165
                          ? 15.5
                          : 17,
                      showQuest: !narrow || day.day == open,
                      onToggle: day.day.isBefore(today) && day.all.isNotEmpty
                          ? () => setState(
                              () => _open = day.day == open ? null : day.day,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
    return HintAnchor(
      Hint.dragDrop,
      enabled: source != null,
      subject: source?.all.lastWhere((task) => task.isOpen).title,
      detail: 'kolom:${target.$1},${target.$2}',
      // Cukup bagian atas dua hari itu: judul hari dan beberapa tugas.
      focus: (size) => Rect.fromLTWH(
        widthOf(0, first) * size.width,
        0,
        widthOf(first, first + 2) * size.width,
        math.min(size.height, 214),
      ),
      child: board,
    );
  }
}

const _openTime = Duration(milliseconds: 300);

class _Day extends StatefulWidget {
  const _Day(
    this.plan, {
    required this.today,
    required this.onMove,
    required this.expanded,
    required this.nameSize,
    required this.showQuest,
    required this.onToggle,
  });

  final DayPlan plan;
  final DateTime today;
  final Future<void> Function(Task task, DateTime day) onMove;

  /// Hari lewat yang sedang menjadi kartu.
  final bool expanded;
  final double nameSize;
  final bool showQuest;

  /// Kosong berarti tidak bisa dibuka.
  final VoidCallback? onToggle;

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> with SingleTickerProviderStateMixin {
  /// Sisanya dibuka lewat "3 tugas lagi".
  static const _short = 6;
  var _all = false;

  late final _turn = AnimationController(
    vsync: this,
    duration: _openTime,
    value: widget.expanded ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Day old) {
    super.didUpdateWidget(old);
    if (old.expanded == widget.expanded) return;
    if (!widget.expanded) _all = false;
    final target = widget.expanded ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.value = target;
    } else {
      _turn.animateTo(target);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  Widget _more(AppLocalizations l10n, int hidden) => TextButton(
    onPressed: () => setState(() => _all = !_all),
    child: Text(
      _all ? l10n.showLess : l10n.moreTasks(hidden),
      textAlign: TextAlign.center,
    ),
  );

  /// Ringkasan hari lewat: selesai, terlewat, lalu belum selesai.
  List<Widget> _summary(AppLocalizations l10n, RelicColors c) {
    final DayPlan(:open, :done, :missed) = widget.plan;
    return [
      for (final (i, (mark, label)) in [
        if (done.isNotEmpty)
          (
            CustomPaint(
              painter: _Octagon(fill: c.glow),
              child: Icon(Icons.check, size: 17, color: c.accent),
            ),
            l10n.countDone(done.length),
          ),
        if (missed.isNotEmpty)
          (
            DecoratedBox(
              decoration: ShapeDecoration(
                color: c.dangerSoft,
                shape: cutCorners(8),
              ),
              child: Icon(Icons.remove, size: 17, color: c.missedText),
            ),
            l10n.countMissed(missed.length),
          ),
        if (open.isNotEmpty)
          (
            CustomPaint(painter: _Octagon(line: c.goldPale)),
            l10n.countOpen(open.length),
          ),
      ].indexed) ...[
        if (i > 0) const SizedBox(height: 18),
        SizedBox.square(dimension: 28, child: mark),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: c.textSecondary, fontSize: 13),
        ),
      ],
    ];
  }

  /// Tanggal di atas kolom biasa.
  Widget _date(AppLocalizations l10n, RelicColors c, {required bool past}) =>
      Column(
        children: [
          Text(
            DateFormat.E(l10n.localeName).format(widget.plan.day),
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          ),
          Text(
            '${widget.plan.day.day}',
            style: TextStyle(
              fontFamily: titleFont,
              color: past ? c.textSecondary : c.text,
              fontSize: 21,
              height: 1.2,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );

  /// Isi kartu hari lewat: selesai paling atas, lalu belum, lalu terlewat.
  Widget _card(AppLocalizations l10n, RelicColors c) {
    final DayPlan(:day, :open, :done, :missed) = widget.plan;
    final tasks = [...done, ...open, ...missed];
    final hidden = tasks.length - _short;
    final counts = [
      if (done.isNotEmpty) l10n.countDone(done.length),
      if (open.isNotEmpty) l10n.countOpen(open.length),
      if (missed.isNotEmpty) l10n.countMissed(missed.length),
    ].join(', ');

    return Padding(
      // Satu garis emas tipis, supaya kartu hari ini tetap paling menonjol.
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.panel,
          shape: cutCorners(12, color: c.gold, width: 1.4),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Semantics(
                    button: true,
                    child: InkWell(
                      onTap: widget.onToggle,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 30, 8),
                        child: Row(
                          children: [
                            Text(
                              '${day.day}',
                              // Angkanya dibatasi supaya muat di kolom sempit.
                              textScaler: MediaQuery.textScalerOf(context)
                                  .clamp(maxScaleFactor: 1.3),
                              style: TextStyle(
                                fontFamily: titleFont,
                                color: c.textSecondary,
                                fontSize: 24,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    DateFormat.EEEE(l10n.localeName)
                                        .format(day),
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: c.text,
                                      fontSize: widget.nameSize,
                                      height: 1.2,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    counts,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: c.textSecondary,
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
                  Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      tooltip: l10n.close,
                      onPressed: widget.onToggle,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 36,
                        height: 36,
                      ),
                      color: c.textSecondary,
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final task in _all ? tasks : tasks.take(_short))
                _CardLine(task, key: ValueKey(task.id), today: widget.today),
              if (hidden > 0) _more(l10n, hidden),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final day = widget.plan.day;
    final now = day == widget.today;
    final past = day.isBefore(widget.today);
    final tasks = widget.plan.all;
    final hidden = tasks.length - _short;
    final fullDate = DateFormat.MMMMEEEEd(l10n.localeName).format(day);

    final content = Padding(
      padding: EdgeInsets.fromLTRB(now ? 12 : 6, 14, now ? 12 : 6, 10),
      child: Column(
        children: [
          Semantics(
            label: fullDate,
            excludeSemantics: true,
            child: now ? _TodayTitle(day) : _date(l10n, c, past: past),
          ),
          const SizedBox(height: 14),
          if (past)
            ..._summary(l10n, c)
          else ...[
            for (final task in _all ? tasks : tasks.take(_short))
              _TaskLine(
                task,
                key: ValueKey(task.id),
                wide: now,
                showQuest: widget.showQuest,
              ),
            if (hidden > 0) _more(l10n, hidden),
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

    // Ringkasan memudar dulu, baru daftar tugasnya muncul.
    final body = !past
        ? content
        : AnimatedBuilder(
            animation: _turn,
            builder: (_, _) {
              final t = _turn.value;
              if (t > 0.45) {
                return Opacity(
                  opacity: ((t - 0.45) / 0.55).clamp(0, 1),
                  child: _card(l10n, c),
                );
              }
              final closed = Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 8,
                  ),
                  child: InkWell(
                    onTap: widget.onToggle,
                    hoverColor: c.focusFill,
                    customBorder: cutCorners(9),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(1, 6, 1, 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            children: [
                              Semantics(
                                label: fullDate,
                                excludeSemantics: true,
                                child: _date(l10n, c, past: true),
                              ),
                              const SizedBox(height: 14),
                              ..._summary(l10n, c),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              return Opacity(opacity: (1 - t / 0.4).clamp(0, 1), child: closed);
            },
          );

    return TaskDropArea(
      accepts: (task) => !past && task.isOpen && task.plannedDate != day,
      onDrop: (task) => widget.onMove(task, day),
      builder: (context, over) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 400),
        child: now
            ? CustomPaint(
                painter: _TodayFrame(c, over: over),
                child: body,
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
                child: body,
              ),
      ),
    );
  }
}

/// Segi delapan penanda ringkasan hari lewat.
class _Octagon extends CustomPainter {
  _Octagon({this.fill, this.line});

  final Color? fill;
  final Color? line;

  @override
  void paint(Canvas canvas, Size size) {
    final path = octagon(size.center(Offset.zero), line == null ? 13 : 12.2);
    if (fill case final fill?) canvas.drawPath(path, Paint()..color = fill);
    if (line case final line?) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = line,
      );
    }
  }

  @override
  bool shouldRepaint(_Octagon old) => old.fill != fill || old.line != line;
}

/// Satu tugas di dalam kartu hari lewat.
class _CardLine extends ConsumerWidget {
  const _CardLine(this.task, {super.key, required this.today});

  final Task task;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final due = task.dueDate;
    final info = task.isMissed
        ? l10n.missed
        : task.isOpen && due != null && due.isBefore(today)
        ? l10n.dueDay(relativeDay(due, today, l10n))
        : null;
    return DraggableTask(
      task: task,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            RelicCheckbox(
              value: task.isDone,
              missed: task.isMissed,
              label: task.title,
              dense: true,
              box: const Size(34, 40),
              ring: task.ring(c),
              onChanged: (done) async {
                ChangeTimer.start();
                final tasks = await ref.read(taskRepositoryProvider.future);
                await tasks.setDone(task.id, done: done);
              },
            ),
            const SizedBox(width: 2),
            Expanded(
              child: InkWell(
                onTap: () => showTaskDetailSheet(context, task.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StrikeText(
                        task.title,
                        struck: task.isDone,
                        struckColor: c.textSecondary,
                        maxLines: 2,
                        style: TextStyle(
                          color: task.isOpen ? c.text : c.textSecondary,
                          fontSize: 15,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (info != null)
                        Text(
                          info,
                          style: TextStyle(
                            color: task.isMissed ? c.missedText : c.danger,
                            fontSize: 13,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (task.questlineName case final quest?)
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 6),
                child: QuestBadge(task.questlineIcon, name: quest, size: 22),
              ),
          ],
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
  const _TaskLine(
    this.task, {
    super.key,
    required this.wide,
    required this.showQuest,
  });

  final Task task;
  final bool wide;

  /// Disembunyikan di jendela sempit saat ada kartu terbuka.
  final bool showQuest;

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
          if (task.questlineName case final quest?
              when showQuest && !task.isDone)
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
