import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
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
import 'questline.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final questline = view.questline;
    final (label, hint) = _hint(l10n);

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
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    questline.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: c.text,
                                      fontSize: 16.5,
                                      height: 1.25,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    questlineInfo(
                                      questline,
                                      categories:
                                          ref.watch(categoriesProvider).value ??
                                          const [],
                                      l10n: l10n,
                                    ).capitalized,
                                    style: TextStyle(
                                      color: c.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            RelicTag(questline.shape.label(l10n)),
                          ],
                        ),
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
            ),
          ),
        ),
      ),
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
