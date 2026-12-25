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
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_steps.dart';
import '../../core/widgets/two_columns.dart';
import '../kategori/category_repository.dart';
import '../tugas/hari_ini_screen.dart';
import '../questline/questline_labels.dart';
import '../questline/questline_repository.dart';
import '../questline/questline_view.dart';
import '../tugas/task.dart';
import '../tugas/task_repository.dart';
import 'leftovers_step.dart';
import 'week_plan.dart';

/// Layar 10 Review Minggu untuk minggu [monday]. XP, Daily Quest, dan rekap
/// habit ditambahkan di tahap 9.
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

  DateTime get _next => addDays(widget.monday, 7);

  /// Semua yang direncanakan sampai akhir minggu ini dan belum selesai.
  List<Task> _pending(List<Task> tasks) => leftoversBefore(tasks, _next);

  void _close() => context.canPop() ? context.pop() : context.go('/weekly');

  void _back(List<Task> tasks) => switch (_step) {
    3 => setState(() => _step = _pending(tasks).isEmpty ? 1 : 2),
    2 => setState(() => _step = 1),
    _ => _close(),
  };

  Future<void> _forward(List<Task> tasks) async {
    if (_step == 1) {
      // Kalau semuanya beres, tidak ada yang perlu diputuskan.
      return setState(() => _step = _pending(tasks).isEmpty ? 3 : 2);
    }
    if (_step == 3) {
      context.pushReplacement('/rencana-minggu/${toIsoDate(_next)}');
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final left = {for (final task in _pending(tasks)) task.id};
      await applyFates(
        context,
        ref,
        toWeek: _next,
        fates: {
          for (final MapEntry(:key, :value) in _fates.entries)
            if (left.contains(key)) key: value,
        },
      );
      if (mounted) {
        setState(() {
          _fates.clear();
          _step = 3;
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final tasks = ref.watch(tasksProvider).value;
    final quests = ref.watch(questlineViewsProvider);
    final nextIsNow = _next == mondayOf(today);
    final range = weekRange(widget.monday, l10n.localeName);
    final anyDone =
        tasks != null && finishedIn(tasks, widget.monday).isNotEmpty;
    final (question, subtitle) = switch (_step) {
      1 => (
        anyDone ? l10n.reviewDoneQuestion : l10n.reviewWeek,
        anyDone
            ? l10n.reviewDoneSubtitle(range)
            : l10n.reviewNoneSubtitle(range),
      ),
      2 => (l10n.pendingQuestion, l10n.pendingSubtitle),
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
          label: _step < 3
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
                  onChanged: (task, fate) => setState(
                    () => fate == null
                        ? _fates.remove(task.id)
                        : _fates[task.id] = fate,
                  ),
                ),
                _ => _Closing(range: range),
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
    required this.quests,
    required this.focus,
    required this.finished,
  });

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
                    info: task.questlineName ?? category(task),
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
                    info: DateFormat.E(l10n.localeName)
                        .format(task.completedDay!),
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
              l10n.nothingDone,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.text, fontSize: 16),
            ),
          )
        else
          Center(
            child: _BigNumber(
              number: widget.finished.length,
              label: l10n.tasksDoneLabel,
            ),
          ),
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
  const _BigNumber({required this.number, required this.label});

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: ShapeDecoration(color: c.glow, shape: cutCorners(14)),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Container(
          constraints: const BoxConstraints(minWidth: 128, minHeight: 78),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: ShapeDecoration(
            color: c.panel,
            shape: cutCorners(12, color: c.gold, width: 1.6),
          ),
          child: MergeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$number',
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: c.accent,
                    fontSize: 30,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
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
  const _Line({required this.title, required this.isDone, required this.info});

  final String title;
  final bool isDone;
  final String info;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 36),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check : Icons.remove,
            size: 20,
            color: isDone ? c.accent : c.gold,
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
              style: TextStyle(color: c.textSecondary, fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// Langkah penutup. Rekap habit dan bonus XP menggantikannya di tahap 9.
class _Closing extends StatelessWidget {
  const _Closing({required this.range});

  final String range;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return RelicPanel(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: Column(
        children: [
          RelicMedallion(icon: Icons.check, size: 84, color: c.accent),
          const SizedBox(height: 14),
          Text(
            l10n.reviewFinished,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: titleFont,
              color: c.goldTitle,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(range, style: TextStyle(color: c.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}
