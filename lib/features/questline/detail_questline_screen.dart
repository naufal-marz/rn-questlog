import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/navigation/page_transitions.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/focus_box.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/strike_text.dart';
import '../kategori/category_repository.dart';
import '../tugas/quick_add_sheet.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';
import 'questline.dart';
import 'quest_journey.dart';
import 'quest_star.dart';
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

  /// Alamat yang tidak ada: ditunggu sebentar, lalu ditutup.
  Timer? _unknown;

  @override
  void dispose() {
    _unknown?.cancel();
    super.dispose();
  }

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
    if (view == null && found != null) {
      _unknown ??= Timer(unknownPageWait, _close);
    } else {
      _unknown?.cancel();
      _unknown = null;
    }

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
    final c = context.relic;
    final questline = view.questline;
    final today = ref.watch(currentDayProvider);
    final wide = wideLayout(context);
    final counts = [
      if (!questline.isStaged) ...[
        _Count(Icons.check_circle, c.accent, l10n.countDone(view.done), c.text),
        _Count(
          Icons.radio_button_unchecked,
          c.gold,
          l10n.countNotDone(view.total - view.done - view.missed),
          c.text,
        ),
      ],
      if (view.missed > 0)
        _Count(
          Icons.remove_circle_outline,
          c.missedText,
          l10n.countMissed(view.missed),
          c.missedText,
        ),
    ];
    final countRow = Wrap(spacing: 18, runSpacing: 4, children: counts);
    final top = <Widget>[
      // Judul di header dipotong, jadi nama lengkapnya ditulis di sini.
      if (questline.name.characters.length > _titleLength)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
          child: Text(
            questline.name,
            style: TextStyle(
              color: c.text,
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      QuestJourney(
        // Kuncinya menjaga animasi saat isi di atasnya berubah.
        key: const ValueKey('journey'),
        view,
        wide: wide,
        counts: wide && counts.isNotEmpty ? countRow : null,
      ),
      if (!wide && counts.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 0),
          child: countRow,
        ),
      if (questline.isDone)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            l10n.questlineDoneInfo,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 13.5),
          ),
        ),
      if (_panel() case final panel?) ...[const SizedBox(height: 14), panel],
      const SizedBox(height: 16),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...top,
        if (wide)
          SectionColumns(view, today: today)
        else ...[
          if (questline.isStaged)
            _Milestones(view, today: today)
          else
            for (final section in view.sections)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _GroupPanel(questline, section, today: today),
              ),
        ],
      ],
    );
  }

  /// Bertahap menampilkan langkah berikutnya, daftar menampilkan tenggat
  /// terdekat. Keduanya tidak pernah bersamaan.
  Widget? _panel() {
    if (view.isReadyToClose) return _ReadyToClose(view);
    if (view.questline.isDone) return null;
    if (!view.questline.isStaged) {
      return view.nearestDue == null ? null : _DueSoon(view);
    }
    return view.current == null ? null : _NextStep(view);
  }
}

/// Satu hitungan di bawah garis, misalnya "4 selesai".
class _Count extends StatelessWidget {
  const _Count(this.icon, this.iconColor, this.label, this.color);

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      // Di komputer sedikit lebih besar, seperti mockup.
      Icon(icon, size: wideLayout(context) ? 24 : 20, color: iconColor),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: wideLayout(context) ? 17 : 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

/// Isi panel Langkah berikutnya dan Tenggat terdekat: satu kotak di HP,
/// satu baris selebar halaman di komputer.
class _Step extends StatelessWidget {
  const _Step({
    required this.label,
    required this.leading,
    required this.title,
    required this.info,
    required this.onTap,
    this.infoColor,
    this.action,
  });

  final String label;
  final Widget leading;
  final String title;
  final String info;
  final Color? infoColor;
  final VoidCallback onTap;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final wide = wideLayout(context);
    final titleText = Text(
      title,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: c.text,
        fontSize: 16.5,
        height: 1.25,
        fontWeight: FontWeight.w700,
      ),
    );
    final infoText = Text(
      info,
      style: TextStyle(color: infoColor ?? c.accent, fontSize: 13.5),
    );
    final chevron = Icon(Icons.chevron_right, size: 22, color: c.gold);

    if (wide) {
      return FocusBox(
        padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: onTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Label(label),
                      Wrap(
                        spacing: 32,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        children: [titleText, infoText],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (action case final action?)
                SizedBox(width: 260, child: action)
              else
                chevron,
            ],
          ),
        ),
      );
    }

    return FocusBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicSectionTitle(label),
          const SizedBox(height: 4),
          Row(
            children: [
              leading,
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [titleText, infoText],
                          ),
                        ),
                        chevron,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (action case final action?) ...[const SizedBox(height: 4), action],
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: titleFont,
        color: context.relic.goldTitle,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),
  );
}

/// Panel "Tenggat terdekat" untuk questline berbentuk daftar.
class _DueSoon extends ConsumerWidget {
  const _DueSoon(this.view);

  final QuestlineView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final task = view.nearestDue!;
    final due = task.dueDate!;
    final days = daysBetween(today, due);
    final group = view.questline.sections
        .where((section) => section.id == task.sectionId)
        .firstOrNull;
    return _Step(
      label: l10n.dueSoon,
      leading: const Padding(
        padding: EdgeInsets.all(7),
        child: RelicBadge.icon(Icons.calendar_today_outlined),
      ),
      title: task.title,
      info: [
        ?group?.name,
        shortDate(due, l10n.localeName),
        if (days == 0)
          l10n.dayTodayInline
        else if (days < 0)
          l10n.daysLate(-days)
        else
          l10n.daysLeft(days),
      ].join(' · '),
      infoColor: days < 0 ? context.relic.danger : null,
      onTap: () => showTaskDetailSheet(context, task.id),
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
      return FocusBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RelicSectionTitle(l10n.nextStepTitle),
            const SizedBox(height: 10),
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
    return _Step(
      label: l10n.nextStepTitle,
      leading: RelicCheckbox(
        value: task.isDone,
        label: task.title,
        large: true,
        ring: task.ring(c),
        onChanged: (done) => _setDone(ref, task, done: done),
      ),
      title: task.title,
      info: info,
      onTap: () => showTaskDetailSheet(context, task.id),
      action: sendable.isEmpty
          ? null
          : RelicButton(
              label: l10n.sendToWeek(sendable.length),
              primary: false,
              onPressed: () => _send(context, ref, sendable, monday),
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
    return FocusBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicSectionTitle(l10n.done),
          const SizedBox(height: 10),
          Text(
            view.missed > 0 ? l10n.nothingWaitingTitle : l10n.allTasksDoneTitle,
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
    final row = Row(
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
    if (!task.isMissed) return row;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: cutCorners(9, color: c.missedLine, width: 1.2),
        ),
        child: Padding(padding: const EdgeInsets.only(right: 6), child: row),
      ),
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
    required this.today,
    required this.isCurrent,
    required this.open,
    required this.onToggle,
  });

  final Questline questline;
  final SectionView section;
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
                        else
                          QuestStar(
                            finished: section.isFinished,
                            current: isCurrent,
                          ),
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
            padding: const EdgeInsets.only(left: 24, right: 8, bottom: 4),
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
      info: task.isDone
          ? l10n.done
          : due == null
          ? ''
          : shortDate(due, l10n.localeName),
      infoColor: due != null && due.isBefore(today) ? c.danger : c.accent,
    );
  }
}
