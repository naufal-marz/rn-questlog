import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// "Sedang memuat" dengan tiga titik yang naik bergantian. Dipakai di dalam
/// tombol, dan warnanya mengikuti tulisan tombol itu.
class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late final _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _cycle.stop();
    } else if (!_cycle.isAnimating) {
      _cycle.repeat();
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(AppLocalizations.of(context).loadingButton)),
        const SizedBox(width: 4),
        CustomPaint(
          size: const Size(18, 14),
          painter: _DotPainter(
            _cycle,
            DefaultTextStyle.of(context).style.color!,
            still: MediaQuery.disableAnimationsOf(context),
          ),
        ),
      ],
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.cycle, this.color, {required this.still})
    : super(repaint: cycle);

  final Animation<double> cycle;
  final Color color;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      final t = (cycle.value - i * 0.16) % 1;
      final up = !still && t < 0.45 ? math.sin(math.pi * t / 0.45) : 0.0;
      canvas.drawCircle(
        Offset(2 + i * 7, size.height / 2 + 2 - 4.5 * up),
        1.9,
        Paint()..color = color.withValues(alpha: 0.55 + 0.45 * up),
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.color != color || old.still != still;
}
