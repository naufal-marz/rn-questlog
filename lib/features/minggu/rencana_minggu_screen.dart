import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_steps.dart';
import '../../core/widgets/write_box.dart';
import '../kategori/category_repository.dart';
import '../tugas/hari_ini_screen.dart';
import '../questline/questline_labels.dart';
import '../questline/questline_repository.dart';
import '../questline/questline_view.dart';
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

  /// Yang bisa disebar ke hari: tugas minggu itu, yang belum dijadwalkan, dan
  /// langkah berikutnya dari questline yang menjadi fokus.
  List<Task> _toSpread(List<Task> tasks) {
    final choices = [
      for (final task in focusChoices(tasks, _monday))
        if (!task.isDone) task,
    ];
    final known = {for (final task in choices) task.id};
    return [
      ...choices,
      for (final view in focusQuests(_quests, _monday))
        for (final task in view.current?.tasks ?? const <Task>[])
          if (!task.isDone &&
              task.plannedDate == null &&
              !known.contains(task.id))
            task,
    ];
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
            _fates.clear();
            go(2);
          },
        );
      case 2:
        final picked = _pickedIn(focusChoices(tasks, _monday));
        final quests = {for (final view in _quests) view.questline.id};
        _save(
          (r) => r.setWeekFocus(
            _monday,
            [...picked.where((id) => !quests.contains(id))],
            questlines: [...picked.where(quests.contains)],
          ),
          () {
            _picked = null;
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
    final quests = ref.watch(questlineViewsProvider);
    final step = tasks == null ? 1 : _stepFor(tasks);
    final now = _monday == mondayOf(today);
    final weekName = switch (_monday) {
      _ when now => l10n.thisWeek,
      _ when _monday == addDays(mondayOf(today), 7) => l10n.nextWeek,
      _ => l10n.tabWeek,
    };
    final (question, subtitle) = switch (step) {
      1 => (l10n.leftoverQuestion, l10n.leftoverSubtitle),
      2 => (
        l10n.weekFocusQuestion,
        quests == null || quests.isEmpty
            ? l10n.weekFocusSubtitle
            : l10n.weekFocusSubtitleQuest,
      ),
      _ => (
        l10n.spreadQuestion,
        wideLayout(context) ? l10n.spreadSubtitleWide : l10n.spreadSubtitle,
      ),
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
                quests: _quests,
                choices: focusChoices(tasks, _monday),
                pickedIn: _pickedIn,
                monday: _monday,
                today: today,
                onPicked: (picked) => setState(() => _picked = picked),
              ),
              _ => SliverToBoxAdapter(
                child: SpreadStep(
                  tasks: _toSpread(tasks),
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
    required this.quests,
    required this.choices,
    required this.pickedIn,
    required this.monday,
    required this.today,
    required this.onPicked,
  });

  final List<QuestlineView> quests;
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
    final count = l10n.focusPicked(picked.length, maxFocus);

    VoidCallback? toggle(String id) => picked.contains(id)
        ? () => onPicked([
            for (final other in picked)
              if (other != id) other,
          ])
        : picked.length < maxFocus
        ? () => onPicked([...picked, id])
        : null;

    final questPanel = RelicPanelSliver(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: RelicSectionTitle(l10n.tabQuestline, info: count),
            ),
          ),
          SliverList.builder(
            itemCount: quests.length,
            itemBuilder: (_, index) {
              final view = quests[index];
              final id = view.questline.id;
              return ChoiceCard(
                key: ValueKey(id),
                title: view.focusTitle,
                isDone: view.isFinished,
                info: [
                  view.focusCount(l10n),
                  if (view.questline.dueDate case final due?)
                    l10n.dueDay(relativeDay(due, today, l10n)),
                ].join(' · '),
                number: picked.indexOf(id) + 1,
                onTap: toggle(id),
              );
            },
          ),
        ],
      ),
    );
    final taskPanel = RelicPanelSliver(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
              child: RelicSectionTitle(
                l10n.tasksTitle,
                info: quests.isEmpty ? count : null,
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
              return ChoiceCard(
                key: ValueKey(task.id),
                title: task.title,
                isDone: task.isDone,
                info: _info(task, l10n, ref),
                number: picked.indexOf(task.id) + 1,
                onTap: toggle(task.id),
              );
            },
          ),
        ],
      ),
    );
    final newTask = SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 18),
        child: DashedButton(
          label: l10n.writeNewTask,
          onTap: () => showQuickAddSheet(context, week: monday),
        ),
      ),
    );

    if (quests.isNotEmpty && wideLayout(context)) {
      return SliverCrossAxisGroup(
        slivers: [
          SliverCrossAxisExpanded(
            flex: 1,
            sliver: SliverPadding(
              padding: const EdgeInsets.only(right: 13),
              sliver: SliverMainAxisGroup(slivers: [questPanel, newTask]),
            ),
          ),
          SliverCrossAxisExpanded(
            flex: 1,
            sliver: SliverPadding(
              padding: const EdgeInsets.only(left: 13),
              sliver: taskPanel,
            ),
          ),
        ],
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        if (quests.isNotEmpty) ...[
          questPanel,
          const SliverPadding(padding: EdgeInsets.only(top: 18)),
        ],
        taskPanel,
        newTask,
      ],
    );
  }
}
