import 'package:flutter/material.dart';

/// Lama garis coret berjalan.
const strikeTime = Duration(milliseconds: 350);

/// Tulisan yang tercoret dari kiri ke kanan, baris demi baris, saat [struck]
/// menjadi `true`. Kalau dibatalkan, garisnya berjalan mundur.
class StrikeText extends StatelessWidget {
  const StrikeText(
    this.text, {
    super.key,
    required this.struck,
    required this.style,
    required this.struckColor,
    this.maxLines,
  });

  final String text;
  final bool struck;
  final TextStyle style;

  /// Warna tulisan dan garisnya setelah tercoret.
  final Color struckColor;

  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: struck ? 1 : 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : strikeTime,
      curve: Curves.easeInOut,
      builder: (context, t, _) {
        final painted = base.copyWith(
          color: Color.lerp(base.color, struckColor, t),
        );
        return SizedBox(
          width: double.infinity,
          child: CustomPaint(
            foregroundPainter: t == 0
                ? null
                : _StrikePainter(
                    span: TextSpan(
                      text: text,
                      style: MediaQuery.boldTextOf(context)
                          ? painted.copyWith(fontWeight: FontWeight.bold)
                          : painted,
                    ),
                    t: t,
                    direction: Directionality.of(context),
                    scaler: MediaQuery.textScalerOf(context),
                    maxLines: maxLines,
                  ),
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: painted,
            ),
          ),
        );
      },
    );
  }
}

class _StrikePainter extends CustomPainter {
  _StrikePainter({
    required this.span,
    required this.t,
    required this.direction,
    required this.scaler,
    required this.maxLines,
  });

  final TextSpan span;

  /// 0 belum tercoret, 1 tercoret semua.
  final double t;

  final TextDirection direction;
  final TextScaler scaler;
  final int? maxLines;

  @override
  void paint(Canvas canvas, Size size) {
    // Disusun sama persis dengan tulisannya, untuk tahu letak setiap baris.
    final text = TextPainter(
      text: span,
      textDirection: direction,
      textScaler: scaler,
      maxLines: maxLines,
      ellipsis: '\u2026',
    )..layout(maxWidth: size.width);
    final lines = text.computeLineMetrics();
    final fontSize = scaler.scale(span.style!.fontSize!);
    final line = Paint()
      ..color = span.style!.color!
      ..strokeWidth = fontSize * 0.085
      ..strokeCap = StrokeCap.round;

    var left = t * lines.fold(0.0, (sum, line) => sum + line.width);
    for (final metrics in lines) {
      if (left <= 0) break;
      final y = metrics.baseline - fontSize * 0.28;
      final length = left < metrics.width ? left : metrics.width;
      canvas.drawLine(
        Offset(metrics.left, y),
        Offset(metrics.left + length, y),
        line,
      );
      left -= metrics.width;
    }
    text.dispose();
  }

  @override
  bool shouldRepaint(_StrikePainter old) =>
      old.t != t ||
      old.span != span ||
      old.scaler != scaler ||
      old.maxLines != maxLines ||
      old.direction != direction;
}
