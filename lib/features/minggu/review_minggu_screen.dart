import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_steps.dart';
import '../../core/widgets/two_columns.dart';
import '../../game/xp.dart';
import '../habit/habit_recap.dart';
import '../habit/habit_repository.dart';
import '../karakter/xp_repository.dart';
import '../kategori/category_repository.dart';
import '../tugas/task_labels.dart';
import '../tugas/hari_ini_screen.dart';
import '../questline/questline_labels.dart';
import '../questline/questline_repository.dart';
import '../questline/questline_view.dart';
import '../tugas/task.dart';
import '../tugas/task_repository.dart';
import 'leftovers_step.dart';
import 'review_repository.dart';
import 'week_plan.dart';

/// Layar 10 Review Minggu untuk minggu [monday]. Kalau minggunya sudah
/// direview, hanya ringkasannya yang tampil.
class ReviewMingguScreen extends ConsumerStatefulWidget {
  const ReviewMingguScreen({super.key, required this.monday});

  final DateTime monday;

  @override
  ConsumerState<ReviewMingguScreen> createState() => _ReviewMingguScreenState();
}

class _ReviewMingguScreenState extends ConsumerState<ReviewMingguScreen> {
  var _step = 1;
  var _saving = false;
  final _fates = <String, Fate>{};

  /// Yang sakelar Terlewatnya menyala.
  final _missed = <String>{};

  /// Sudah direview sebelum layarnya dibuka. Kosong sampai catatannya terbaca,
  /// lalu tidak berubah lagi, supaya review yang sedang berjalan tetap utuh.
  bool? _summary;

  DateTime get _next => addDays(widget.monday, 7);

  List<Task> _pending(List<Task> tasks) =>
      pendingInReview(tasks, widget.monday, ref.read(currentDayProvider));

  void _close() => context.canPop() ? context.pop() : context.go('/weekly');

  void _back(List<Task> tasks) => switch (_step) {
    3 => setState(() => _step = _pending(tasks).isEmpty ? 1 : 2),
    2 => setState(() => _step = 1),
    _ => _close(),
  };

