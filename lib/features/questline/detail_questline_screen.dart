import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_frame.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../../core/widgets/strike_text.dart';
import '../../core/widgets/write_box.dart';
import '../kategori/category_repository.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import 'questline.dart';
import 'questline_actions.dart';
import 'questline_labels.dart';
import 'questline_repository.dart';
import 'questline_view.dart';
import 'section_columns.dart';

/// Layar 13 (bertahap) dan 13-2 (daftar).
class DetailQuestlineScreen extends ConsumerStatefulWidget {
  const DetailQuestlineScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<DetailQuestlineScreen> createState() =>
      _DetailQuestlineScreenState();
}

class _DetailQuestlineScreenState extends ConsumerState<DetailQuestlineScreen> {
  /// Isi terakhir, tetap ditampilkan selama halamannya pergi setelah dihapus.
  QuestlineView? _last;
  var _closed = false;

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    context.canPop() ? context.pop() : context.go('/weekly');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(tasksProvider, (_, next) {
      if (next is AsyncData) ChangeTimer.stopAfterFrame();
    });
    final all = ref.watch(questlineViewsProvider);
    final found = all?.where((view) => view.questline.id == widget.id);
    // Yang baru dibuat bisa belum terbaca. Yang pernah tampil lalu hilang
    // berarti sudah dihapus.
    if (_last != null && found != null && found.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _close());
    }
    final view = _last = found?.firstOrNull ?? _last;

    final questline = view?.questline;
    return RelicPage(
      tab: 1,
      wide: WidePage(
        maxWidth: 1180,
        actions: [
          RelicRoundButton(
            icon: Icons.more_horiz,
            tooltip: l10n.questlineMenu,
            onPressed: view == null
                ? null
                : () => showQuestlineMenu(context, ref, view),
          ),
        ],
      ),
      title: questline == null ? '' : _short(questline.name),
      subtitle: questline == null
          ? null
          : questlineInfo(
              questline,
              categories: ref.watch(categoriesProvider).value ?? const [],
              l10n: l10n,
            ),
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: _close,
      ),
      trailing: RelicRoundButton(
        icon: Icons.more_horiz,
        tooltip: l10n.questlineMenu,
        onPressed: view == null
            ? null
            : () => showQuestlineMenu(context, ref, view),
      ),
      slivers: [if (view != null) SliverToBoxAdapter(child: _Content(view))],
    );
  }

  /// Judul header mengecil supaya muat, jadi yang terlalu panjang dipotong.
  /// Nama lengkapnya ada di panel pertama.
  static String _short(String name) => name.characters.length <= _titleLength
      ? name
      : '${name.characters.take(_titleLength - 1)}…';
}

const _titleLength = 24;

class _Content extends ConsumerWidget {
  const _Content(this.view);

  final QuestlineView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final questline = view.questline;
    final today = ref.watch(currentDayProvider);

