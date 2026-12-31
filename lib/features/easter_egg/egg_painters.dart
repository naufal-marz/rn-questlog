import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/relic_colors.dart';
import '../../core/widgets/svg_path.dart';

final _ropes = svgPath('M-6 16L-9 34M6 16L9 34M0 18V33');
final _envelope = svgPath(
  'M0-22C14-22 20-12 20-3C20 8 9 14 4 18H-4C-9 14-20 8-20-3C-20-12-14-22 0-22Z',
);
final _ribs = svgPath('M0-22C-8-14-8 8-2 18M0-22C8-14 8 8 2 18');
final _knot = svgPath('M-4 18H4L5 21H-5Z');
final _map = svgPath('M-14 34H14V44H-14Z');
final _rolls = svgPath(
  'M-14 33a3 6 0 0 0 0 12a3 6 0 0 0 0-12ZM14 33a3 6 0 0 0 0 12a3 6 0 0 0 0-12Z',
);
final _band = svgPath('M-3 34H3V44H-3Z');

Paint _line(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..color = color;

/// Balon pembawa gulungan peta. [at] adalah tengah balonnya.
void paintBalloon(
  Canvas canvas,
  RelicColors c, {
  required Offset at,
  required double scale,
  double degrees = 0,
  double opacity = 1,
}) {
  if (opacity <= 0) return;
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.scale(scale);
  canvas.rotate(degrees * math.pi / 180);
  if (opacity < 1) {
    canvas.saveLayer(
      const Rect.fromLTRB(-30, -30, 30, 52),
      Paint()..color = Color.fromRGBO(0, 0, 0, opacity),
    );
  }
  canvas
    ..drawPath(_ropes, _line(c.gold, 1.3))
    ..drawPath(_envelope, Paint()..color = const Color(0xFFC4584F))
    ..drawPath(_envelope, _line(c.panel, 1.6))
    ..drawPath(_ribs, _line(const Color(0xFFE39A8E), 1.2))
    ..drawPath(_knot, Paint()..color = c.headerGold)
    ..drawPath(_map, Paint()..color = const Color(0xFFFBF3DC))
    ..drawPath(_map, _line(c.goldTitle, 1.4))
    ..drawPath(_rolls, Paint()..color = c.headerGold)
    ..drawPath(_rolls, _line(c.goldTitle, 1.2))
    ..drawPath(_band, Paint()..color = const Color(0xFF6E9A6A));
  if (opacity < 1) canvas.restore();
  canvas.restore();
}

/// Balon diam, untuk kartu cerita dan baris gelar.
class BalloonIcon extends CustomPainter {
  BalloonIcon(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    // Gambarnya dari y -22 sampai 45.
    final scale = size.height / 67;
    paintBalloon(
      canvas,
      colors,
      at: Offset(size.width / 2, 22 * scale),
      scale: scale,
      degrees: 4,
    );
  }

  @override
  bool shouldRepaint(BalloonIcon old) => old.colors != colors;
}

final _head = svgPath(
  'M-9 21C-21 20-29 13-29 3C-29-8-21-15-13-22C-5-29 0-41 5-60C8-43 13-30 19-21'
  'C25-13 28-7 28 1C28 12 20 20 9 21C10 25 13 27 19 28C30 30 35 36 36 46H-36'
  'C-35 36-30 30-19 28C-13 27-10 25-9 21Z',
);

double _part(double time, double from, double to) =>
    ((time - from) / (to - from)).clamp(0.0, 1.0);

/// Sosok hijau yang mengintip. [base] adalah tengah tepi tempatnya sembunyi,
/// [time] detik sejak mulai.
void paintSilhouette(
  Canvas canvas,
  RelicColors c, {
  required Offset base,
  required double scale,
  required double time,
  double opacity = 1,
}) {
  double ease(double from, double to) =>
      Curves.easeInOut.transform(_part(time, from, to));
  final dark = c.darkness >= 0.5;
  final green = dark ? const Color(0xFF7FB183) : const Color(0xFF6E9A6A);

  // Kepala: naik sedikit melewati tempatnya, lalu turun cepat.
  final up =
      Curves.easeOutBack.transform(_part(time, 0.9, 1.5)) - ease(4.35, 4.65);
  final turn = 6 * ease(1.9, 2.2) - 12 * ease(2.7, 3.0) + 6 * ease(3.6, 3.85);
  // Kaget: melompat kecil.
  final startled = 5 * math.sin(math.pi * _part(time, 4.1, 4.35));
  if (up > 0) {
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(base.dx - 60, base.dy - 90, base.dx + 60, base.dy),
      )
      ..translate(
        base.dx,
        base.dy - 46 * scale + (1 - up) * 112 * scale - startled,
      )
      ..scale(scale)
      ..translate(0, 40)
      ..rotate(turn * math.pi / 180)
      ..translate(0, -40);
    canvas
      ..drawPath(
        _head,
        _line(
          (dark ? c.background : const Color(0xFFE3ECD9)).withValues(
            alpha: opacity,
          ),
          6,
        )..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(_head, Paint()..color = green.withValues(alpha: opacity))
      ..drawCircle(
        const Offset(30, 3),
        6.6,
        Paint()..color = const Color(0xFFD9827A).withValues(alpha: opacity),
      )
      ..restore();
  }

  final hands = math.min(_part(time, 0.5, 0.75), 1 - _part(time, 4.7, 4.95));
  if (hands <= 0) return;
  final fill = Paint()..color = green.withValues(alpha: opacity * hands);
  final edge = _line(
    (dark ? c.panel : const Color(0xFFFFFEFA)).withValues(
      alpha: opacity * hands,
    ),
    1.4,
  );
  for (final side in [-1, 1]) {
    for (var i = 0; i < 3; i++) {
      final finger = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          base.dx + side * 25 + i * 5 - 7.7,
          base.dy - 5 + 4 * (1 - hands),
          5.4,
          10,
        ),
        const Radius.circular(2.7),
      );
      canvas
        ..drawRRect(finger, fill)
        ..drawRRect(finger, edge);
    }
  }
}
