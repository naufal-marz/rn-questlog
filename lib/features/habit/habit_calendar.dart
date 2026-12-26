import 'package:flutter/material.dart';

import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_calendar.dart';
import '../../core/widgets/relic_shapes.dart';

enum DayMark { none, done, missed, pending }

/// Kalender sebulan yang tiap harinya diberi tanda. Tidak bisa ditekan.
class MarkedCalendar extends StatelessWidget {
  const MarkedCalendar({
    super.key,
    required this.first,
    required this.today,
    required this.markOf,
    required this.labelOf,
  });

  final DateTime first;
  final DateTime today;
  final DayMark Function(DateTime day) markOf;

  /// Untuk pembaca layar.
  final String Function(DateTime day) labelOf;

  @override
  Widget build(BuildContext context) => RelicMonth(
    initial: today,
    first: first,
    last: today,
    cellHeight: 38,
    cell: (day) => Semantics(
      label: labelOf(day),
      excludeSemantics: true,
      child: Center(
        child: MarkedDay(
          mark: markOf(day),
          text: '${day.day}',
          now: day == today,
          dim: day.isAfter(today),
        ),
      ),
    ),
  );
}

/// Satu tanggal di kalender, atau contohnya di keterangan kalau [text] kosong.
class MarkedDay extends StatelessWidget {
  const MarkedDay({
    super.key,
    required this.mark,
    this.text = '',
    this.now = false,
    this.dim = false,
    this.size = 33,
  });

  final DayMark mark;
  final String text;
  final bool now;
  final bool dim;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final done = mark == DayMark.done;
    return CustomPaint(
      painter: _MarkPainter(c, mark, now: now),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              color: done
                  ? c.panel
                  : mark == DayMark.missed
                  ? c.danger
                  : dim
                  ? c.textSecondary.withValues(alpha: 0.55)
                  : c.text,
              fontSize: 14,
              height: 1.1,
              fontWeight: done || now || mark == DayMark.missed
                  ? FontWeight.w700
                  : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.colors, this.mark, {required this.now});

  final RelicColors colors;
  final DayMark mark;
  final bool now;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    final box = octagon(center, r * 0.94);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    if (now) {
      canvas.drawPath(octagon(center, r * 1.12), Paint()..color = c.glow);
    }
    switch (mark) {
      case DayMark.done:
        canvas.drawPath(box, Paint()..color = c.accent);
      case DayMark.missed:
        canvas
          ..drawPath(box, Paint()..color = c.panel)
          ..drawPath(box, line(c.danger, 1.4));
      case DayMark.pending:
        for (final metric in box.computeMetrics()) {
          final dash = metric.length / 14;
          for (var at = 0.0; at < metric.length - 0.1; at += dash) {
            canvas.drawPath(
              metric.extractPath(at, at + dash * 0.6),
              line(c.gold, 1.4),
            );
          }
        }
      case DayMark.none when now:
        canvas
          ..drawPath(box, Paint()..color = c.panel)
          ..drawPath(box, line(c.accent, 1.8));
      case DayMark.none:
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark || old.now != now || old.colors != colors;
}

/// Keterangan sebuah tanda di bawah kalender.
class MarkLegend extends StatelessWidget {
  const MarkLegend(this.items, {super.key});

  final List<(DayMark, String)> items;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 16,
    runSpacing: 4,
    children: [
      for (final (mark, label) in items)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MarkedDay(mark: mark, size: 14),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: context.relic.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
    ],
  );
}