    if (wideLayout(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_nextStep(l10n) case final frame?)
            Row(
              children: [
                Expanded(flex: 5, child: _ProgressPanel(view)),
                const SizedBox(width: 26),
                Expanded(flex: 6, child: frame),
              ],
            )
          else
            _ProgressPanel(view),
          const SizedBox(height: 18),
          SectionColumns(view, today: today),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProgressPanel(view),
        if (_nextStep(l10n) case final frame?) ...[
          const SizedBox(height: 18),
          frame,
        ],
        const SizedBox(height: 18),
        if (questline.isStaged)
          _Milestones(view, today: today)
        else
          for (final section in view.sections)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _GroupPanel(questline, section, today: today),
            ),
        if (questline.isStaged) const SizedBox(height: 14),
        WriteBox(
          label: questline.isStaged ? l10n.addMilestone : l10n.addGroup,
          onAdd: (name) =>
              changeQuestline(ref, (r) => r.addSection(questline.id, name)),
        ),
      ],
    );
  }

  Widget? _nextStep(AppLocalizations l10n) {
    if (view.isReadyToClose) return _ReadyToClose(view);
    if (view.questline.isDone || !view.questline.isStaged) return null;
    return view.current == null ? null : _NextStep(view);
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel(this.view);

  final QuestlineView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final questline = view.questline;
    final due = view.nearestDue;
    final note = switch (questline) {
      Questline(isDone: true) => l10n.questlineDoneInfo,
      Questline(isStaged: false) when due != null =>
        '${l10n.nearestDue} ${due.title}, '
            '${shortDate(due.dueDate!, l10n.localeName)}',
      Questline(:final goal?) => l10n.goalLine(goal),
      _ => null,
    };
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (questline.name.characters.length > _titleLength)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                questline.name,
                style: TextStyle(
                  color: c.text,
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: l10n.questTasksDone(view.done, view.total),
                    children: [
                      if (view.missed > 0)
                        TextSpan(
                          text: ', ${l10n.countMissed(view.missed)}',
                          style: TextStyle(color: c.missedText),
                        ),
                    ],
                  ),
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${view.percent}%',
                style: TextStyle(
                  fontFamily: titleFont,
                  color: c.accent,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          RelicProgressLine(value: view.progress),
          if (note != null)
            Text(
              note,
              style: TextStyle(color: c.textSecondary, fontSize: 13.5),
            ),
        ],
      ),
    );
  }
}

/// Panel menonjol "Langkah berikutnya" untuk questline bertahap.
class _NextStep extends ConsumerWidget {
  const _NextStep(this.view);

  final QuestlineView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final today = ref.watch(currentDayProvider);
    final monday = mondayOf(today);
    final section = view.current!;
    final task = view.next;

