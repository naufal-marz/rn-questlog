import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_steps.dart';
import '../../core/widgets/write_box.dart';
import '../tugas/hari_ini_screen.dart';
import '../questline/questline_repository.dart';
import '../questline/questline_view.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_repository.dart';
import 'focus_step.dart';
import 'leftovers_step.dart';
import 'spread_step.dart';
import 'week_plan.dart';

/// Layar 09 Rencanakan Minggu untuk minggu [monday].
///
/// Setiap langkah tersimpan saat menekan tombol utamanya. Lewati dan Kembali
/// tidak menyimpan langkah yang sedang terbuka.
class RencanaMingguScreen extends ConsumerStatefulWidget {
  const RencanaMingguScreen({super.key, required this.monday});

  final DateTime monday;

  @override
  ConsumerState<RencanaMingguScreen> createState() =>
      _RencanaMingguScreenState();
}

class _RencanaMingguScreenState extends ConsumerState<RencanaMingguScreen> {
  /// Kosong sampai tugasnya termuat, karena langkah pertama bisa dilewati.
  int? _step;
  var _saving = false;

  final _fates = <String, Fate>{};

  /// Kosong berarti belum diubah, jadi mengikuti fokus yang tersimpan.
  List<String>? _picked;

  /// Centang tugas questline yang diubah di langkah kedua.
  final _ticks = <String, bool>{};

  /// Yang dibawa dari minggu lalu di langkah pertama.
  final _brought = <String>{};

  /// Hari baru untuk tugas yang dipindah di langkah ketiga.
  final _days = <String, DateTime?>{};

  DateTime get _monday => widget.monday;

  /// Sisa minggu lalu hanya dibereskan saat merencanakan minggu ini. Sisa
  /// minggu yang masih berjalan dibereskan lewat Review Minggu.
  List<Task> _leftovers(List<Task> tasks) =>
      _monday == mondayOf(ref.read(currentDayProvider))
      ? leftoversBefore(tasks, _monday)
      : const [];

  int _stepFor(List<Task> tasks) => _step ??= _leftovers(tasks).isEmpty ? 2 : 1;

  /// Questline yang bisa dipilih: yang sedang berjalan, dan fokus yang sudah
  /// ada.
  List<QuestlineView> get _quests => [
    for (final view
        in ref.read(questlineViewsProvider) ?? const <QuestlineView>[])
      if (!view.isFinished || view.questline.focusWeek == _monday) view,
  ];

  /// ID tugas dan questline yang terpilih, menurut urutan memilihnya.
  List<String> _pickedIn(List<Task> choices) {
    final quests = _quests;
    final known = {
      for (final view in quests) view.questline.id,
      for (final task in choices) task.id,
    };
    final picked =
        _picked ??
        [
          for (final view in focusQuests(quests, _monday)) view.questline.id,
          for (final task in choices)
            if (task.focusWeek == _monday) task.id,
        ];
    return [...picked.where(known.contains)];
  }

  void _close() => context.canPop() ? context.pop() : context.go('/weekly');

  void _back() {
    final tasks = ref.read(tasksProvider).value ?? const [];
    switch (_step) {
      case 3:
        setState(() => _step = 2);
      case 2 when _leftovers(tasks).isNotEmpty:
        setState(() => _step = 1);
      case _:
        _close();
    }
  }

