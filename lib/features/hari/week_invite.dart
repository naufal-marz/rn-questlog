import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/device/device_preferences.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_shapes.dart';
import '../minggu/review_repository.dart';
import '../questline/questline_repository.dart';
import '../tugas/task_repository.dart';
import 'day_choices.dart';

/// Ajakan mingguan di Hari Ini, setiap hari Minggu: menutup minggu ini, lalu
/// langsung merencanakan minggu depan. Hilang setelah minggunya direview, atau
/// setelah disembunyikan.
class WeekendInvite extends ConsumerStatefulWidget {
  const WeekendInvite({super.key});

  @override
  ConsumerState<WeekendInvite> createState() => _WeekendInviteState();
}

class _WeekendInviteState extends ConsumerState<WeekendInvite> {
  static const _key = 'week_invite_hidden';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final review = ref.watch(reviewStateProvider);
    final monday = review.monday;
    final preferences = ref.watch(devicePreferencesProvider);
    final visible =
        today.weekday == DateTime.sunday &&
        review.due &&
        !preferences.read(_key).contains(toIsoDate(monday));

    return Fold(
      visible: visible,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InviteCard(
          title: l10n.closeWeekTitle,
          body: l10n.closeWeekBody,
          onTap: () => context.push('/review-minggu/${toIsoDate(monday)}'),
          onHide: () =>
              setState(() => preferences.write(_key, [toIsoDate(monday)])),
        ),
      ),
    );
  }
}

/// Ajakan di Rencanakan Hari Ini selama minggu ini belum punya fokus. Hari
/// Senin berupa kartu, hari lain cukup satu baris tautan.
///
/// Hari Senin juga menjadi pengingat terakhir untuk Review minggu lalu. Kalau
/// sudah direview dan ada tugas yang selesai setelahnya, hasil akhirnya
/// disebutkan.
class PlanWeekInvite extends ConsumerWidget {
  const PlanWeekInvite({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final today = ref.watch(currentDayProvider);
    final monday = mondayOf(today);
    final tasks = ref.watch(tasksProvider).value;
    final quests = ref.watch(questlineViewsProvider);
    if (tasks == null) return const SizedBox.shrink();
    final planned = hasWeekFocus(tasks, quests, monday);

    Widget link(String label, IconData icon, String path) => Center(
      child: TextButton.icon(
        onPressed: () => context.push(path),
        style: TextButton.styleFrom(foregroundColor: c.accent),
        icon: Icon(icon, size: 17),
        label: Text(label),
      ),
    );

    if (today.weekday != DateTime.monday) {
      return planned
          ? const SizedBox.shrink()
          : link(
              l10n.planWeekFirst,
              Icons.calendar_today_outlined,
              '/rencana-minggu/${toIsoDate(monday)}',
            );
    }
    final review = ref.watch(reviewStateProvider);
    final reviewPath = '/review-minggu/${toIsoDate(review.monday)}';
    return Column(
      children: [
        if (review.finishedLater > 0)
          link(
            l10n.lastWeekResult(review.finishedLater),
            Icons.check,
            reviewPath,
          ),
        if (review.due || !planned)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InviteCard(
              title: planned ? l10n.reviewDueTitle : l10n.newWeekTitle,
              body: planned
                  ? l10n.reviewDueBody
                  : review.due
                  ? l10n.newWeekReviewBody
                  : l10n.newWeekBody,
              onTap: () => context.push(
                review.due
                    ? reviewPath
                    : '/rencana-minggu/${toIsoDate(monday)}',
              ),
            ),
          ),
      ],
    );
  }
}

/// Kartu ajakan biru muda. Selalu bisa dilewati.
class InviteCard extends StatelessWidget {
  const InviteCard({
    super.key,
    required this.title,
    required this.body,
    required this.onTap,
    this.onHide,
  });

  final String title;
  final String body;
  final VoidCallback onTap;

  /// Kalau diisi, ada tombol X di kanan.
  final VoidCallback? onHide;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Material(
      color: c.glow,
      shape: cutCorners(11, color: c.accentSoft, width: 1.2),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                  child: Row(
                    children: [
                      const RelicBadge.icon(Icons.calendar_today_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: c.text,
                                fontSize: 15.5,
                                height: 1.25,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              body,
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 13.5,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onHide == null)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Icon(Icons.chevron_right, color: c.accent),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (onHide != null)
            IconButton(
              tooltip: AppLocalizations.of(context).hideInvite,
              color: c.textSecondary,
              icon: const Icon(Icons.close, size: 20),
              onPressed: onHide,
            ),
        ],
      ),
    );
  }
}
