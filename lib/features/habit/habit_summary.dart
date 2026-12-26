import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/habit_history.dart';
import '../minggu/week_strip.dart';
import 'habit.dart';
import 'habit_calendar.dart';
import 'habit_labels.dart';
import 'habit_row.dart';

String _progress(AppLocalizations l10n, ({int kept, int due}) today) =>
    today.due == 0
    ? l10n.habitsNoneToday
    : l10n.habitsToday(today.kept, today.due);

/// Ringkasan di atas daftar habit versi HP, dengan deretan Senin sampai Minggu.
class HabitSummary extends StatelessWidget {
  const HabitSummary(this.habits, {super.key, required this.today});

  final List<HabitHistory> habits;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final counts = habitsOn(habits, today);
    final monday = mondayOf(today);
    return Column(
      children: [
        RelicPanel(
          padding: const EdgeInsets.fromLTRB(22, 12, 18, 12),
          child: Row(
            children: [
              _Ring(counts, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _progress(l10n, counts),
                      style: TextStyle(
                        color: c.text,
                        fontSize: 16.5,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      longestStreak(habits)?.longestLabel(l10n) ??
                          l10n.noStreakYet,
                      style: TextStyle(color: c.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: WeekDays(
            monday: monday,
            today: today,
            done: {
              for (var i = 0; i < 7; i++)
                if (allKeptOn(habits, addDays(monday, i))) addDays(monday, i),
            },
            doneLabel: l10n.allHabitsDone,
          ),
        ),
      ],
    );
  }
}

/// Kolom kanan di komputer: progres hari ini, streak terpanjang, dan kalender
/// sebulan yang menggantikan deretan Senin sampai Minggu.
class HabitOverview extends StatelessWidget {
  const HabitOverview(this.habits, {super.key, required this.today});

  final List<HabitHistory> habits;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final counts = habitsOn(habits, today);
    final left = counts.due - counts.kept;
    final longest = longestStreak(habits);
    final strong = TextStyle(
      color: c.text,
      fontSize: 16,
      height: 1.25,
      fontWeight: FontWeight.w700,
    );
    final soft = TextStyle(color: c.textSecondary, fontSize: 13.5);
    final first = [
      for (final history in habits)
        if (history.habit.type != HabitType.temptation) history.habit.start,
    ].fold(today, (a, b) => b.isBefore(a) ? b : a);

    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicSectionTitle(l10n.habitSummary),
          const SizedBox(height: 18),
          Row(
            children: [
              _Ring(counts, size: 68),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_progress(l10n, counts), style: strong),
                    if (counts.due > 0)
                      Text(
                        left == 0 ? l10n.habitsAllDone : l10n.habitsLeft(left),
                        style: soft,
                      ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 34, color: c.divider),
          Row(
            children: [
              SizedBox(
                width: 68,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      StreakFlame(size: 22, lit: longest != null),
                      const SizedBox(width: 5),
                      Text(
                        '${longest?.streak ?? 0}',
                        style: TextStyle(
                          fontFamily: titleFont,
                          color: c.text,
                          fontSize: 28,
                          height: 1.1,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.longestStreak, style: strong),
                    Text(
                      longest?.habit.name ?? l10n.noStreakYet,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: soft,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 28, color: c.divider),
          MarkedCalendar(
            first: first,
            today: today,
            markOf: (day) =>
                allKeptOn(habits, day) ? DayMark.done : DayMark.none,
            labelOf: (day) => [
              longDay(day, l10n.localeName),
              if (allKeptOn(habits, day)) l10n.allHabitsDone,
            ].join(', '),
          ),
          const SizedBox(height: 14),
          MarkLegend([(DayMark.done, l10n.allHabitsDone)]),
        ],
      ),
    );
  }
}

/// Segi delapan yang garisnya terisi sesuai habit yang tercapai.
class _Ring extends StatelessWidget {
  const _Ring(this.counts, {required this.size});

  final ({int kept, int due}) counts;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final (:kept, :due) = counts;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: due == 0 ? 0 : kept / due),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        builder: (_, t, child) =>
            CustomPaint(painter: _RingPainter(c, t), child: child),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Text(
              '$kept/$due',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: c.text,
                fontSize: size * 0.27,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.colors, this.t);

  final RelicColors colors;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    final box = octagon(center, r * 0.96);
    canvas
      ..drawPath(box, Paint()..color = c.panel)
      ..drawPath(box, line(c.goldPale, 2.4));
    if (t <= 0) return;
    // Titik awalnya tengah sisi atas, searah jarum jam.
    final half = r * 0.96;
    final corners = [
      for (var i = 0; i < 8; i++)
        center + Offset.fromDirection((i * 45 - 67.5) * 3.14159265 / 180, half),
    ];
    final top = Offset(center.dx, corners.first.dy);
    final path = Path()..moveTo(top.dx, top.dy);
    for (final corner in corners) {
      path.lineTo(corner.dx, corner.dy);
    }
    path.lineTo(top.dx, top.dy);
    final metric = path.computeMetrics().first;
    final done = metric.extractPath(0, metric.length * t);
    canvas
      ..drawPath(done, line(c.glow, 6.5))
      ..drawPath(done, line(c.accent, 3));
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.colors != colors;
}
