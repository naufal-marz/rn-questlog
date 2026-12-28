import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Panel yang menonjol tetapi tidak sekuat Fokus di Hari Ini: isi biru pucat
/// dan bingkai emas ganda, dengan judul di dalamnya.
class FocusBox extends StatelessWidget {
  const FocusBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(4),
    child: CustomPaint(
      painter: _FocusBoxPainter(context.relic),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _FocusBoxPainter extends CustomPainter {
  _FocusBoxPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final frame = Offset.zero & size;
    Path box(Rect rect, double cut) => cutCorners(cut).getOuterPath(rect);
    Paint line(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = c.gold;
    canvas
      ..drawPath(box(frame.inflate(4), 17), Paint()..color = c.glow)
      ..drawPath(
        box(frame, 14),
        Paint()..color = Color.lerp(c.panel, c.glow, 0.5)!,
      )
      ..drawPath(box(frame, 14), line(1.8))
      ..drawPath(box(frame.deflate(4.5), 11), line(0.8));
  }

  @override
  bool shouldRepaint(_FocusBoxPainter old) => old.colors != colors;
}
