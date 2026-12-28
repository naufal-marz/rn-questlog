import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';

/// Bingkai level: segi delapan emas bercorak segitiga, garis XP yang mengikuti
/// sisinya, lalu lambang class dan angka level di tengah.
class LevelEmblem extends StatelessWidget {
  const LevelEmblem({
    super.key,
    required this.level,
    required this.fraction,
    this.questClass,
    this.size = 185,
    this.showWord = true,
  });

  final int level;

  /// Kemajuan menuju level berikutnya, 0 sampai 1.
  final double fraction;

  /// Kosong berarti Novice.
  final QuestClass? questClass;
  final double size;

  /// Tulisan "LEVEL" di bawah angkanya. Disembunyikan kalau emblemnya kecil.
  final bool showWord;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final scale = size / 185;
    final word = AppLocalizations.of(context).levelWord;
    return Semantics(
      label: '$word $level',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _EmblemPainter(c, fraction.clamp(0.0, 1.0)),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: SizedBox(
              width: 74 * scale,
              height: 80 * scale,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClassSymbol(questClass, size: 30 * scale),
                    Text(
                      '$level',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: titleFont,
                        color: c.text,
                        fontSize: 40 * scale,
                        height: 0.9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (showWord)
                      Text(
                        word.toUpperCase(),
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 10.5 * scale,
                          height: 1.1,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmblemPainter extends CustomPainter {
  _EmblemPainter(this.colors, this.fraction);

  final RelicColors colors;
  final double fraction;

  /// Dari jarak ke sisi menjadi jarak ke sudut.
  static final _toCorner = 1 / math.cos(math.pi / 8);

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final s = size.width / 185;
    final center = size.center(Offset.zero);
    Path ring(double side) => octagon(center, side * s * _toCorner);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width * s
      ..color = color;

    canvas
      ..drawPath(ring(92.5), Paint()..color = c.glow)
      ..drawPath(ring(86.5), Paint()..color = c.panel)
      ..drawPath(ring(86.5), line(c.gold, 2.2))
      ..drawPath(ring(81), line(c.gold, 0.9))
      ..drawPath(ring(66), line(c.gold, 0.9));

    // Corak segitiga berselang-seling di tiap sisi.
    final relief = Paint()..color = c.goldPale;
    for (var side = 0; side < 8; side++) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(side * math.pi / 4)
        ..scale(s);
      for (var i = -3; i <= 3; i++) {
        final out = i.isEven;
        canvas.drawPath(
          Path()
            ..moveTo(i * 8.4 - 3.6, out ? -70 : -77)
            ..relativeLineTo(7.2, 0)
            ..relativeLineTo(-3.6, out ? -7 : 7)
            ..close(),
          relief,
        );
      }
      canvas.restore();
    }

    // Garis XP, mulai dari tengah atas dan searah jarum jam.
    final corner = 57 * s * _toCorner;
    final track = Path()..moveTo(center.dx, center.dy - 57 * s);
    for (var i = 0; i < 8; i++) {
      final point =
          center +
          Offset.fromDirection(-3 * math.pi / 8 + i * math.pi / 4, corner);
      track.lineTo(point.dx, point.dy);
    }
    track.close();
    canvas.drawPath(track, line(c.goldPale, 1.4));
    if (fraction > 0) {
      final metric = track.computeMetrics().first;
      final reached = metric.length * fraction;
      final part = metric.extractPath(0, reached);
      final tip = metric.getTangentForOffset(reached)!.position;
      canvas
        ..drawPath(part, line(c.glow, 6.5))
        ..drawPath(part, line(c.accent, 2.4))
        ..drawCircle(tip, 6.3 * s, Paint()..color = c.glow)
        ..drawCircle(tip, 3.3 * s, Paint()..color = c.accent);
    }

    canvas
      ..drawPath(ring(46), Paint()..color = c.glow)
      ..drawPath(ring(46), line(c.accentSoft, 1.1));
  }

  @override
  bool shouldRepaint(_EmblemPainter old) =>
      old.fraction != fraction || old.colors != colors;
}
