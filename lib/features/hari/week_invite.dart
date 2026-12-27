import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/notice_card.dart';
import '../minggu/review_repository.dart';
import '../questline/questline_repository.dart';
import '../tugas/task_repository.dart';
import 'day_choices.dart';
import 'review_notice.dart';

/// Info mingguan di atas isi Rencanakan Hari Ini:
/// - hari Minggu, di langkah yang pertama terbuka: reviewnya sudah siap;
/// - hari Senin, di langkah yang pertama terbuka: hasil akhir minggu lalu,
///   kalau ada tugas yang selesai setelah direview;
/// - selain hari Senin, di langkah kedua: tautan untuk merencanakan minggu ini
///   selama belum direncanakan. Hari Senin ajakannya ada di halaman pembuka.
class WeekInfo extends ConsumerWidget {
  const WeekInfo({
    super.key,
    required this.isFirst,
    required this.step,
    required this.showResult,
  });

  /// Ini langkah yang pertama terbuka.
  final bool isFirst;
  final int step;

  /// Hasil akhir minggu lalu belum tampil di halaman pembuka.
  final bool showResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(currentDayProvider);
    final monday = mondayOf(today);
    final tasks = ref.watch(tasksProvider).value;
    final quests = ref.watch(questlineViewsProvider);
    final review = ref.watch(reviewStateProvider);
    final reviewPath = '/review-minggu/${toIsoDate(review.monday)}';

    Widget link(String label, IconData icon, String path) => Center(
      child: TextButton.icon(
        onPressed: () => context.push(path),
        style: TextButton.styleFrom(foregroundColor: context.relic.accent),
        icon: Icon(icon, size: 17),
        label: Text(label),
      ),
    );

    final isMonday = today.weekday == DateTime.monday;
    return Column(
      children: [
        if (isFirst && ref.watch(sundayReviewProvider))
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: NoticeCard(
              icon: Icons.calendar_today_outlined,
              title: l10n.reviewReadyTitle,
              body: l10n.reviewNowOrLater,
              button: l10n.review,
              primary: false,
              onTap: () => context.push(reviewPath),
            ),
          ),
        if (isFirst && showResult && isMonday && review.finishedLater > 0)
          link(
            l10n.lastWeekResult(review.finishedLater),
            Icons.check,
            reviewPath,
          ),
        if (step == 2 &&
            !isMonday &&
            tasks != null &&
            !isWeekPlanned(tasks, quests, monday))
          link(
            l10n.planWeekFirst,
            Icons.calendar_today_outlined,
            '/rencana-minggu/${toIsoDate(monday)}',
          ),
      ],
    );
  }
}
