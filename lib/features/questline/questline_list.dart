import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_tag.dart';
import '../kategori/category_repository.dart';
import '../tugas/task_labels.dart';
import 'quest_medallion.dart';
import 'questline.dart';
import 'questline_icons.dart';
import 'questline_labels.dart';
import 'questline_repository.dart';
import 'questline_view.dart';

/// Layar 11: isi pilihan Questline di tab Weekly.
class QuestlineList extends ConsumerStatefulWidget {
  const QuestlineList({super.key});

  @override
  ConsumerState<QuestlineList> createState() => _QuestlineListState();
}

class _QuestlineListState extends ConsumerState<QuestlineList> {
  var _showDone = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    // Database lokal menjawab jauh sebelum layar loading sempat berarti.
    final all = ref.watch(questlineViewsProvider);
    if (all == null) return const SizedBox(height: 200);
    final active = [...all.where((view) => !view.questline.isDone)];
    final done = [...all.where((view) => view.questline.isDone)]
      ..sort(
        (a, b) => b.questline.completedAt!.compareTo(a.questline.completedAt!),
      );
    if (all.isEmpty) return const _Empty();

    void create() => context.push('/buat-questline');

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: RelicSectionTitle(
              l10n.questlinesActive,
              info: '${active.length}',
            ),
          ),
          const SizedBox(height: 8),
          for (final view in active) _QuestlineCard(view),
          const SizedBox(height: 4),
          Row(
            children: [
              if (done.isNotEmpty)
                Expanded(
                  flex: 2,
                  child: _DoneToggle(
                    label: '${l10n.done} (${done.length})',
                    open: _showDone,
                    onTap: () => setState(() => _showDone = !_showDone),
                  ),
                ),
              // Di tampilan komputer, tombolnya ada di header.
              if (!wideLayout(context))
                Expanded(
                  flex: 3,
                  child: RelicButton(
                    label: l10n.newQuestline,
                    onPressed: create,
                  ),
                ),
            ],
          ),
          Fold(
            visible: _showDone && done.isNotEmpty,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: RelicPanel(
                padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
                child: Column(
                  children: [
                    for (final (i, view) in done.indexed) ...[
                      if (i > 0) Divider(height: 1, color: c.divider),
                      _DoneRow(view),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneToggle extends StatelessWidget {
  const _DoneToggle({
    required this.label,
    required this.open,
    required this.onTap,
  });

  final String label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              const SizedBox(width: 6),
              AnimatedRotation(
                turns: open ? 0.25 : 0,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : foldTime,
                curve: Curves.easeInOut,
                child: Icon(Icons.chevron_right, size: 20, color: c.goldTitle),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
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

class _DoneRow extends StatelessWidget {
  const _DoneRow(this.view);

  final QuestlineView view;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.push('/questline/${view.questline.id}'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(Icons.check, size: 20, color: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  view.questline.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                l10n.countTasks(view.done),
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
              Icon(Icons.chevron_right, size: 20, color: c.gold),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestlineCard extends ConsumerWidget {
  const _QuestlineCard(this.view);

  final QuestlineView view;

  /// Selebar ini ke atas, kartunya dibagi tiga: persen, isi, dan berikutnya.
  static const _wideFrom = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final questline = view.questline;
    final info = questlineInfo(
      questline,
      categories: ref.watch(categoriesProvider).value ?? const [],
      l10n: l10n,
    ).capitalized;
    final today = ref.watch(currentDayProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        child: Material(
          color: c.panel,
          shape: cutCorners(12, color: c.gold, width: 1.4),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/questline/${questline.id}'),
            child: LayoutBuilder(
              builder: (context, box) =>
                  wideLayout(context) && box.maxWidth >= _wideFrom
                  ? _wide(context, info, today)
                  : _narrow(context, info),
            ),
          ),
        ),
      ),
    );
  }

  /// Ikon, nama, dan bentuknya. Di HP, [info] berbaris di bawah nama.
  Widget _title(BuildContext context, {required bool wide, String? info}) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final name = Text(
      view.questline.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: c.text,
        fontSize: wide ? 18 : 16.5,
        height: 1.25,
        fontWeight: FontWeight.w700,
      ),
    );
    final tag = RelicTag(view.questline.shape.label(l10n));
    return Row(
      crossAxisAlignment: info == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        QuestBadge(view.questline.icon, size: info == null ? 28 : 32),
        const SizedBox(width: 8),
        if (wide)
          Flexible(child: name)
        else
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                name,
                if (info != null)
                  Text(
                    info,
                    style: TextStyle(color: c.textSecondary, fontSize: 13),
                  ),
              ],
            ),
          ),
        const SizedBox(width: 10),
        tag,
      ],
    );
  }

  Widget _narrow(BuildContext context, String info) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final (label, hint) = _hint(l10n);
    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _title(context, wide: false, info: info),
                const SizedBox(height: 5),
                RelicProgressLine(value: view.progress),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.questTasks(view.done, view.total),
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    Text(
                      '${view.percent}%',
                      style: TextStyle(
                        color: c.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 7),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.mutedPanel,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (label != null)
                        TextSpan(
                          text: '$label  ',
                          style: TextStyle(color: c.textSecondary),
                        ),
                      TextSpan(
                        text: hint,
                        style: TextStyle(
                          color: c.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _wide(BuildContext context, String info, DateTime today) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 20, 18),
      child: Row(
        children: [
          QuestMedallion(
            progress: view.progress,
            percent: view.percent,
            size: 96,
            caption: l10n.percentDoneLabel,
          ),
          const SizedBox(width: 22),
          Expanded(
            flex: 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _title(context, wide: true),
                const SizedBox(height: 3),
                Text(
                  info,
                  style: TextStyle(color: c.textSecondary, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                RelicProgressLine(value: view.progress),
                const SizedBox(height: 4),
                Text(
                  l10n.questTasksDone(view.done, view.total),
                  style: TextStyle(color: c.textSecondary, fontSize: 13.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Container(width: 1.2, height: 92, color: c.goldPale),
          const SizedBox(width: 24),
          Expanded(flex: 5, child: _upNext(context, today)),
          Icon(Icons.chevron_right, size: 22, color: c.gold),
        ],
      ),
    );
  }

  /// Kolom kanan di komputer.
  Widget _upNext(BuildContext context, DateTime today) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    var task = view.questline.isStaged ? null : view.nearestDue;
    final due = task != null;
    task ??= view.next;
    final (_, hint) = _hint(l10n);
    final title = view.isReadyToClose ? hint : task?.title ?? hint;
    final String? when;
    if (view.isReadyToClose || task == null) {
      when = null;
    } else if (due) {
      when = shortDate(task.dueDate!, l10n.localeName);
    } else if (task.plannedDate != null || task.plannedWeek != null) {
      when = planLabel(task, today, l10n);
    } else {
      when = null;
    }
    if (title == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!view.isReadyToClose && task != null)
          Text(
            due ? l10n.dueSoonShort : l10n.nextUpShort,
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          ),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: c.text,
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (when != null)
          Text(
            when,
            style: TextStyle(
              color: due && task!.dueDate!.isBefore(today)
                  ? c.danger
                  : c.accent,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }

  /// Baris abu-abu di bawah: apa yang perlu diperhatikan berikutnya.
  (String?, String?) _hint(AppLocalizations l10n) {
    if (view.isReadyToClose) {
      return (
        null,
        view.missed > 0 ? l10n.nothingWaitingTitle : l10n.allTasksDoneTitle,
      );
    }
    final next = view.next;
    if (view.questline.shape == QuestShape.list) {
      if (view.nearestDue case final task?) {
        final day = shortDate(task.dueDate!, l10n.localeName);
        return (l10n.nearestDue, '${task.title}, $day');
      }
    }
    if (next != null) return (l10n.nextUp, next.title);
    final section = view.current?.section?.name;
    return (null, section == null ? null : l10n.fillFirst(section));
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: RelicPanel(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: RelicMedallion(icon: Icons.map_outlined, size: 84),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.questlineEmptyTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: titleFont,
                color: c.goldTitle,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.questlineEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 15),
            ),
            const SizedBox(height: 18),
            RelicButton(
              label: l10n.newQuestline,
              onPressed: () => context.push('/buat-questline'),
            ),
          ],
        ),
      ),
    );
  }
}
