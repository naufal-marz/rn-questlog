import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/write_box.dart';
import '../kategori/category_repository.dart';
import '../questline/questline_icons.dart';
import '../questline/questline_labels.dart';
import '../questline/questline_view.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_choice_card.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import 'week_plan.dart';

/// Langkah kedua Rencanakan Minggu: Questline, Tenggat minggu ini, lalu Tugas
/// lain. Di komputer dua panel setinggi layar yang digulir masing-masing.
class FocusStep extends ConsumerWidget {
  const FocusStep({
    super.key,
    required this.quests,
    required this.tasks,
    required this.picked,
    required this.ticks,
    required this.brought,
    required this.monday,
    required this.today,
    required this.onToggle,
    required this.onTick,
  });

  final List<QuestlineView> quests;
  final List<Task> tasks;

  /// ID tugas dan questline yang terpilih, menurut urutan memilihnya.
  final List<String> picked;

  /// Centang tugas questline yang diubah dan belum disimpan.
  final Map<String, bool> ticks;

  /// Yang baru saja dibawa dari minggu lalu di langkah pertama.
  final Set<String> brought;
  final DateTime monday;
  final DateTime today;
  final ValueChanged<String> onToggle;
  final void Function(Task task, bool ticked) onTick;

  VoidCallback? _toggle(String id) =>
      picked.contains(id) || picked.length < maxWeekFocus
      ? () => onToggle(id)
      : null;

  Widget _title(
    String title,
    int count, {
    Color? dot,
    Color? dotGlow,
    double top = 4,
  }) => Padding(
    padding: EdgeInsets.fromLTRB(2, top, 2, 10),
    child: RelicSectionTitle(title, info: '$count', dot: dot, dotGlow: dotGlow),
  );

  Widget _card(
    BuildContext context, {
    required String id,
    required String title,
    required String info,
    bool urgent = false,
    bool isDone = false,
    Widget? icon,
  }) => ChoiceCard(
    key: ValueKey(id),
    title: title,
    info: info,
    urgent: urgent,
    isDone: isDone,
    icon: icon,
    gap: 6,
    minHeight: wideLayout(context) ? 52 : 50,
    fill: context.relic.focusFill,
    number: picked.indexOf(id) + 1,
    onTap: _toggle(id),
  );

  Widget _quest(BuildContext context, QuestlineView view) {
    final l10n = AppLocalizations.of(context);
    final id = view.questline.id;
    final sunday = addDays(monday, 6);
    var late = 0;
    var due = 0;
    for (final task in view.tasks) {
      final day = task.dueDate;
      if (!task.isOpen || day == null) continue;
      if (day.isBefore(today)) {
        late++;
      } else if (!day.isAfter(sunday)) {
        due++;
      }
    }
    final urgent = late + due > 0;
    final chosen = picked.contains(id);
    return Column(
      key: ValueKey('quest-$id'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(
          context,
          id: id,
          title: view.focusTitle,
          isDone: view.isFinished,
          urgent: urgent,
          info: [
            if (late > 0) l10n.lateCount(late),
            if (due > 0) l10n.dueWeekCount(due),
            if (!urgent) ...[
              view.focusCount(l10n),
              if (view.questline.dueDate case final day?)
                l10n.dueDay(shortDate(day, l10n.localeName)),
            ],
          ].join(' · '),
          icon: ExcludeSemantics(
            child: QuestBadge(view.questline.icon, size: 30, solid: chosen),
          ),
        ),
        if (chosen && view.pickable.isNotEmpty)
          _QuestTasks(
            tasks: view.pickable,
            ticks: ticks,
            monday: monday,
            onTick: onTick,
          ),
      ],
    );
  }

