import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Kotak centang. Area sentuhnya 48 dp walau gambarnya kecil.
class RelicCheckbox extends StatelessWidget {
  const RelicCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.large = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Dibacakan oleh pembaca layar, misalnya nama tugasnya.
  final String label;

  /// Segi delapan yang lebih besar dan bersinar, khusus untuk panel Fokus.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      container: true,
      checked: value,
      enabled: onChanged != null,
      label: label,
      child: InkResponse(
        radius: 24,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: SizedBox.square(
          dimension: 48,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value ? 1 : 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            builder: (_, t, _) => CustomPaint(
              painter: large ? _OctagonPainter(c, t) : _CheckPainter(c, t),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.colors, this.t);

  final RelicColors colors;

  /// 0 belum dicentang, 1 sudah dicentang.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    const r = 11.0;
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;
    Color fade(Color color, double a) => color.withValues(alpha: color.a * a);

    canvas
      ..drawCircle(
        center,
        r,
        Paint()..color = Color.lerp(c.panel, c.accent, t)!,
      )
      ..drawCircle(center, r * .65, stroke(fade(c.goldPale, 1 - t), 1))
      ..drawCircle(center, r, stroke(Color.lerp(c.gold, c.accent, t)!, 1.4))
      ..drawCircle(center, r + 3, stroke(fade(c.accentSoft, t), 1));
    if (t == 0) return;

    _paintCheck(canvas, center, r, t, c.panel);
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t || old.colors != colors;
}

class _OctagonPainter extends CustomPainter {
  _OctagonPainter(this.colors, this.t);

  final RelicColors colors;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    final box = octagon(center, 13.5);
    canvas
      ..drawPath(octagon(center, 17), Paint()..color = c.glow)
      ..drawPath(box, Paint()..color = Color.lerp(c.panel, c.accent, t)!)
      ..drawPath(
        octagon(center, 8.5),
        stroke(c.goldPale.withValues(alpha: c.goldPale.a * (1 - t)), 1),
      )
      ..drawPath(box, stroke(c.gold, 1.7));
    if (t > 0) _paintCheck(canvas, center, 13.5, t, c.panel);
  }

  @override
  bool shouldRepaint(_OctagonPainter old) => old.t != t || old.colors != colors;
}

/// Centang yang seperti sedang ditulis, sejauh [t].
void _paintCheck(Canvas canvas, Offset center, double r, double t, Color c) {
  final check = Path()
    ..moveTo(center.dx - .45 * r, center.dy)
    ..relativeLineTo(.33 * r, .33 * r)
    ..relativeLineTo(.6 * r, -.7 * r);
  final metric = check.computeMetrics().single;
  canvas.drawPath(
    metric.extractPath(0, metric.length * t),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.2
      ..color = c,
  );
}
