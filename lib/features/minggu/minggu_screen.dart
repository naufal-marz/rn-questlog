import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../tugas/hari_ini_screen.dart';
import '../tugas/task.dart';
import '../tugas/task_repository.dart';
import 'day_rows.dart';
import 'unscheduled_chips.dart';
import 'viewed_week.dart';
import 'week_focus_panel.dart';
import 'week_plan.dart';
import 'week_strip.dart';

/// Layar 08 Weekly: pilihan `Minggu | Questline`, lalu isi minggunya.
class MingguScreen extends ConsumerWidget {
  const MingguScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final showsWeek = ref.watch(weeklyTabProvider) == WeeklyTab.week;
    final monday = ref.watch(viewedWeekProvider);
    ref.listen(tasksProvider, (_, next) {
      if (next is AsyncData) ChangeTimer.stopAfterFrame();
    });

    return RelicPage(
      title: l10n.tabWeekly,
      subtitle: showsWeek ? weekRange(monday, l10n.localeName) : null,
      slivers: [
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: WeeklyTabs(),
          ),
        ),
        if (showsWeek) ...[
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 6, bottom: 8),
              child: WeekStrip(),
            ),
          ),
          TasksLoading(
            builder: (_, tasks) => SliverToBoxAdapter(
              child: _FadeBetween(
                id: monday,
                child: _Week(tasks: tasks, monday: monday),
              ),
            ),
          ),
        ] else
          const SliverToBoxAdapter(child: _QuestlineSoon()),
      ],
    );
  }
}

/// Isi minggu lama memudar, yang baru muncul, dan tingginya menyesuaikan.
class _FadeBetween extends StatelessWidget {
  const _FadeBetween({required this.id, required this.child});

  final Object id;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250),
    switchInCurve: Curves.easeInOut,
    switchOutCurve: Curves.easeInOut,
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        for (final child in previous)
          Positioned(top: 0, left: 0, right: 0, child: child),
        ?current,
      ],
    ),
    child: KeyedSubtree(key: ValueKey(id), child: child),
  );
}

class _Week extends ConsumerWidget {
  const _Week({required this.tasks, required this.monday});

  final List<Task> tasks;
  final DateTime monday;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(currentDayProvider);
    final plan = WeekPlan.of(tasks, monday, today);
    final past = monday.isBefore(mondayOf(today));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Minggu yang sudah lewat tidak perlu diajak merencanakan.
        if (!past || plan.focus.isNotEmpty) ...[
          WeekFocusPanel(plan: plan, today: today),
          const SizedBox(height: 14),
        ],
        _Buttons(monday: monday, today: today),
        DayRows(plan: plan, today: today),
        if (plan.unscheduled.isNotEmpty) ...[
          const SizedBox(height: 20),
          UnscheduledChips(plan.unscheduled),
        ],
      ],
    );
  }
}

/// Rencanakan Minggu dan Review. Yang ditonjolkan menyesuaikan waktu: mulai
/// Sabtu, Review yang ditonjolkan.
class _Buttons extends StatelessWidget {
  const _Buttons({required this.monday, required this.today});

  final DateTime monday;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canPlan = !monday.isBefore(mondayOf(today));
    final review = reviewWeekFor(monday, today);
    if (!canPlan && review == null) return const SizedBox.shrink();
    final reviewFirst = !canPlan || today.weekday >= DateTime.saturday;

    return Padding(
      padding: const EdgeInsets.only(left: 5, right: 5, bottom: 16),
      child: Row(
        children: [
          if (canPlan)
            Expanded(
              flex: 3,
              child: RelicButton(
                label: l10n.planWeek,
                primary: review == null || !reviewFirst,
                onPressed: () =>
                    context.push('/rencana-minggu/${toIsoDate(monday)}'),
              ),
            ),
          if (canPlan && review != null) const SizedBox(width: 4),
          if (review != null)
            Expanded(
              flex: 2,
              child: RelicButton(
                label: canPlan && review != monday
                    ? l10n.reviewLastWeek
                    : l10n.review,
                primary: reviewFirst,
                onPressed: () =>
                    context.push('/review-minggu/${toIsoDate(review)}'),
              ),
            ),
        ],
      ),
    );
  }
}

/// Isi pilihan Questline sampai langkah 8.5.
class _QuestlineSoon extends StatelessWidget {
  const _QuestlineSoon();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: RelicPanel(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Text(
        AppLocalizations.of(context).emptyPage,
        textAlign: TextAlign.center,
        style: TextStyle(color: context.relic.textSecondary, fontSize: 16),
      ),
    ),
  );
}
