import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';

/// Garis cahaya datar yang menunjukkan kemajuan, dari 0 sampai 1.
class RelicProgressLine extends StatelessWidget {
  const RelicProgressLine({super.key, required this.value, this.missed = 0});

  final double value;

  /// Bagian di ujung yang merah, untuk tugas yang terlewat.
  final double missed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(target * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: target),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        builder: (_, t, _) => CustomPaint(
          size: const Size(double.infinity, 14),
          painter: RelicLinePainter(c, t, missed: missed.clamp(0.0, 1 - t)),
        ),
      ),
    );
  }
}

/// Dipakai juga oleh garis di layar loading.
class RelicLinePainter extends CustomPainter {
  RelicLinePainter(this.colors, this.t, {this.missed = 0});

  final RelicColors colors;
  final double t;
  final double missed;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    // Titik di ujungnya tidak boleh keluar dari lebar yang tersedia.
    const pad = 6.5;
    final y = size.height / 2;
    final start = Offset(pad, y);
    final end = Offset(size.width - pad, y);
    Paint line(Color color, double width) => Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;

    canvas.drawLine(start, end, line(c.goldPale, 1.4));
    if (missed > 0) {
      final from = Offset.lerp(start, end, 1 - missed)!;
      canvas.drawLine(from, end, line(c.missedText, 2.4));
    }
    if (t <= 0) return;
    final tip = Offset.lerp(start, end, t)!;
    canvas
      ..drawLine(start, tip, line(c.glow, 7))
      ..drawLine(start, tip, line(c.accent, 2.4))
      ..drawCircle(tip, 6.5, Paint()..color = c.glow)
      ..drawCircle(tip, 3.4, Paint()..color = c.accent);
  }

  @override
  bool shouldRepaint(RelicLinePainter old) =>
      old.t != t || old.missed != missed || old.colors != colors;
}