    if (task == null) {
      // Milestone ini belum punya tugas.
      final index = view.sections.indexOf(section);
      final name = section.section?.name ?? '';
      return RelicFrame(
        title: l10n.nextStepTitle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (index > 0)
                Text(
                  l10n.milestoneDone(view.sections[index - 1].section!.name),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(
                index > 0 ? l10n.fillNext(name) : l10n.fillFirst(name),
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 14.5),
              ),
              const SizedBox(height: 12),
              RelicButton(
                label: l10n.addTaskHere,
                onPressed: () => showQuickAddSheet(
                  context,
                  questlineId: view.questline.id,
                  sectionId: section.section?.id,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sendable = view.toSend(monday);
    final info = [
      ?section.section?.name,
      // Nama hari dan bulan tetap berhuruf besar.
      if (task.plannedDate case final day? when day != today)
        shortDate(day, l10n.localeName)
      else
        planLabel(task, today, l10n).toLowerCase(),
      if (task.subtasksTotal > 0)
        l10n.subtaskCount(task.subtasksDone, task.subtasksTotal).toLowerCase(),
    ].join(' · ');
    return RelicFrame(
      title: l10n.nextStepTitle,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 12, 2),
        child: Column(
          children: [
            Row(
              children: [
                RelicCheckbox(
                  value: task.isDone,
                  label: task.title,
                  large: true,
                  ring: task.ring(c),
                  onChanged: (done) => _setDone(ref, task, done: done),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: InkWell(
                    onTap: () => showTaskDetailSheet(context, task.id),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: c.text,
                                    fontSize: 16.5,
                                    height: 1.25,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  info,
                                  style: TextStyle(
                                    color: c.textSecondary,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, size: 22, color: c.gold),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (sendable.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 6, top: 4),
                child: RelicButton(
                  label: l10n.sendToWeek(sendable.length),
                  onPressed: () => _send(context, ref, sendable, monday),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _send(
    BuildContext context,
    WidgetRef ref,
    List<Task> tasks,
    DateTime monday,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final text = AppLocalizations.of(context).sentToWeek(tasks.length);
    ChangeTimer.start();
    final repository = await ref.read(taskRepositoryProvider.future);
    await repository.settle(monday, toWeek: [for (final t in tasks) t.id]);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

Future<void> _setDone(WidgetRef ref, Task task, {required bool done}) async {
  ChangeTimer.start();
  final repository = await ref.read(taskRepositoryProvider.future);
  await repository.setDone(task.id, done: done);
}

/// Semua tugas selesai: menanyakan apakah questline-nya sudah tuntas.
class _ReadyToClose extends ConsumerWidget {
  const _ReadyToClose(this.view);

  final QuestlineView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return RelicFrame(
      title: l10n.done,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              view.missed > 0
                  ? l10n.nothingWaitingTitle
                  : l10n.allTasksDoneTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.text,
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              l10n.allTasksDoneBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 14.5),
            ),
            const SizedBox(height: 12),
            RelicButton(
              label: l10n.markQuestlineDone,
              onPressed: () => changeQuestline(
                ref,
                (r) => r.setDone(view.questline.id, done: true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu tugas di dalam milestone atau kelompok.
class _TaskLine extends ConsumerWidget {
  const _TaskLine(
    this.task, {
    super.key,
    required this.info,
    required this.infoColor,
  });

  final Task task;
  final String info;
  final Color infoColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    return Row(
      children: [
        RelicCheckbox(
          value: task.isDone,
          missed: task.isMissed,
          label: task.title,
          dense: true,
          ring: task.ring(c),
          onChanged: (done) => _setDone(ref, task, done: done),
        ),
        Expanded(
          child: InkWell(
            onTap: () => showTaskDetailSheet(context, task.id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Row(
                children: [
                  Expanded(
                    child: StrikeText(
                      task.title,
                      struck: task.isDone,
                      struckColor: c.textSecondary,
                      maxLines: 3,
                      style: TextStyle(
                        color: task.isMissed ? c.textSecondary : c.text,
                        fontSize: 15.5,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 124),
                    child: Text(
                      task.isMissed
                          ? AppLocalizations.of(context).missed
                          : info,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: task.isMissed
                            ? c.missedText
                            : task.isDone
                            ? c.textSecondary
                            : infoColor,
                        fontSize: 13,
                        fontWeight: infoColor == c.textSecondary || task.isDone
                            ? FontWeight.w400
                            : FontWeight.w700,
                        decoration: task.isDone && info.isNotEmpty
                            ? TextDecoration.lineThrough
                            : null,
                      ),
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

/// Panel Milestone: yang sedang berjalan terbuka, yang lain terlipat.
class _Milestones extends StatefulWidget {
  const _Milestones(this.view, {required this.today});

  final QuestlineView view;
  final DateTime today;

  @override
  State<_Milestones> createState() => _MilestonesState();
}

class _MilestonesState extends State<_Milestones> {
  /// Yang dibuka atau ditutup sendiri oleh pengguna.
  final _open = <String?, bool>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final view = widget.view;
    final milestones = [...view.sections.where((s) => s.section != null)];
    final current = view.current;

    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 10, 4),
            child: RelicSectionTitle(
              l10n.milestone,
              info: l10n.sectionsFinished(
                milestones.where((s) => s.isFinished).length,
                milestones.length,
              ),
            ),
          ),
          for (final (i, section) in view.sections.indexed) ...[
            if (i > 0)
              Divider(height: 1, indent: 44, endIndent: 8, color: c.divider),
            _Milestone(
              key: ValueKey(section.section?.id),
              questline: view.questline,
              section: section,
              number: i + 1,
              today: widget.today,
              isCurrent: section == current && !view.questline.isDone,
              open: _open[section.section?.id] ?? section == current,
              onToggle: (open) =>
                  setState(() => _open[section.section?.id] = open),
            ),
          ],
        ],
      ),
    );
  }
}

class _Milestone extends ConsumerWidget {
  const _Milestone({
    super.key,
    required this.questline,
    required this.section,
    required this.number,
    required this.today,
    required this.isCurrent,
    required this.open,
    required this.onToggle,
  });

  final Questline questline;
  final SectionView section;
  final int number;
  final DateTime today;
  final bool isCurrent;
  final bool open;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final name = section.section?.name ?? l10n.withoutSection;
    final tasks = section.tasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                expanded: open,
                child: InkWell(
                  onTap: () => onToggle(!open),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 46),
                    child: Row(
                      children: [
                        if (section.section == null)
                          const RelicBadge.icon(Icons.more_horiz)
                        else if (section.isFinished)
                          const RelicBadge.icon(Icons.check, lit: true)
                        else
                          RelicBadge.number(number, lit: isCurrent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              color: c.text,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 124),
                          child: Text(
                            tasks.isEmpty
                                ? l10n.noTasksYet
                                : l10n.questTasks(section.done, tasks.length),
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        AnimatedRotation(
                          turns: open ? 0.25 : 0,
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : foldTime,
                          curve: Curves.easeInOut,
                          child: Icon(
                            Icons.chevron_right,
                            size: 20,
                            color: c.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (section.section != null)
              _MoreButton(
                label: l10n.sectionMenu(name),
                onPressed: () =>
                    showSectionMenu(context, ref, questline, section),
              ),
          ],
        ),
        Fold(
          visible: open,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 4),
            child: DecoratedBox(
              // Garis yang menyambung nomor milestone dengan tugasnya.
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: c.goldPale, width: 1.6)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final task in tasks)
                      _TaskLine(
                        key: ValueKey(task.id),
                        task,
                        info: task.isDone ? '' : planLabel(task, today, l10n),
                        infoColor: task.plannedDate == today
                            ? c.accent
                            : c.textSecondary,
                      ),
                    if (section.section case final target?)
                      _AddLine(
                        onTap: () => showQuickAddSheet(
                          context,
                          questlineId: questline.id,
                          sectionId: target.id,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    color: context.relic.text,
    constraints: const BoxConstraints(minWidth: 40, minHeight: 48),
    padding: EdgeInsets.zero,
    icon: const Icon(Icons.more_horiz, size: 20),
  );
}

class _AddLine extends StatelessWidget {
  const _AddLine({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              SizedBox(width: 40, child: Icon(Icons.add, color: c.accent)),
              Flexible(
                child: Text(
                  AppLocalizations.of(context).addTaskHere,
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
    );
  }
}

/// Satu kelompok di questline berbentuk daftar.
class _GroupPanel extends ConsumerWidget {
  const _GroupPanel(this.questline, this.section, {required this.today});

  final Questline questline;
  final SectionView section;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final group = section.section;
    final name = group?.name ?? l10n.withoutSection;

    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    name,
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: c.goldTitle,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 104),
                child: Text(
                  section.tasks.isEmpty
                      ? l10n.noTasksYet
                      : l10n.countOf(section.done, section.tasks.length),
                  textAlign: TextAlign.end,
                  style: TextStyle(color: c.textSecondary, fontSize: 13.5),
                ),
              ),
              if (group == null)
                const SizedBox(width: 12, height: 48)
              else ...[
                IconButton(
                  tooltip: '${l10n.addTaskHere}: $name',
                  color: c.accent,
                  icon: const Icon(Icons.add),
                  onPressed: () => showQuickAddSheet(
                    context,
                    questlineId: questline.id,
                    sectionId: group.id,
                  ),
                ),
                _MoreButton(
                  label: l10n.sectionMenu(name),
                  onPressed: () =>
                      showSectionMenu(context, ref, questline, section),
                ),
              ],
            ],
          ),
          for (final (i, task) in section.tasks.indexed) ...[
            if (i > 0)
              Divider(height: 1, indent: 44, endIndent: 10, color: c.divider),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _line(task, c, l10n),
            ),
          ],
        ],
      ),
    );
  }

  Widget _line(Task task, RelicColors c, AppLocalizations l10n) {
    final due = task.dueDate;
    return _TaskLine(
      key: ValueKey(task.id),
      task,
      info: due == null ? '' : shortDate(due, l10n.localeName),
      infoColor: due != null && due.isBefore(today) ? c.danger : c.accent,
    );
  }
}
