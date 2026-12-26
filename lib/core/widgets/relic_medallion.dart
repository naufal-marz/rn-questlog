import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Ikon di dalam segi delapan bergaris emas, untuk keadaan kosong dan gagal.
class RelicMedallion extends StatelessWidget {
  const RelicMedallion({
    super.key,
    required IconData this.icon,
    required this.size,
    this.color,
  }) : child = null;

  /// Untuk lambang yang tidak ada di ikon bawaan Flutter.
  const RelicMedallion.symbol(
    Widget this.child, {
    super.key,
    required this.size,
  }) : icon = null,
       color = null;

  final IconData? icon;
  final Widget? child;
  final double size;

  /// Warna ikon. Kalau kosong, emas.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _MedallionPainter(c),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child:
              child ??
              Icon(icon, size: size * 0.44, color: color ?? c.goldTitle),
        ),
      ),
    );
  }
}

class _MedallionPainter extends CustomPainter {
  _MedallionPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(octagon(center, r), Paint()..color = c.glow)
      ..drawPath(octagon(center, r * 0.88), Paint()..color = c.panel)
      ..drawPath(octagon(center, r * 0.88), line(c.gold, 1.6));
    if (r > 40) {
      canvas.drawPath(octagon(center, r * 0.78), line(c.goldPale, 1));
    }
  }

  @override
  bool shouldRepaint(_MedallionPainter old) => old.colors != colors;
}
