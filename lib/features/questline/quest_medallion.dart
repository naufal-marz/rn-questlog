import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';

/// Lingkaran persen: segi delapan berukir, dengan garis kemajuan yang berjalan
/// searah jarum jam.
class QuestMedallion extends StatelessWidget {
  const QuestMedallion({
    super.key,
    required this.progress,
    required this.percent,
    required this.size,
    this.caption,
  });

  final double progress;
  final int percent;
  final double size;

  /// Tulisan kecil di bawah angkanya.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _Painter(c, progress.clamp(0.0, 1.0)),
      child: SizedBox.square(
        dimension: size,
        child: Padding(
          padding: EdgeInsets.all(size * 0.29),
          // Ikut mengecil kalau huruf diperbesar.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$percent%',
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: c.text,
                    // Yang besar angkanya sedikit lebih kecil, seperti mockup.
                    fontSize:
                        size * (size > 100 || caption != null ? 0.182 : 0.2),
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (caption case final caption?)
                  Text(
                    caption,
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: size * 0.11,
                      height: 1.1,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter(this.colors, this.progress);

  final RelicColors colors;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas
      ..drawPath(octagon(center, r), Paint()..color = c.glow)
      ..drawPath(octagon(center, r * 0.94), Paint()..color = c.panel)
      ..drawPath(octagon(center, r * 0.94), line(c.gold, 1.8))
      ..drawPath(octagon(center, r * 0.885), line(c.gold, 0.8))
      ..drawPath(octagon(center, r * 0.725), line(c.gold, 0.8));

    // Ukiran segitiga di antara kedua garis emasnya.
    final relief = Paint()..color = c.goldPale;
    const perSide = 6;
    for (var side = 0; side < 8; side++) {
      // Berjalan sepanjang sisi lurusnya, supaya tidak menonjol keluar.
      Offset at(double radius, double t) => Offset.lerp(
        center + Offset.fromDirection(math.pi / 8 + side * math.pi / 4, radius),
        center +
            Offset.fromDirection(3 * math.pi / 8 + side * math.pi / 4, radius),
        t,
      )!;
      for (var i = 0; i < perSide; i++) {
        final (tip, base) = i.isEven
            ? (r * 0.76, r * 0.85)
            : (r * 0.85, r * 0.76);
        final t = (i + 0.5) / perSide;
        canvas.drawPath(
          Path()..addPolygon([
            at(tip, t),
            at(base, t - 0.55 / perSide),
            at(base, t + 0.55 / perSide),
          ], true),
          relief,
        );
      }
    }

    // Jalurnya mulai dari tengah sisi atas.
    final ring = r * 0.63;
    Offset corner(int i) =>
        center + Offset.fromDirection(-3 * math.pi / 8 + i * math.pi / 4, ring);
    final top = center + Offset(0, -ring * math.cos(math.pi / 8));
    final track = Path()..moveTo(top.dx, top.dy);
    for (var i = 0; i < 8; i++) {
      track.lineTo(corner(i).dx, corner(i).dy);
    }
    track.close();
    canvas.drawPath(track, line(c.goldPale, 1.6));
    if (progress > 0) {
      final metric = track.computeMetrics().first;
      final length = metric.length * progress;
      final done = metric.extractPath(0, length);
      final tip = metric.getTangentForOffset(length)!.position;
      canvas
        ..drawPath(done, line(c.glow, r * 0.12))
        ..drawPath(done, line(c.accent, r * 0.055))
        ..drawCircle(tip, r * 0.09, Paint()..color = c.glow)
        ..drawCircle(tip, r * 0.055, Paint()..color = c.accent);
    }

    canvas
      ..drawPath(octagon(center, r * 0.49), Paint()..color = c.glow)
      ..drawPath(octagon(center, r * 0.49), line(c.accentSoft, 1.2));
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.colors != colors || old.progress != progress;
}
