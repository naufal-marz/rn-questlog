import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/dashed_box.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_steps.dart';
import '../kategori/category_repository.dart';
import '../tugas/hari_ini_screen.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_choice_card.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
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

  List<String> _pickedIn(List<Task> choices) => [
    for (final id
        in _picked ??
            [
              for (final task in choices)
                if (task.focusWeek == _monday) task.id,
            ])
      if (choices.any((task) => task.id == id)) id,
  ];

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
            _fates.clear();
            go(2);
          },
        );
      case 2:
        final picked = _pickedIn(focusChoices(tasks, _monday));
        _save((r) => r.setWeekFocus(_monday, picked), () {
          _picked = null;
          go(3);
        });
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
    final step = tasks == null ? 1 : _stepFor(tasks);
    final now = _monday == mondayOf(today);
    final weekName = switch (_monday) {
      _ when now => l10n.thisWeek,
      _ when _monday == addDays(mondayOf(today), 7) => l10n.nextWeek,
      _ => l10n.tabWeek,
    };
    final (question, subtitle) = switch (step) {
      1 => (l10n.leftoverQuestion, l10n.leftoverSubtitle),
      2 => (l10n.weekFocusQuestion, l10n.weekFocusSubtitle),
      _ => (l10n.spreadQuestion, l10n.spreadSubtitle),
    };
    final ready =
        tasks != null &&
        !_saving &&
        (step != 2 || _pickedIn(focusChoices(tasks, _monday)).isNotEmpty);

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
              2 => _FocusStep(
                choices: focusChoices(tasks, _monday),
                pickedIn: _pickedIn,
                monday: _monday,
                today: today,
                onPicked: (picked) => setState(() => _picked = picked),
              ),
              _ => SliverToBoxAdapter(
                child: SpreadStep(
                  tasks: [
                    for (final task in focusChoices(tasks, _monday))
                      if (!task.isDone) task,
                  ],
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

/// Langkah kedua: kartu tugas bernomor, dan "Tulis tugas baru".
class _FocusStep extends ConsumerWidget {
  const _FocusStep({
    required this.choices,
    required this.pickedIn,
    required this.monday,
    required this.today,
    required this.onPicked,
  });

  final List<Task> choices;
  final List<String> Function(List<Task> choices) pickedIn;
  final DateTime monday;
  final DateTime today;
  final ValueChanged<List<String>> onPicked;

  String _info(Task task, AppLocalizations l10n, WidgetRef ref) {
    final category = (ref.watch(categoriesProvider).value ?? const [])
        .where((category) => category.id == task.categoryId)
        .firstOrNull;
    return [
      ?category?.label(l10n),
      if (task.isDone) l10n.done.toLowerCase(),
      if (task.dueDate case final due? when !task.isDone)
        l10n.dueDay(relativeDay(due, today, l10n)),
      if (!task.isDone)
        switch (task.plannedDate) {
          final day? => shortDate(day, l10n.localeName),
          null when task.plannedWeek != monday => l10n.unscheduledInline,
          null => l10n.noDay.toLowerCase(),
        },
    ].join(' · ').capitalized;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final picked = pickedIn(choices);

    return SliverMainAxisGroup(
      slivers: [
        RelicPanelSliver(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
                  child: RelicSectionTitle(
                    l10n.tasksTitle,
                    info: l10n.focusPicked(picked.length, maxFocus),
                  ),
                ),
              ),
              if (choices.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    child: Text(
                      l10n.noTasksToPick,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 15),
                    ),
                  ),
                ),
              SliverList.builder(
                itemCount: choices.length,
                itemBuilder: (_, index) {
                  final task = choices[index];
                  final number = picked.indexOf(task.id) + 1;
                  return TaskChoiceCard(
                    key: ValueKey(task.id),
                    task: task,
                    info: _info(task, l10n, ref),
                    number: number,
                    onTap: number > 0 || picked.length < maxFocus
                        ? () => onPicked(
                            number > 0
                                ? [
                                    for (final id in picked)
                                      if (id != task.id) id,
                                  ]
                                : [...picked, task.id],
                          )
                        : null,
                  );
                },
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Semantics(
              button: true,
              child: DashedBox(
                color: c.gold,
                fill: c.panel,
                onTap: () => showQuickAddSheet(context, week: monday),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 20, color: c.accent),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.writeNewTask,
                          style: TextStyle(
                            color: c.accent,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