  Widget _task(
    BuildContext context,
    Task task,
    AppLocalizations l10n,
    Map<String, String> categories,
  ) {
    final due = task.isDone ? null : task.dueDate;
    final late = due != null && due.isBefore(today);
    final soon = due != null && !due.isAfter(addDays(monday, 6));
    final String state;
    if (task.isDone) {
      state = l10n.done.toLowerCase();
    } else if (late) {
      state = l10n.lateSince(shortDate(due, l10n.localeName));
    } else if (soon) {
      state = l10n.dueDay(shortDate(due, l10n.localeName));
    } else if (brought.contains(task.id)) {
      state = l10n.fromLastWeek;
    } else if (task.plannedDate case final day?) {
      state = shortDate(day, l10n.localeName);
    } else {
      state = l10n.unscheduledInline;
    }
    return _card(
      context,
      id: task.id,
      title: task.title,
      isDone: task.isDone,
      urgent: late,
      info: [?categories[task.categoryId], state].join(' · ').capitalized,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final categories = {
      for (final category in ref.watch(categoriesProvider).value ?? const [])
        category.id as String: category.label(l10n) as String,
    };
    final due = dueInWeek(tasks, monday);
    final others = otherChoices(tasks, monday);

    final questItems = [
      _title(l10n.tabQuestline, quests.length),
      for (final view in quests) _quest(context, view),
    ];
    final taskItems = [
      if (due.isNotEmpty) ...[
        _title(l10n.dueThisWeek, due.length, dot: c.dueDot, dotGlow: c.dueGlow),
        for (final task in due) _task(context, task, l10n, categories),
      ],
      if (others.isNotEmpty) ...[
        _title(l10n.otherTasksTitle, others.length, top: due.isEmpty ? 4 : 12),
        for (final task in others) _task(context, task, l10n, categories),
      ],
      if (due.isEmpty && others.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Text(
            l10n.noTasksToPick,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 15),
          ),
        ),
    ];
    final newTask = DashedButton(
      label: l10n.writeNewTask,
      onTap: () => showQuickAddSheet(context, week: monday),
    );

    if (!wideLayout(context)) {
      // Tombol "Tulis tugas baru" ada di bawah layar, di atas Lanjut.
      return SliverMainAxisGroup(
        slivers: [
          for (final items in [if (quests.isNotEmpty) questItems, taskItems])
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 14),
              sliver: RelicPanelSliver(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                sliver: SliverList.list(children: items),
              ),
            ),
        ],
      );
    }

    return SliverLayoutBuilder(
      builder: (context, box) => SliverToBoxAdapter(
        child: SizedBox(
          // Setinggi sisa layar. Di jendela pendek halamannya yang digulir.
          height: (box.viewportMainAxisExtent - box.precedingScrollExtent - 24)
              .clamp(
                MediaQuery.textScalerOf(context).scale(340),
                double.infinity,
              ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (quests.isNotEmpty) ...[
                Expanded(child: _Panel(items: questItems)),
                const SizedBox(width: 28),
              ],
              Expanded(
                child: _Panel(items: taskItems, bottom: newTask),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Panel yang isinya digulir sendiri. [bottom] tetap terlihat, dan di atasnya
/// isinya memudar.
class _Panel extends StatefulWidget {
  const _Panel({required this.items, this.bottom});

  final List<Widget> items;
  final Widget? bottom;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final fades = widget.bottom != null;
    Widget list = Scrollbar(
      controller: _scroll,
      child: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsets.only(right: 4, bottom: fades ? 20 : 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: widget.items,
        ),
      ),
    );
    if (fades) {
      list = Stack(
        children: [
          Positioned.fill(child: list),
          Positioned(
            left: 0,
            right: 8,
            bottom: 0,
            height: 26,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [c.panel.withValues(alpha: 0), c.panel],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(20, 10, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: list),
          if (widget.bottom case final bottom?) ...[
            const SizedBox(height: 6),
            Padding(padding: const EdgeInsets.only(right: 4), child: bottom),
          ],
        ],
      ),
    );
  }
}

/// Tugas di bawah questline yang dipilih. Yang dicentang masuk ke minggu ini.
class _QuestTasks extends StatefulWidget {
  const _QuestTasks({
    required this.tasks,
    required this.ticks,
    required this.monday,
    required this.onTick,
  });

  final List<Task> tasks;
  final Map<String, bool> ticks;
  final DateTime monday;
  final void Function(Task task, bool ticked) onTick;

  @override
  State<_QuestTasks> createState() => _QuestTasksState();
}

class _QuestTasksState extends State<_QuestTasks> {
  static const _short = 5;
  var _all = false;

  bool _ticked(Task task) =>
      widget.ticks[task.id] ?? task.isInWeek(widget.monday);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final tasks = widget.tasks;
    final hidden = tasks.length - _short;
    final size = wide ? 15.5 : 15.0;

    Widget row(Task task, {required bool line}) {
      final ticked = _ticked(task);
      final day = task.plannedDate;
      return Semantics(
        key: ValueKey('tick-${task.id}'),
        container: true,
        checked: ticked,
        child: InkWell(
          onTap: () => widget.onTick(task, !ticked),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Center(
                  child: CustomPaint(
                    size: const Size.square(18),
                    painter: _TickPainter(c, ticked),
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: line
                        ? Border(bottom: BorderSide(color: c.divider))
                        : null,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: wide ? 32 : 36),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Text(
                              task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.text,
                                fontSize: size,
                                height: 1.2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        if (day != null && mondayOf(day) == widget.monday) ...[
                          const SizedBox(width: 8),
                          Text(
                            shortDate(day, l10n.localeName),
                            style: TextStyle(
                              color: c.accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final shown = _all ? tasks : tasks.take(_short).toList();
    return Padding(
      padding: const EdgeInsets.only(left: 13, bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: c.accentSoft, width: 2)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 9, right: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 0, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        wide ? l10n.pickWhich : l10n.pickWhichShort,
                        style: TextStyle(color: c.textSecondary, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.countOf(tasks.where(_ticked).length, tasks.length),
                      style: TextStyle(
                        color: c.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              for (final (i, task) in shown.indexed)
                row(task, line: i < shown.length - 1 || hidden > 0),
              if (hidden > 0)
                Padding(
                  padding: const EdgeInsets.only(left: 29),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setState(() => _all = !_all),
                      style: TextButton.styleFrom(
                        foregroundColor: c.accent,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              _all ? l10n.showLess : l10n.moreTasks(hidden),
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _all
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kotak centang persegi bersudut potong, bukan lingkaran: mencentang di sini
/// belum menyelesaikan tugasnya.
class _TickPainter extends CustomPainter {
  _TickPainter(this.colors, this.ticked);

  final RelicColors colors;
  final bool ticked;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final path = cutCorners(4).getOuterPath(Offset.zero & size);
    canvas
      ..drawPath(path, Paint()..color = ticked ? c.accent : c.panel)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = ticked ? c.accent : c.gold,
      );
    if (!ticked) return;
    canvas.drawPath(
      Path()
        ..moveTo(4.5, 9.2)
        ..lineTo(7.6, 12.2)
        ..lineTo(13.4, 5.8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2
        ..color = c.panel,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.ticked != ticked || old.colors != colors;
}
