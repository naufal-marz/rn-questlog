import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_background.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/wide_header.dart';
import '../minggu/review_repository.dart';
import '../minggu/week_plan.dart';
import '../tugas/task.dart';

/// Halaman pembuka Rencanakan Hari Ini di hari Senin, selama minggu lalu belum
/// direview atau minggu ini belum punya fokus.
class NewWeekPage extends ConsumerWidget {
  const NewWeekPage({
    super.key,
    required this.today,
    required this.tasks,
    required this.planned,
    required this.onLater,
  });

  /// Hari Senin.
  final DateTime today;
  final List<Task> tasks;

  /// Minggu ini sudah punya fokus.
  final bool planned;

  /// Langsung ke langkah pertama.
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final review = ref.watch(reviewStateProvider);

    final done = finishedIn(tasks, review.monday).length;
    final left = pendingInReview(tasks, review.monday, today).length;
    final reason = !review.due
        ? [
            if (review.finishedLater > 0)
              l10n.lastWeekDone(review.finishedLater),
            l10n.newWeekFocus,
          ].join(' ')
        : switch ((done, left)) {
            (0, 0) => l10n.lastWeekLook,
            (_, 0) => '${l10n.lastWeekDone(done)} ${l10n.lastWeekLook}',
            (0, _) => '${l10n.lastWeekLeft(left)} ${l10n.lastWeekClear(left)}',
            _ =>
              '${l10n.lastWeekDoneLeft(done, left)} ${l10n.lastWeekClear(left)}',
          };

    final panel = RelicPanel(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RelicMedallion(
            icon: Icons.calendar_today_outlined,
            size: wide ? 124 : 113,
            color: c.accent,
          ),
          const SizedBox(height: 28),
          Semantics(
            header: true,
            child: Text(
              l10n.newWeekStarts,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: titleFont,
                color: c.goldTitle,
                fontSize: wide ? 29 : 24,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 540 : 290),
            child: Text(
              reason,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.text, fontSize: 16, height: 1.4),
            ),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 440 : 270),
            child: Divider(height: 1, thickness: 1.2, color: c.goldPale),
          ),
          const SizedBox(height: 22),
          _Path([
            if (review.due) (Icons.check, l10n.review, l10n.lastWeekShort),
            if (!planned)
              (
                Icons.calendar_today_outlined,
                l10n.planShort,
                l10n.thisWeekShort,
              ),
            (Icons.wb_sunny_outlined, l10n.planShort, l10n.todayShort),
          ]),
          const SizedBox(height: 22),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 346),
            child: RelicButton(
              label: review.due ? l10n.startReview : l10n.planThisWeek,
              onPressed: () => context.push(
                review.due
                    ? '/review-minggu/${toIsoDate(review.monday)}'
                    : '/rencana-minggu/${toIsoDate(today)}',
              ),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onLater,
            style: TextButton.styleFrom(foregroundColor: c.textSecondary),
            child: Text(
              l10n.straightToToday,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.5,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: ShrinkOnScroll(
          builder: (context, shrink) => Stack(
            children: [
              const Positioned.fill(child: RelicBackground()),
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (_, box) => SingleChildScrollView(
                    primary: false,
                    child: ConstrainedBox(
                      // Di tengah layar, dan bisa digulir kalau tidak muat.
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            RelicHeader.heightOf(context) + 14,
                            16,
                            20,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: wide ? 680 : 480,
                              ),
                              child: panel,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: wide
                    ? WideHeader(title: l10n.planToday)
                    : ValueListenableBuilder(
                        valueListenable: shrink,
                        builder: (_, value, _) => RelicHeader(
                          title: l10n.planToday,
                          titleSize: 21,
                          shrink: value,
                          subtitle: DateFormat(
                            'EEEE, d MMMM',
                            l10n.localeName,
                          ).format(today),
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

/// Urutan yang akan dijalani: segi delapan berisi ikon yang disambung garis.
/// Yang pertama menyala.
class _Path extends StatelessWidget {
  const _Path(this.stops);

  final List<(IconData icon, String title, String subtitle)> stops;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 133.0 * stops.length),
      child: CustomPaint(
        painter: _PathPainter(c, stops.length),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, (icon, title, subtitle)) in stops.indexed)
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    children: [
                      SizedBox.square(
                        dimension: _PathPainter.size,
                        child: Icon(
                          icon,
                          size: 20,
                          color: index == 0 ? c.panel : c.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.colors, this.count);

  static const size = 52.0;

  final RelicColors colors;
  final int count;

  @override
  void paint(Canvas canvas, Size box) {
    final c = colors;
    final part = box.width / count;
    Offset at(num index) => Offset(part * (index + 0.5), size / 2);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;

    if (count > 1) {
      canvas
        ..drawLine(at(0), at(count - 1), line(c.goldPale, 2.4))
        ..drawLine(at(0), at(0.5), line(c.glow, 6))
        ..drawLine(at(0), at(0.5), line(c.accent, 2.4));
    }
    for (var i = 0; i < count; i++) {
      final first = i == 0;
      canvas
        ..drawPath(
          octagon(at(i), 25.5),
          Paint()..color = first ? c.glow : c.panel,
        )
        ..drawPath(
          octagon(at(i), 21),
          Paint()..color = first ? c.accent : c.panel,
        )
        ..drawPath(octagon(at(i), 21), line(c.gold, 1.5));
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.count != count || old.colors != colors;
}
