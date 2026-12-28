import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import 'intro_motion.dart';
import 'picture_parts.dart';

/// Gambar 24-1: fokus hari ini, dua tugas selesai dan satu menunggu.
class FocusPicture extends StatelessWidget {
  const FocusPicture({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return PictureCanvas(
      height: 251,
      children: [
        const PictureFrame(),
        Positioned(
          left: 24,
          top: 21,
          child: Piece(
            0,
            pop: true,
            child: Drawn(
              start: 0.15,
              length: 0.7,
              builder: (context, value) => CustomPaint(
                size: const Size.square(68),
                painter: _Ring(c, value * 2 / 3),
              ),
            ),
          ),
        ),
        pictureText(
          '2/3',
          y: 55,
          left: 24,
          width: 68,
          align: TextAlign.center,
          size: 21,
          color: c.text,
          weight: FontWeight.w700,
          title: true,
        ),
        pictureText(
          l10n.introFocusTitle,
          y: 48,
          left: 108,
          size: 18,
          color: c.text,
          weight: FontWeight.w700,
        ),
        pictureText(
          l10n.introFocusLeft,
          y: 70,
          left: 108,
          size: 14,
          color: c.textSecondary,
        ),
        for (final (i, task) in [
          l10n.introTaskReport,
          l10n.introTaskBill,
        ].indexed)
          Positioned(
            left: 24,
            top: 101.0 + 44 * i,
            width: 294,
            height: 39,
            child: Piece(2 + i * 2, child: DoneRow(task)),
          ),
        Positioned(
          left: 16,
          top: 191,
          width: 310,
          height: 45,
          child: Piece(
            6,
            child: CutBox(
              cut: 11,
              fill: c.button,
              line: c.gold,
              width: 1.6,
              glow: c.glow,
              glowWidth: 4,
              child: Stack(
                children: [
                  Positioned(
                    left: 17,
                    top: 11,
                    child: Tick(ring: c.onButton, size: 23),
                  ),
                  pictureText(
                    l10n.introTaskBackground,
                    y: 22.5,
                    left: 53,
                    width: 244,
                    size: 16.5,
                    color: c.onButton,
                    weight: FontWeight.w700,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.colors, this.value);

  final RelicColors colors;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final path = octagon(size.center(Offset.zero), 33);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas.drawPath(path, line(c.goldPale, 1.6));
    final metric = path.computeMetrics().single;
    // Mulai dari sisi atas, searah jarum jam.
    final side = metric.length / 8;
    final from = side * 4.5;
    final to = from + metric.length * value;
    final part = metric.extractPath(from, to.clamp(0, metric.length));
    if (to > metric.length) {
      part.addPath(metric.extractPath(0, to - metric.length), Offset.zero);
    }
    canvas
      ..drawPath(part, line(c.glow, 8))
      ..drawPath(part, line(c.accent, 3));
  }

  @override
  bool shouldRepaint(_Ring old) => old.value != value || old.colors != colors;
}
