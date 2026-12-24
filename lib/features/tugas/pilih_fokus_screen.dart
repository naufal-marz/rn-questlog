import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_footer.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../kategori/category_repository.dart';
import 'hari_ini_screen.dart';
import 'task.dart';
import 'task_choice_card.dart';
import 'task_labels.dart';
import 'task_repository.dart';
import 'today_plan.dart';

/// Layar 05-3, memilih paling banyak tiga fokus. Nanti menjadi langkah ketiga
/// Rencanakan Hari Ini (langkah 8.6).
class PilihFokusScreen extends ConsumerStatefulWidget {
  const PilihFokusScreen({super.key});

  @override
  ConsumerState<PilihFokusScreen> createState() => _PilihFokusScreenState();
}

class _PilihFokusScreenState extends ConsumerState<PilihFokusScreen> {
  /// Urutan ketukannya menjadi nomor fokus. Kosong berarti belum diubah, jadi
  /// mengikuti fokus yang tersimpan.
  List<String>? _picked;
  var _saving = false;

  static List<Task> _choices(TodayPlan plan) => [
    ...plan.focus,
    ...plan.overdue,
    ...plan.others,
  ];

  /// Tanpa tugas yang sementara itu dihapus atau dipindah ke hari lain.
  List<String> _pickedIn(TodayPlan plan) {
    final available = {for (final task in _choices(plan)) task.id};
    return [
      for (final id in _picked ?? [for (final task in plan.focus) task.id])
        if (available.contains(id)) id,
    ];
  }

  void _toggle(TodayPlan plan, String id) {
    final picked = _pickedIn(plan);
    if (!picked.remove(id)) {
      if (picked.length >= maxFocus) return;
      picked.add(id);
    }
    setState(() => _picked = picked);
  }

  void _close() => context.canPop() ? context.pop() : context.go('/hari-ini');

  Future<void> _save() async {
    final plan = ref.read(todayPlanProvider).value;
    if (plan == null || _saving) return;
    setState(() => _saving = true);
    ChangeTimer.start();
    try {
      final repository = await ref.read(taskRepositoryProvider.future);
      await repository.setFocus(ref.read(currentDayProvider), _pickedIn(plan));
      if (mounted) _close();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final today = ref.watch(currentDayProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final hasChoices = switch (ref.watch(todayPlanProvider).value) {
      final plan? => _choices(plan).isNotEmpty,
      null => false,
    };

    return RelicPage(
      title: l10n.pickFocus,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: _close,
      ),
      footer: RelicFooter(
        secondaryLabel: l10n.back,
        onSecondary: _close,
        label: l10n.startToday,
        onPressed: hasChoices && !_saving ? _save : null,
      ),
      slivers: [
        TasksLoading(
          builder: (plan, _) {
            final picked = _pickedIn(plan);
            final choices = _choices(plan);
            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 20),
                    child: Column(
                      children: [
                        Text(
                          l10n.focusQuestion,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: titleFont,
                            color: c.goldTitle,
                            fontSize: 18.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.focusSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                RelicPanelSliver(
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
                                  color: c.textSecondary,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        SliverList.builder(
                          itemCount: choices.length,
                          itemBuilder: (_, index) {
                            final task = choices[index];
                            final number = picked.indexOf(task.id) + 1;
                            final available =
                                number > 0 || picked.length < maxFocus;
                            return TaskChoiceCard(
                              key: ValueKey(task.id),
                              task: task,
                              info: taskInfo(
                                task,
                                today: today,
                                categories: categories,
                                l10n: l10n,
                              ),
                              number: number,
                              onTap: available
                                  ? () => _toggle(plan, task.id)
                                  : null,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
