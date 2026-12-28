import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_date_picker.dart';
import '../../core/widgets/inline_text_field.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_calendar.dart';
import '../../core/widgets/relic_confirm.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_steps.dart';
import '../../core/widgets/relic_text_box.dart';
import '../../core/widgets/relic_tip.dart';
import '../../core/widgets/two_columns.dart';
import '../../core/widgets/write_box.dart';
import '../kategori/category_repository.dart';
import '../tugas/task.dart';
import '../tugas/task_labels.dart';
import 'questline.dart';
import 'questline_icons.dart';
import 'questline_repository.dart';
import 'shape_card.dart';

/// Layar 12 Buat Questline: tujuan, tenggat, bagian besar, lalu tugas kecil.
/// Baru disimpan di langkah terakhir.
class BuatQuestlineScreen extends ConsumerStatefulWidget {
  const BuatQuestlineScreen({super.key});

  @override
  ConsumerState<BuatQuestlineScreen> createState() =>
      _BuatQuestlineScreenState();
}

class _BuatQuestlineScreenState extends ConsumerState<BuatQuestlineScreen> {
  static const _minMilestones = 2;
  static const _maxMilestones = 5;

  final _draft = QuestlineDraft();
  final _name = TextEditingController();
  final _goal = TextEditingController();

  /// Tulisan yang belum ditambahkan. Menekan Lanjut ikut menambahkannya.
  final _newSection = TextEditingController();
  final _newTask = TextEditingController();

  var _step = 1;
  var _wantsDate = false;

  /// Milestone atau kelompok yang tugasnya sedang diisi.
  var _open = 0;
  var _saving = false;

  bool get _staged => _draft.shape == QuestShape.staged;

  @override
  void dispose() {
    _name.dispose();
    _goal.dispose();
    _newSection.dispose();
    _newTask.dispose();
    super.dispose();
  }

  bool get _ready {
    if (_saving) return false;
    final sections =
        _draft.sections.length + (_newSection.text.trim().isEmpty ? 0 : 1);
    return switch (_step) {
      1 => _name.text.trim().isNotEmpty,
      2 => !_wantsDate || _draft.dueDate != null,
      3 =>
        _staged
            ? sections >= _minMilestones && sections <= _maxMilestones
            : sections >= 1,
      _ => true,
    };
  }

