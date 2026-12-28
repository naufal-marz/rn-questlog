import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';
import 'intro_motion.dart';
import 'picture_parts.dart';

/// Gambar 24-4: medali level, empat angka di sekelilingnya, dan garis XP.
class LevelPicture extends StatelessWidget {
  const LevelPicture({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    const center = Offset(171, 124);
    final stats = [
      (const Offset(48, 62), null, '+25', 'XP', c.goldTitle),
      (
        const Offset(294, 62),
        Icons.local_fire_department_outlined,
        '5',
        l10n.introFlameDays,
        c.flame,
      ),
      (
        const Offset(48, 186),
        Icons.menu_book_outlined,
        '4',
        l10n.introTraining,
        c.goldTitle,
      ),
      (
        const Offset(294, 186),
        Icons.shield_outlined,
        '12',
        l10n.introRecordDays,
        c.goldTitle,
      ),
    ];

    return PictureCanvas(
      height: 340,
      children: [
        const PictureFrame(),
        Positioned.fill(
          child: Drawn(
            start: 0.4,
            builder: (context, value) => CustomPaint(
              painter: WirePainter(
                const [
                  [Offset(72, 62), Offset(82, 62), Offset(92, 92)],
                  [Offset(270, 62), Offset(260, 62), Offset(250, 92)],
                  [Offset(72, 186), Offset(82, 186), Offset(92, 156)],
                  [Offset(270, 186), Offset(260, 186), Offset(250, 156)],
                ],
                color: c.accent,
                glow: c.glow,
                value: value,
              ),
            ),
          ),
        ),
        Positioned(
          left: center.dx - 92,
          top: center.dy - 92,
          child: Piece(
            0,
            pop: true,
            child: Drawn(
              start: 0.3,
              length: 0.7,
              builder: (context, value) => CustomPaint(
                size: const Size.square(184),
                painter: _Medal(c, value),
              ),
            ),
          ),
        ),
        pictureText(
          '4',
          y: 135,
          left: center.dx - 40,
          width: 80,
          align: TextAlign.center,
          size: 36,
          color: c.text,
          weight: FontWeight.w700,
          title: true,
        ),
        pictureText(
          'LEVEL',
          y: 155,
          left: center.dx - 40,
          width: 80,
          align: TextAlign.center,
          size: 10,
          color: c.textSecondary,
          weight: FontWeight.w700,
          spacing: 1.4,
        ),
        for (final (i, stat) in stats.indexed) ...[
          Positioned(
            left: stat.$1.dx - 27,
            top: stat.$1.dy - 27,
            width: 54,
            height: 54,
            child: Piece(
              2 + i,
              pop: true,
              child: CustomPaint(
                painter: _Badge(c),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (stat.$2 case final icon?)
                      Icon(icon, size: 15, color: stat.$5)
                    else
                      // Pedang, lambang XP di aplikasi.
                      ClassSymbol(QuestClass.warrior, size: 15, color: stat.$5),
                    Text(
                      stat.$3,
                      style: TextStyle(
                        fontFamily: titleFont,
                        fontSize: 17,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          pictureText(
            stat.$4,
            y: stat.$1.dy + 39,
            left: stat.$1.dx - 40,
            width: 80,
            align: TextAlign.center,
            size: 13,
            color: c.textSecondary,
            weight: FontWeight.w700,
          ),
        ],
        Positioned(
          left: 104,
          top: 209,
          width: 134,
          height: 34,
          child: Piece(
            7,
            pop: true,
            child: CutBox(
              cut: 10,
              fill: c.button,
              line: c.gold,
              width: 1.4,
              glow: c.glow,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _tagText('Level 4', c.onButton),
                      const SizedBox(width: 10),
                      Icon(Icons.arrow_forward, size: 17, color: c.onButton),
                      const SizedBox(width: 10),
                      _tagText('5', c.onButton),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        pictureText(
          'Novice',
          y: 276,
          left: 24,
          width: 120,
          size: 17,
          color: c.goldTitle,
          weight: FontWeight.w700,
          title: true,
        ),
        pictureText(
          '380 / 400 XP',
          y: 276,
          right: 24,
          width: 140,
          align: TextAlign.right,
          size: 15,
          color: c.text,
          weight: FontWeight.w700,
        ),
        Positioned(
          left: 22,
          top: 296,
          width: 298,
          height: 14,
          child: Drawn(
            start: 0.7,
            length: 0.8,
            builder: (context, value) =>
                CustomPaint(painter: _Bar(c, 0.95 * value)),
          ),
        ),
      ],
    );
  }

  static Widget _tagText(String text, Color color) => Text(
    text,
    style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w700),
  );
}

Paint _line(Color color, double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = width
  ..color = color;

class _Medal extends CustomPainter {
  _Medal(this.colors, this.value);

  final RelicColors colors;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    canvas
      ..drawPath(octagon(center, 94), Paint()..color = c.glow)
      ..drawPath(octagon(center, 89), Paint()..color = c.panel)
      ..drawPath(octagon(center, 89), _line(c.gold, 1.6))
      ..drawPath(octagon(center, 83), _line(c.gold, 0.8))
      ..drawPath(octagon(center, 69), _line(c.gold, 0.8));
    // Ukiran segitiga di antara dua garis.
    final ring = octagon(center, 76).computeMetrics().single;
    const count = 40;
    final triangle = Paint()..color = c.goldPale;
    for (var i = 0; i < count; i++) {
      final at = ring.getTangentForOffset(ring.length * i / count)!;
      final angle = math.atan2(at.vector.dy, at.vector.dx);
      canvas
        ..save()
        ..translate(at.position.dx, at.position.dy)
        ..rotate(angle + (i.isEven ? 0 : math.pi))
        ..drawPath(
          Path()
            ..moveTo(-4, 3.5)
            ..lineTo(4, 3.5)
            ..lineTo(0, -3.5)
            ..close(),
          triangle,
        )
        ..restore();
    }
    final xp = octagon(center, 59).computeMetrics().single;
    final from = xp.length / 8 * 5.5;
    final to = from + xp.length * 0.95 * value;
    final part = xp.extractPath(from, math.min(to, xp.length));
    if (to > xp.length) {
      part.addPath(xp.extractPath(0, to - xp.length), Offset.zero);
    }
    canvas
      ..drawPath(octagon(center, 59), _line(c.goldPale, 1.4))
      ..drawPath(part, _line(c.glow, 8))
      ..drawPath(part, _line(c.accent, 2.6))
      ..drawPath(octagon(center, 47), Paint()..color = c.glow)
      ..drawPath(octagon(center, 47), _line(c.accentSoft, 1.4));
    if (value > 0) {
      final dot = xp.getTangentForOffset(to % xp.length)!.position;
      canvas
        ..drawCircle(dot, 7, Paint()..color = c.glow)
        ..drawCircle(dot, 4, Paint()..color = c.accent);
    }
    // Lambang tunas class Novice.
    final stem = center.translate(0, -18);
    Path leaf(double side) => Path()
      ..moveTo(stem.dx, stem.dy)
      ..quadraticBezierTo(
        stem.dx + 4 * side,
        stem.dy - 17,
        stem.dx + 19 * side,
        stem.dy - 15,
      )
      ..quadraticBezierTo(stem.dx + 16 * side, stem.dy + 1, stem.dx, stem.dy);
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawPath(leaf(side), Paint()..color = c.accentSoft)
        ..drawPath(leaf(side), _line(c.accent, 1.6));
    }
    canvas.drawLine(stem, stem.translate(0, 7), _line(c.accent, 2));
  }

  @override
  bool shouldRepaint(_Medal old) => old.value != value || old.colors != colors;
}

class _Badge extends CustomPainter {
  _Badge(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    canvas
      ..drawPath(octagon(center, 30), Paint()..color = c.glow)
      ..drawPath(octagon(center, 26.5), Paint()..color = c.panel)
      ..drawPath(octagon(center, 26.5), _line(c.gold, 1.4));
  }

  @override
  bool shouldRepaint(_Badge old) => old.colors != colors;
}

class _Bar extends CustomPainter {
  _Bar(this.colors, this.value);

  final RelicColors colors;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), _line(c.goldPale, 2));
    if (value <= 0) return;
    final end = Offset(size.width * value, y);
    canvas
      ..drawLine(Offset(0, y), end, _line(c.glow, 9))
      ..drawLine(Offset(0, y), end, _line(c.accent, 3))
      ..drawCircle(end, 7, Paint()..color = c.glow)
      ..drawCircle(end, 4, Paint()..color = c.accent);
  }

  @override
  bool shouldRepaint(_Bar old) => old.value != value || old.colors != colors;
}
