import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';

/// Kotak centang bundar. Area sentuhnya 48 dp walau gambarnya kecil.
class RelicCheckbox extends StatelessWidget {
  const RelicCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Dibacakan oleh pembaca layar, misalnya nama tugasnya.
  final String label;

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
            builder: (_, t, _) => CustomPaint(painter: _CheckPainter(c, t)),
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

    final check = Path()
      ..moveTo(center.dx - .45 * r, center.dy)
      ..relativeLineTo(.33 * r, .33 * r)
      ..relativeLineTo(.6 * r, -.7 * r);
    // Centangnya seperti sedang ditulis.
    final metric = check.computeMetrics().single;
    canvas.drawPath(
      metric.extractPath(0, metric.length * t),
      stroke(c.panel, 2.2),
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t || old.colors != colors;
}
