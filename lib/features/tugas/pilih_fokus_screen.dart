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
import 'hari_ini_screen.dart';
import 'focus_choices.dart';
import 'task_repository.dart';
import 'today_plan.dart';

/// Langkah 05-3 yang dibuka langsung dari panel Fokus, tanpa dua langkah
/// sebelumnya.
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

  List<String> _pickedIn(TodayPlan plan) =>
      plan.pickedFocus(_picked ?? [for (final task in plan.focus) task.id]);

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
    final hasChoices = switch (ref.watch(todayPlanProvider).value) {
      final plan? => plan.focusChoices.isNotEmpty,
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
                FocusChoices(
                  choices: plan.focusChoices,
                  picked: _pickedIn(plan),
                  onPicked: (picked) => setState(() => _picked = picked),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
