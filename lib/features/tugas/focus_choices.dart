import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_panel.dart';
import '../karakter/xp_repository.dart';
import '../kategori/category_repository.dart';
import 'task.dart';
import 'task_choice_card.dart';
import 'task_labels.dart';
import 'task_repository.dart';

/// Panel memilih paling banyak tiga fokus hari ini. Urutan ketukannya menjadi
/// nomor fokus.
class FocusChoices extends ConsumerWidget {
  const FocusChoices({
    super.key,
    required this.choices,
    required this.picked,
    required this.onPicked,
  });

  final List<Task> choices;
  final List<String> picked;
  final ValueChanged<List<String>> onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    final columns = wideLayout(context) ? 2 : 1;

    Widget card(Task task) {
      final isPicked = picked.contains(task.id);
      return ChoiceCard(
        key: ValueKey(task.id),
        title: task.title,
        isDone: task.isDone,
        info: taskInfo(
          task,
          today: today,
          categories: categories,
          playerClass: ref.watch(playerClassProvider),
          l10n: l10n,
        ),
        number: picked.indexOf(task.id) + 1,
        onTap: isPicked || picked.length < maxFocus
            ? () => onPicked(
                isPicked
                    ? [
                        for (final id in picked)
                          if (id != task.id) id,
                      ]
                    : [...picked, task.id],
              )
            : null,
      );
    }

    return RelicPanelSliver(
      sliver: SliverPadding(
        padding: const EdgeInsets.only(top: 6, right: 8),
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: RelicSectionTitle(
                l10n.todayTasksTitle,
                info: l10n.focusPicked(picked.length, maxFocus),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(top: 6)),
            if (choices.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    l10n.noTasksToday,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.relic.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            SliverList.builder(
              itemCount: (choices.length / columns).ceil(),
              itemBuilder: (_, row) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = row * columns; i < (row + 1) * columns; i++) ...[
                    if (i > row * columns) const SizedBox(width: 10),
                    Expanded(
                      child: i < choices.length
                          ? card(choices[i])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