  /// Menyelesaikan ketikan yang masih terbuka.
  Future<void> _finishTyping() async {
    final section = _newSection.text.trim();
    final task = _newTask.text.trim();
    if (section.isNotEmpty) _draft.sections.add(DraftSection(section));
    if (task.isNotEmpty) _draft.sections[_open].tasks.add(DraftTask(task));
    _newSection.clear();
    _newTask.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    // Isian lain menyimpan tulisannya saat kehilangan fokus.
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> _next() async {
    if (!_ready) return;
    await _finishTyping();
    if (!mounted) return;
    if (_step < 4) {
      return setState(() {
        _step++;
        _open = 0;
      });
    }
    setState(() => _saving = true);
    ChangeTimer.start();
    try {
      _draft
        ..name = _name.text
        ..goal = _goal.text;
      final repository = await ref.read(questlineRepositoryProvider.future);
      final id = await repository.create(_draft);
      if (mounted) context.pushReplacement('/questline/$id');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _back() async {
    if (_step == 1) return _cancel();
    await _finishTyping();
    if (mounted) setState(() => _step--);
  }

  /// [home] dari logo di komputer: sesudahnya ke Hari Ini.
  Future<void> _cancel({bool home = false}) async {
    final l10n = AppLocalizations.of(context);
    _draft
      ..name = _name.text
      ..goal = _goal.text;
    if (!_draft.isEmpty) {
      final yes = await showRelicConfirm(
        context,
        title: l10n.discardTitle,
        question: l10n.discardBody,
        cancelLabel: l10n.keepEditing,
        confirmLabel: l10n.discard,
      );
      if (!yes || !mounted) return;
    }
    if (home) return context.go('/hari-ini');
    context.canPop() ? context.pop() : context.go('/weekly');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (question, subtitle) = switch (_step) {
      1 => (l10n.goalQuestion, l10n.goalSubtitle),
      2 => (l10n.dueQuestion, l10n.dueSubtitle),
      3 when _staged => (l10n.milestoneQuestion, l10n.milestoneSubtitle),
      3 => (l10n.groupQuestion, l10n.groupSubtitle),
      _ when _staged => (l10n.firstTasksQuestion, l10n.firstTasksSubtitle),
      _ => (l10n.groupTasksQuestion, l10n.groupTasksSubtitle),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: RelicSteps(
        title: l10n.newQuestline,
        step: _step,
        total: 4,
        question: question,
        subtitle: subtitle,
        onBack: _back,
        onSkip: _cancel,
        skipLabel: l10n.cancel,
        onHome: () => _cancel(home: true),
        footer: ListenableBuilder(
          listenable: Listenable.merge([_name, _newSection]),
          builder: (_, _) => RelicFooter(
            secondaryLabel: _step == 1 ? null : l10n.back,
            onSecondary: _back,
            label: _step == 4 ? l10n.createQuestline : l10n.next,
            onPressed: _ready ? _next : null,
          ),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: switch (_step) {
                1 => _goalStep(l10n),
                2 => _dueStep(l10n),
                3 => _sectionStep(l10n),
                _ => _taskStep(l10n),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalStep(AppLocalizations l10n) {
    final c = context.relic;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            QuestIconField(
              value: _draft.icon,
              onChanged: (icon) => setState(() => _draft.icon = icon),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RelicTextBox(
                controller: _name,
                label: l10n.questlineName,
                hint: l10n.questlineNameHint,
                textInputAction: TextInputAction.next,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        RelicTextBox(
          controller: _goal,
          label: l10n.goalLabel,
          hint: l10n.goalHint,
        ),
        const SizedBox(height: 12),
        if (categories.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Text(
              l10n.fieldCategory,
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
          ),
          Wrap(
            spacing: 7,
            children: [
              for (final category in categories)
                RelicChip(
                  label: category.label(l10n),
                  selected: _draft.categoryId == category.id,
                  onTap: () => setState(
                    () => _draft.categoryId = _draft.categoryId == category.id
                        ? null
                        : category.id,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RelicSectionTitle(l10n.shapeTitle, info: l10n.pickOne),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final shape in QuestShape.values) ...[
                if (shape != QuestShape.values.first) const SizedBox(width: 12),
                Expanded(
                  child: ShapeCard(
                    shape,
                    selected: _draft.shape == shape,
                    onTap: () => setState(() => _draft.shape = shape),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        RelicTip(l10n.goalExample),
      ],
    );
    return TwoColumns(left: _framed(left), right: _framed(right), gap: 10);
  }

  /// Di tampilan komputer, setiap kolom punya panelnya sendiri.
  Widget _framed(Widget child) => wideLayout(context)
      ? RelicPanel(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: child,
        )
      : child;

  Widget _dueStep(AppLocalizations l10n) {
    final c = context.relic;
    final today = ref.watch(currentDayProvider);
    final due = _draft.dueDate;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 7,
          children: [
            RelicChip(
              label: l10n.noDueDate,
              selected: !_wantsDate,
              onTap: () => setState(() {
                _wantsDate = false;
                _draft.dueDate = null;
              }),
            ),
            RelicChip(
              label: l10n.pickDate,
              selected: _wantsDate,
              onTap: () => setState(() => _wantsDate = true),
            ),
          ],
        ),
        if (_wantsDate) ...[
          const SizedBox(height: 14),
          RelicCalendar(
            selected: due,
            first: today,
            onPicked: (day) => setState(() => _draft.dueDate = day),
          ),
          if (due != null) ...[
            const SizedBox(height: 18),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: c.glow,
                shape: cutCorners(11, color: c.accentSoft, width: 1.1),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
                child: Row(
                  children: [
                    const RelicBadge.icon(Icons.calendar_today_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat.yMMMMEEEEd(l10n.localeName).format(due),
                            style: TextStyle(
                              color: c.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _timeLeft(l10n, today, due),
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
          ],
        ],
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: RelicPage.maxWidth),
        child: content,
      ),
    );
  }

  static String _timeLeft(AppLocalizations l10n, DateTime today, DateTime due) {
    final days = DateTime.utc(
      due.year,
      due.month,
      due.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    if (days == 0) return l10n.dayToday;
    return days < 14 ? l10n.daysLeft(days) : l10n.weeksLeft(days ~/ 7);
  }

  Widget _sectionStep(AppLocalizations l10n) {
    final c = context.relic;
    final sections = _draft.sections;
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: RelicSectionTitle(
            _staged ? l10n.milestone : l10n.group,
            info: _staged
                ? l10n.countOf(sections.length, _maxMilestones)
                : l10n.groupCount(sections.length),
          ),
        ),
        const SizedBox(height: 8),
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          buildDefaultDragHandles: false,
          itemCount: sections.length,
          onReorderItem: (from, to) =>
              setState(() => sections.insert(to, sections.removeAt(from))),
          proxyDecorator: (child, _, _) =>
              Material(type: MaterialType.transparency, child: child),
          itemBuilder: (_, index) {
            final section = sections[index];
            return Padding(
              key: ObjectKey(section),
              padding: const EdgeInsets.only(bottom: 8),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.panel,
                  shape: cutCorners(10, color: c.goldPale, width: 1.3),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 10),
                    if (_staged)
                      RelicBadge.number(index + 1, lit: true)
                    else
                      const RelicBadge.icon(Icons.folder_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InlineTextField(
                        value: section.name,
                        label: _staged ? l10n.milestone : l10n.group,
                        onChanged: (name) =>
                            setState(() => section.name = name),
                        style: TextStyle(
                          color: c.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.removeItem(section.name),
                      color: c.textSecondary,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => setState(() => sections.remove(section)),
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: Tooltip(
                        message: l10n.moveItem(section.name),
                        triggerMode: TooltipTriggerMode.manual,
                        child: SizedBox(
                          width: 44,
                          height: 48,
                          child: Icon(Icons.drag_handle, color: c.gold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (!_staged || sections.length < _maxMilestones)
          WriteBox(
            controller: _newSection,
            label: switch ((_staged, sections.isEmpty)) {
              (true, true) => l10n.firstMilestoneHere,
              (true, false) => l10n.addMilestoneHere,
              (false, true) => l10n.firstGroupHere,
              (false, false) => l10n.addGroupHere,
            },
            onAdd: (name) => setState(() => sections.add(DraftSection(name))),
          ),
      ],
    );
    return TwoColumns(
      left: _framed(list),
      right: _staged
          ? RelicTip(l10n.milestoneTip, title: l10n.milestoneTipTitle)
          : RelicTip(l10n.groupTip, title: l10n.groupTipTitle),
      gap: 22,
    );
  }

  Future<void> _openSection(int index) async {
    await _finishTyping();
    if (mounted) setState(() => _open = index);
  }

  /// Nama bagian tetap di tempatnya, dan yang sedang diisi disorot. Di HP
  /// tugasnya ada di bawah namanya, di komputer di kolom sebelah kiri.
  Widget _taskStep(AppLocalizations l10n) {
    final sections = _draft.sections;
    final wide = wideLayout(context);
    final section = sections[_open];
    final tasks = _DraftTasks(
      section: section,
      staged: _staged,
      controller: _newTask,
      onChanged: () => setState(() {}),
    );
    final list = RelicPanel(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: RelicSectionTitle(
              _staged ? l10n.milestone : l10n.group,
              info: _staged
                  ? l10n.countOf(sections.length, _maxMilestones)
                  : l10n.groupCount(sections.length),
            ),
          ),
          const SizedBox(height: 6),
          for (final (i, other) in sections.indexed) ...[
            _SectionPick(
              key: ObjectKey(other),
              other,
              number: _staged ? i + 1 : null,
              open: i == _open,
              onTap: i == _open ? null : () => _openSection(i),
            ),
            if (!wide && i == _open)
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: context.relic.accentSoft,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 0, 8),
                    child: tasks,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
    if (!wide) return list;
    return TwoColumns(
      left: RelicPanel(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RelicSectionTitle(
              _staged ? '${_open + 1}. ${section.name}' : section.name,
              info: l10n.countTasks(section.tasks.length),
            ),
            const SizedBox(height: 6),
            tasks,
          ],
        ),
      ),
      right: list,
      gap: 22,
    );
  }
}

/// Tugas bagian yang sedang diisi, dan isian untuk tugas berikutnya.
class _DraftTasks extends StatelessWidget {
  const _DraftTasks({
    required this.section,
    required this.staged,
    required this.controller,
    required this.onChanged,
  });

  final DraftSection section;
  final bool staged;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, task) in section.tasks.indexed) ...[
          if (i > 0) Divider(height: 1, color: c.divider),
          _DraftTaskRow(
            key: ObjectKey(task),
            task,
            staged: staged,
            onChanged: onChanged,
            onRemove: () {
              section.tasks.remove(task);
              onChanged();
            },
          ),
        ],
        const SizedBox(height: 8),
        WriteBox(
          key: ObjectKey(section),
          controller: controller,
          label: section.tasks.isEmpty ? l10n.addTaskHere : l10n.addNextTask,
          onAdd: (title) {
            section.tasks.add(DraftTask(title));
            onChanged();
          },
        ),
      ],
    );
  }
}

/// Satu baris nama milestone atau kelompok di langkah terakhir.
class _SectionPick extends StatelessWidget {
  const _SectionPick(
    this.section, {
    super.key,
    required this.number,
    required this.open,
    required this.onTap,
  });

  final DraftSection section;

  /// Kosong untuk kelompok.
  final int? number;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final count = section.tasks.length;
    final info = open
        ? l10n.fillingNow
        : count == 0
        ? l10n.notFilled
        : l10n.countTasks(count);
    return Semantics(
      button: true,
      selected: open,
      child: Material(
        color: open ? c.glow : c.glow.withValues(alpha: 0),
        shape: cutCorners(10, color: open ? c.accent : null, width: 1.6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  if (number case final number?)
                    RelicBadge.number(number, lit: open)
                  else
                    RelicBadge.icon(Icons.folder_outlined, lit: open),
                  const SizedBox(width: 10),
                  Expanded(
                    // Huruf besar: keterangannya turun ke bawah namanya.
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          section.name,
                          style: TextStyle(
                            color: open ? c.accent : c.text,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          info,
                          style: TextStyle(
                            color: open ? c.accent : c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!open)
                    Icon(
                      wide ? Icons.chevron_right : Icons.keyboard_arrow_down,
                      size: 20,
                      color: c.gold,
                    )
                  else if (!wide)
                    Icon(Icons.keyboard_arrow_up, size: 20, color: c.accent)
                  else
                    const SizedBox(width: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu tugas kecil: yang bertahap diberi kesulitan, yang daftar tenggat.
class _DraftTaskRow extends StatelessWidget {
  const _DraftTaskRow(
    this.task, {
    super.key,
    required this.staged,
    required this.onChanged,
    required this.onRemove,
  });

  final DraftTask task;
  final bool staged;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (staged) {
      final choice = await showRelicOptions<Difficulty>(
        context,
        title: l10n.fieldDifficulty,
        options: [
          for (final difficulty in Difficulty.values)
            (difficulty, difficulty.label(l10n)),
        ],
        selected: task.difficulty,
      );
      if (choice == null) return;
      task.difficulty = choice.value;
    } else {
      final choice = await showRelicDatePicker(
        context,
        title: l10n.pickDueTitle,
        initial: task.dueDate,
        noneLabel: l10n.noDueDate,
        subject: task.title,
      );
      if (choice == null) return;
      task.dueDate = choice.value;
    }
    if (context.mounted) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Row(
      children: [
        Expanded(
          child: InlineTextField(
            value: task.title,
            label: l10n.taskTitleLabel,
            onChanged: (title) => task.title = title,
            style: TextStyle(
              color: c.text,
              fontSize: 15.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        RelicChip(
          label: staged
              ? task.difficulty.label(l10n)
              : switch (task.dueDate) {
                  final day? => shortDate(day, l10n.localeName),
                  null => l10n.fieldDueDate,
                },
          selected: false,
          onTap: () => _pick(context),
        ),
        IconButton(
          tooltip: l10n.removeItem(task.title),
          color: c.textSecondary,
          icon: const Icon(Icons.close, size: 20),
          onPressed: onRemove,
        ),
      ],
    );
  }
}
