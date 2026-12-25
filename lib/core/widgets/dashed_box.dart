import 'package:flutter/material.dart';

import 'relic_shapes.dart';

/// Kotak bersudut potong dengan garis putus-putus: tempat yang belum terisi.
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.color,
    required this.child,
    this.fill = Colors.transparent,
    this.cut = 12,
    this.onTap,
  });

  final Color color;
  final Color fill;
  final double cut;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _DashPainter(color, cut),
    child: Material(
      color: fill,
      shape: cutCorners(cut),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    ),
  );
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color, this.cut);

  final Color color;
  final double cut;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color;
    final edge = cutCorners(cut).getOuterPath(Offset.zero & size);
    for (final metric in edge.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 9) {
        canvas.drawPath(metric.extractPath(at, at + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color || old.cut != cut;
}