  /// Menyimpan satu langkah, lalu melanjutkan dengan [then].
  Future<void> _save(
    Future<void> Function(TaskRepository repository) action,
    VoidCallback then,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    ChangeTimer.start();
    try {
      await action(await ref.read(taskRepositoryProvider.future));
      if (mounted) then();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _next(int step, List<Task> tasks) {
    void go(int next) => setState(() => _step = next);
    switch (step) {
      case 1:
        final left = {for (final task in _leftovers(tasks)) task.id};
        _save(
          (_) => applyFates(
            context,
            ref,
            toWeek: _monday,
            fates: {
              for (final MapEntry(:key, :value) in _fates.entries)
                if (left.contains(key)) key: value,
            },
          ),
          () {
            _brought.addAll([
              for (final MapEntry(:key, :value) in _fates.entries)
                if (value == Fate.bring) key,
            ]);
            _fates.clear();
            go(2);
          },
        );
      case 2:
        final picked = _pickedIn(focusChoices(tasks, _monday));
        final quests = {for (final view in _quests) view.questline.id};
        final (:take, :drop) = tickChanges(
          [
            for (final view in _quests)
              if (picked.contains(view.questline.id)) ...view.pickable,
          ],
          _ticks,
          _monday,
        );
        _save(
          (r) => r.setWeekFocus(
            _monday,
            [...picked.where((id) => !quests.contains(id))],
            questlines: [...picked.where(quests.contains)],
            take: take,
            drop: drop,
          ),
          () {
            _picked = null;
            _ticks.clear();
            go(3);
          },
        );
      case _:
        final open = {for (final task in tasks) task.id};
        _save(
          (r) => r.planDays(_monday, {
            for (final MapEntry(:key, :value) in _days.entries)
              if (open.contains(key)) key: value,
          }),
          _close,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final tasks = ref.watch(tasksProvider).value;
    ref.watch(questlineViewsProvider);
    final step = tasks == null ? 1 : _stepFor(tasks);
    final now = _monday == mondayOf(today);
    final weekName = switch (_monday) {
      _ when now => l10n.thisWeek,
      _ when _monday == addDays(mondayOf(today), 7) => l10n.nextWeek,
      _ => l10n.tabWeek,
    };
    final picked = tasks == null
        ? const <String>[]
        : _pickedIn(focusChoices(tasks, _monday));
    final (question, subtitle) = switch (step) {
      1 => (l10n.leftoverQuestion, l10n.leftoverSubtitle),
      2 => (l10n.weekFocusQuestion, l10n.pickUpTo(maxWeekFocus, picked.length)),
      _ => (
        l10n.spreadQuestion,
        wideLayout(context) ? l10n.spreadSubtitleWide : l10n.spreadSubtitle,
      ),
    };
    final ready = tasks != null && !_saving;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: RelicSteps(
        title: l10n.planWeek,
        step: step,
        question: question,
        subtitle: subtitle,
        onBack: _back,
        onSkip: _close,
        footer: RelicFooter(
          above: step == 2 && !wideLayout(context)
              ? DashedButton(
                  label: l10n.writeNewTask,
                  onTap: () => showQuickAddSheet(context, week: _monday),
                )
              : null,
          secondaryLabel: step == 1 ? null : l10n.back,
          onSecondary: _back,
          label: step == 3 ? l10n.savePlan : l10n.next,
          onPressed: ready ? () => _next(step, tasks) : null,
        ),
        slivers: [
          TasksLoading(
            builder: (_, tasks) => switch (step) {
              1 => SliverToBoxAdapter(
                child: LeftoversPanel(
                  tasks: _leftovers(tasks),
                  today: today,
                  bringLabel: weekName,
                  fates: _fates,
                  onChanged: (task, fate) => setState(
                    () => fate == null
                        ? _fates.remove(task.id)
                        : _fates[task.id] = fate,
                  ),
                ),
              ),
              2 => FocusStep(
                quests: _quests,
                tasks: tasks,
                picked: picked,
                ticks: _ticks,
                brought: _brought,
                monday: _monday,
                today: today,
                onToggle: (id) => setState(() {
                  _picked = picked.contains(id)
                      ? [
                          for (final other in picked)
                            if (other != id) other,
                        ]
                      : [...picked, id];
                  // Melepas questline membuang centang yang belum disimpan.
                  for (final view in _quests) {
                    if (view.questline.id == id && picked.contains(id)) {
                      for (final task in view.tasks) {
                        _ticks.remove(task.id);
                      }
                    }
                  }
                }),
                onTick: (task, ticked) =>
                    setState(() => _ticks[task.id] = ticked),
              ),
              _ => SliverToBoxAdapter(
                child: SpreadStep(
                  tasks: spreadTasks(tasks, _monday),
                  dayOf: (task) => _days.containsKey(task.id)
                      ? _days[task.id]
                      : task.plannedDate,
                  monday: _monday,
                  today: today,
                  title: weekName,
                  onPlace: (task, day) => setState(() => _days[task.id] = day),
                ),
              ),
            },
          ),
        ],
      ),
    );
  }
}
