import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Segi delapan kecil berisi nomor atau ikon, misalnya nomor milestone.
class RelicBadge extends StatelessWidget {
  const RelicBadge.number(this.number, {super.key, this.lit = false})
    : icon = null,
      child = null;
  const RelicBadge.icon(this.icon, {super.key, this.lit = false})
    : number = null,
      child = null;

  /// Untuk lambang yang tidak ada di ikon bawaan Flutter.
  const RelicBadge.symbol(Widget this.child, {super.key})
    : number = null,
      icon = null,
      lit = false;

  final int? number;
  final IconData? icon;
  final Widget? child;

  /// Berwarna penuh, untuk yang sedang berjalan atau sudah selesai.
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _BadgePainter(c, lit: lit),
      child: SizedBox.square(
        dimension: 34,
        child: Center(
          child:
              child ??
              switch (icon) {
                final icon? => Icon(
                  icon,
                  size: 16,
                  color: lit ? c.panel : c.accent,
                ),
                null => Text(
                  '$number',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: bodyFont,
                    color: lit ? c.panel : c.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              },
        ),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.colors, {required this.lit});

  final RelicColors colors;
  final bool lit;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final box = octagon(center, 13.5);
    if (lit) canvas.drawPath(octagon(center, 16.5), Paint()..color = c.glow);
    canvas
      ..drawPath(box, Paint()..color = lit ? c.accent : c.panel)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_BadgePainter old) =>
      old.lit != lit || old.colors != colors;
}