  Future<void> _forward(List<Task> tasks) async {
    if (_summary ?? false) return _close();
    if (_step == 1 && _pending(tasks).isNotEmpty) {
      return setState(() => _step = 2);
    }
    if (_step == 3) {
      context.pushReplacement('/rencana-minggu/${toIsoDate(_next)}');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    try {
      // Kalau semuanya beres, tidak ada yang perlu diputuskan.
      if (_step == 2) {
        final left = {for (final task in _pending(tasks)) task.id};
        await applyFates(
          context,
          ref,
          toWeek: _next,
          fates: {
            for (final MapEntry(:key, :value) in _fates.entries)
              if (left.contains(key)) key: value,
          },
          missed: _missed.intersection(left),
        );
      }
      await _markReviewed();
      if (mounted) {
        setState(() {
          _fates.clear();
          _missed.clear();
          _step = 3;
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Hanya untuk minggu yang memang bisa direview sekarang, bukan minggu lain
  /// yang dibuka lewat alamatnya.
  Future<void> _markReviewed() async {
    final review = ref.read(reviewStateProvider);
    if (review.monday != widget.monday || review.opensOn != null) return;
    await (await ref.read(reviewRepositoryProvider.future))
        .finish(widget.monday);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final reviewed = ref.watch(reviewedAtProvider(widget.monday));
    if (!reviewed.isLoading) _summary ??= reviewed.value != null;
    final summary = _summary ?? false;
    // Selama masih minggunya, hasilnya belum final.
    final running = today.isBefore(_next);
    final tasks = _summary == null ? null : ref.watch(tasksProvider).value;
    final quests = ref.watch(questlineViewsProvider);
    final nextIsNow = _next == mondayOf(today);
    final range = weekRange(widget.monday, l10n.localeName);
    final anyDone =
        tasks != null && finishedIn(tasks, widget.monday).isNotEmpty;
    final habits = ref.watch(habitsProvider).value ?? const [];
    final recap = HabitRecap.hasAny(habits, widget.monday);
    final (question, subtitle) = switch (_step) {
      1 => (
        anyDone ? l10n.reviewDoneQuestion : l10n.reviewWeek,
        anyDone
            ? l10n.reviewDoneSubtitle(range)
            : l10n.reviewNoneSubtitle(range),
      ),
      2 => (l10n.pendingQuestion, l10n.pendingSubtitle),
      _ when recap => (l10n.habitRecapQuestion, l10n.habitRecapSubtitle(range)),
      _ => (l10n.closingQuestion, l10n.closingSubtitle),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back(tasks ?? const []);
      },
      child: RelicSteps(
        title: l10n.reviewWeek,
        step: _step,
        total: summary ? 1 : 3,
        skipLabel: summary ? l10n.close : null,
        question: question,
        subtitle: subtitle,
        onBack: () => _back(tasks ?? const []),
        onSkip: _close,
        footer: RelicFooter(
          secondaryLabel: switch (_step) {
            1 => null,
            2 => l10n.back,
            _ => l10n.done,
          },
          onSecondary: _step == 3 ? _close : () => _back(tasks ?? const []),
          label: summary
              ? l10n.done
              : _step < 3
              ? l10n.next
              : nextIsNow
              ? l10n.planThisWeek
              : l10n.planNextWeek,
          onPressed: tasks == null || _saving ? null : () => _forward(tasks),
        ),
        slivers: [
          TasksLoading(
            builder: (_, tasks) => SliverToBoxAdapter(
              child: switch (_step) {
                1 => _Finished(
                  monday: widget.monday,
                  running: running,
                  quests: focusQuests(quests, widget.monday),
                  focus: [
                    for (final task in tasks)
                      if (task.focusWeek == widget.monday) task,
                  ],
                  finished: finishedIn(tasks, widget.monday),
                ),
                2 => LeftoversPanel(
                  tasks: _pending(tasks),
                  today: today,
                  bringLabel: nextIsNow ? l10n.thisWeek : l10n.nextWeek,
                  fates: _fates,
                  missed: _missed,
                  onMissed: (task, missed) => setState(() {
                    if (!missed) {
                      _missed.remove(task.id);
                      return;
                    }
                    _missed.add(task.id);
                    if (_fates[task.id] != Fate.delete) _fates.remove(task.id);
                  }),
                  onChanged: (task, fate) => setState(
                    () => fate == null
                        ? _fates.remove(task.id)
                        : _fates[task.id] = fate,
                  ),
                ),
                _ => Column(
                  children: [
                    if (recap) ...[
                      HabitRecap(habits, monday: widget.monday),
                      const SizedBox(height: 22),
                    ],
                    _Closing(monday: widget.monday, range: range),
                  ],
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Langkah pertama: angka besar, fokus minggu itu, lalu tugas lain.
class _Finished extends ConsumerStatefulWidget {
  const _Finished({
    required this.monday,
    required this.running,
    required this.quests,
    required this.focus,
    required this.finished,
  });

  final DateTime monday;

  /// Minggunya belum selesai, jadi angkanya masih bisa bertambah.
  final bool running;
  final List<QuestlineView> quests;
  final List<Task> focus;
  final List<Task> finished;

  @override
  ConsumerState<_Finished> createState() => _FinishedState();
}

class _FinishedState extends ConsumerState<_Finished> {
  static const _short = 3;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final focusIds = {for (final task in widget.focus) task.id};
    final others = [
      for (final task in widget.finished)
        if (!focusIds.contains(task.id)) task,
    ];
    final hidden = others.length - _short;
    final week = weekXp(
      ref.watch(xpEventsProvider).value ?? const [],
      widget.monday,
    );

    String category(Task task) =>
        categories
            .where((category) => category.id == task.categoryId)
            .firstOrNull
            ?.label(l10n) ??
        '';

    final focus = widget.focus.isEmpty && widget.quests.isEmpty
        ? null
        : RelicPanel(
            child: Column(
              children: [
                const SizedBox(height: 4),
                RelicSectionTitle(
                  l10n.weekFocus,
                  info: l10n.focusDone(
                    widget.focus.where((task) => task.isDone).length +
                        widget.quests.where((view) => view.isFinished).length,
                    widget.focus.length + widget.quests.length,
                  ),
                ),
                const SizedBox(height: 4),
                for (final (i, view) in widget.quests.indexed) ...[
                  if (i > 0) Divider(height: 1, indent: 32, color: c.divider),
                  _Line(
                    title: view.focusTitle,
                    isDone: view.isFinished,
                    info: view.isFinished ? l10n.done : view.focusCount(l10n),
                  ),
                ],
                for (final (i, task) in widget.focus.indexed) ...[
                  if (i + widget.quests.length > 0)
                    Divider(height: 1, indent: 32, color: c.divider),
                  _Line(
                    title: task.title,
                    isDone: task.isDone,
                    isMissed: task.isMissed,
                    info: task.isMissed
                        ? l10n.missed
                        : task.questlineName ?? category(task),
                  ),
                ],
              ],
            ),
          );
    final rest = others.isEmpty
        ? null
        : RelicPanel(
            child: Column(
              children: [
                const SizedBox(height: 4),
                RelicSectionTitle(
                  l10n.otherTasksTitle,
                  info: '${others.length}',
                ),
                const SizedBox(height: 4),
                for (final (i, task)
                    in (_all ? others : others.take(_short)).indexed) ...[
                  if (i > 0) Divider(height: 1, indent: 32, color: c.divider),
                  _Line(
                    title: task.title,
                    isDone: task.isDone,
                    info: [
                      DateFormat.E(l10n.localeName).format(task.completedDay!),
                      if (task.earnedXp != 0) ?task.xpLabel(l10n),
                    ].join(' · '),
                  ),
                ],
                if (hidden > 0 && !_all) ...[
                  Divider(height: 1, color: c.divider),
                  TextButton(
                    onPressed: () => setState(() => _all = true),
                    child: Text(
                      l10n.seeMore(hidden),
                      style: TextStyle(
                        color: c.accent,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.finished.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Text(
              widget.running ? l10n.nothingDone : l10n.nothingDoneThen,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.text, fontSize: 16),
            ),
          )
        else
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    for (final (number, label, color) in [
                      (widget.finished.length, l10n.tasksDoneLabel, c.accent),
                      (week.xp, l10n.xpEarnedLabel, c.goldTitle),
                      (week.quests, l10n.dailyQuest, c.goldTitle),
                    ])
                      Expanded(
                        child: _BigNumber(
                          number: number,
                          label: label,
                          color: color,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        if (widget.running) ...[
          const SizedBox(height: 10),
          Text(
            l10n.reviewStillCounting,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 13.5),
          ),
        ],
        const SizedBox(height: 20),
        if (focus != null && rest != null)
          TwoColumns(left: focus, right: rest)
        else
          ?focus ?? rest,
      ],
    );
  }
}

class _BigNumber extends StatelessWidget {
  const _BigNumber({
    required this.number,
    required this.label,
    required this.color,
  });

  final int number;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: ShapeDecoration(color: c.glow, shape: cutCorners(14)),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Container(
          constraints: const BoxConstraints(minHeight: 78),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: ShapeDecoration(
            color: c.panel,
            shape: cutCorners(12, color: c.gold, width: 1.6),
          ),
          child: MergeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: color,
                      fontSize: 30,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu tugas dengan centang tipis. Yang belum selesai bergaris putus samar.
class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    required this.isDone,
    required this.info,
    this.isMissed = false,
  });

  final String title;
  final bool isDone;
  final bool isMissed;
  final String info;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 36),
      child: Row(
        children: [
          Icon(
            isMissed
                ? Icons.remove_circle_outline
                : isDone
                ? Icons.check
                : Icons.remove,
            size: 20,
            color: isMissed
                ? c.missedMark
                : isDone
                ? c.accent
                : c.gold,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isDone ? c.text : c.textSecondary,
                fontSize: 15.5,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 124),
            child: Text(
              info,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: isMissed ? c.missedText : c.textSecondary,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Penutup, dengan bonus XP-nya.
class _Closing extends ConsumerWidget {
  const _Closing({required this.monday, required this.range});

  final DateTime monday;
  final String range;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    // Minggu yang tidak bisa direview, misalnya dibuka lewat alamatnya, tidak
    // mendapat bonus.
    final rewarded = ref.watch(reviewedAtProvider(monday)).value != null;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: c.glow, shape: cutCorners(17)),
          child: Padding(
            padding: const EdgeInsets.all(3.5),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: c.panel,
                shape: cutCorners(15, color: c.gold, width: 1.8),
              ),
              child: Container(
                margin: const EdgeInsets.all(5),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: ShapeDecoration(
                  shape: cutCorners(12, color: c.goldPale),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomPaint(
                      painter: _CheckPainter(c),
                      child: SizedBox.square(
                        dimension: 58,
                        child: Icon(Icons.check, size: 32, color: c.onButton),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.reviewFinished,
                            style: TextStyle(
                              color: c.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (rewarded)
                            Text(
                              l10n.xpReward(weeklyReviewXp),
                              style: TextStyle(
                                fontFamily: titleFont,
                                color: c.goldTitle,
                                fontSize: 25,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          else
                            Text(
                              range,
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 14,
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
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final box = octagon(size.center(Offset.zero), size.width / 2);
    canvas
      ..drawPath(box, Paint()..color = colors.button)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = colors.gold,
      );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.colors != colors;
}
