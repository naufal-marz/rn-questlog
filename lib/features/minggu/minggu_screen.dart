import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/phone_design.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/wide_header.dart';
import '../cari/search_button.dart';
import '../questline/questline_list.dart';
import '../questline/questline_repository.dart';
import '../questline/questline_view.dart';
import '../tugas/hari_ini_screen.dart';
import '../tugas/task.dart';
import '../tugas/task_repository.dart';
import 'day_rows.dart';
import 'review_repository.dart';
import 'viewed_week.dart';
import 'week_board.dart';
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

    final wide = wideLayout(context);
    final current = mondayOf(ref.watch(currentDayProvider));
    final review = reviewWeekFor(monday, ref.watch(currentDayProvider));
    void open(String path) => context.push(path);
    final opensOn = ref.watch(reviewStateProvider).opensOn;

    return RelicPage(
      tab: 1,
      wide: WidePage(
        maxWidth: 1180,
        beside: const SizedBox(width: 250, height: 44, child: WeeklyTabs()),
        actions: [
          HeaderButton(
            label: l10n.search,
            icon: Icons.search,
            onPressed: () => open('/cari'),
          ),
          if (!showsWeek)
            HeaderButton(
              label: l10n.newQuestline,
              primary: true,
              onPressed: () => open('/buat-questline'),
            )
          else ...[
            HeaderButton(
              label: l10n.prepPack,
              onPressed: () => open('/paket-persiapan'),
            ),
            if (review != null)
              HeaderButton(
                label: opensOn != null
                    ? l10n.firstReview(longDay(opensOn, l10n.localeName))
                    : review == monday
                    ? l10n.reviewWeek
                    : l10n.reviewLastWeek,
                onPressed: opensOn != null
                    ? null
                    : () => open('/review-minggu/${toIsoDate(review)}'),
              ),
            if (!monday.isBefore(current))
              HeaderButton(
                label: l10n.planWeek,
                primary: true,
                onPressed: () => open('/rencana-minggu/${toIsoDate(monday)}'),
              ),
          ],
        ],
      ),
      shrinks: phoneDesign,
      title: l10n.tabWeekly,
      subtitle: showsWeek
          ? weekRange(monday, l10n.localeName)
          : l10n.tabQuestline,
      leading: wide
          ? null
          : RelicRoundButton(
              icon: Icons.checklist,
              tooltip: l10n.prepPack,
              onPressed: () => open('/paket-persiapan'),
            ),
      trailing: const SearchButton(),
      slivers: [
        if (!wide)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: WeeklyTabs(),
            ),
          ),
        if (showsWeek) ...[
          if (!wide)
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
          const SliverToBoxAdapter(child: QuestlineList()),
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
    final quests = focusQuests(ref.watch(questlineViewsProvider), monday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Minggu yang sudah lewat tidak perlu diajak merencanakan.
        if (!past || plan.focus.isNotEmpty || quests.isNotEmpty) ...[
          WeekFocusPanel(plan: plan, quests: quests, today: today),
          const SizedBox(height: 14),
        ],
        if (wideLayout(context))
          WeekBoard(plan: plan, today: today)
        else ...[
          _Buttons(monday: monday, today: today),
          DayRows(plan: plan, today: today),
        ],
      ],
    );
  }
}

/// Rencanakan Minggu dan Review. Di hari Minggu, Review yang ditonjolkan. Akun
/// yang belum melewati hari Minggu pertamanya melihat Review redup, dengan
/// tanggal review pertamanya.
class _Buttons extends ConsumerWidget {
  const _Buttons({required this.monday, required this.today});

  final DateTime monday;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canPlan = !monday.isBefore(mondayOf(today));
    final review = reviewWeekFor(monday, today);
    if (!canPlan && review == null) return const SizedBox.shrink();
    final opensOn = ref.watch(reviewStateProvider).opensOn;
    final reviewFirst =
        opensOn == null && (!canPlan || today.weekday == DateTime.sunday);

    return Padding(
      padding: const EdgeInsets.only(left: 5, right: 5, bottom: 16),
      child: Column(
        children: [
          Row(
            children: [
              if (canPlan)
                Expanded(
                  child: RelicButton(
                    label: l10n.planWeek,
                    oneLine: true,
                    primary: review == null || !reviewFirst,
                    onPressed: () =>
                        context.push('/rencana-minggu/${toIsoDate(monday)}'),
                  ),
                ),
              if (canPlan && review != null) const SizedBox(width: 4),
              if (review != null)
                Expanded(
                  child: RelicButton(
                    oneLine: true,
                    label: canPlan && review != monday
                        ? l10n.reviewLastWeek
                        : l10n.review,
                    primary: reviewFirst,
                    onPressed: opensOn != null
                        ? null
                        : () => context.push(
                            '/review-minggu/${toIsoDate(review)}',
                          ),
                  ),
                ),
            ],
          ),
          if (review != null && opensOn != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.firstReview(longDay(opensOn, l10n.localeName)),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.relic.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
