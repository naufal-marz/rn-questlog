import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/relic_colors.dart';
import '../relic_shapes.dart';

/// Tiga permata yang berputar sambil bergantian membesar dan mengecil. Dipakai
/// di area isi, tanpa tulisan.
class LoadingGems extends StatefulWidget {
  const LoadingGems({super.key});

  @override
  State<LoadingGems> createState() => _LoadingGemsState();
}

class _LoadingGemsState extends State<LoadingGems>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      child: RepaintBoundary(
        child: CustomPaint(
          size: const Size.square(76),
          painter: _GemPainter(
            context.relic,
            _turn,
            still: MediaQuery.disableAnimationsOf(context),
          ),
        ),
      ),
    );
  }
}

class _GemPainter extends CustomPainter {
  _GemPainter(this.colors, this.turn, {required this.still})
    : super(repaint: turn);

  final RelicColors colors;
  final Animation<double> turn;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    for (final (i, color) in [c.accent, c.accentSoft, c.gold].indexed) {
      final angle = 2 * math.pi * (turn.value + i / 3) - math.pi / 2;
      final wave = math.sin(2 * math.pi * (2 * turn.value + i / 3));
      final scale = still ? 0.95 : 0.65 + 0.65 * (0.5 + 0.5 * wave);
      final at = center + Offset.fromDirection(angle, 21.6);
      final gem = octagon(at, 8 * scale);
      canvas
        ..drawPath(octagon(at, 10.9 * scale), Paint()..color = c.glow)
        ..drawPath(gem, Paint()..color = color)
        ..drawPath(
          gem,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1 * scale
            ..color = c.panel,
        );
    }
  }

  @override
  bool shouldRepaint(_GemPainter old) =>
      old.colors != colors || old.still != still;
}
