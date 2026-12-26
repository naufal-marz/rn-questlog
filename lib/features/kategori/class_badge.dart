import 'package:flutter/material.dart';

import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import 'category.dart';

/// Lambang sebuah class di dalam segi delapan bergaris emas.
class ClassBadge extends StatelessWidget {
  const ClassBadge(this.questClass, {super.key});

  final QuestClass? questClass;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _BadgePainter(c),
      child: SizedBox.square(
        dimension: 42,
        child: Center(
          child: questClass == null
              ? Icon(Icons.label_outline, size: 20, color: c.accent)
              : ClassSymbol(questClass),
        ),
      ),
    );
  }
}

/// Lambang class tanpa bingkai. Novice, yaitu tanpa class, berupa tunas.
class ClassSymbol extends StatelessWidget {
  const ClassSymbol(this.questClass, {super.key, this.size = 20, this.color});

  final QuestClass? questClass;
  final double size;

  /// Biru kalau kosong. Tunas selalu biru.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final icon = switch (questClass) {
      QuestClass.scholar => Icons.menu_book_outlined,
      QuestClass.monk => Icons.favorite_border,
      QuestClass.druid => Icons.eco_outlined,
      // Pedang dan tunas tidak ada di ikon bawaan Flutter.
      QuestClass.warrior || null => null,
    };
    final color = this.color ?? c.accent;
    if (icon != null) return Icon(icon, size: size, color: color);
    return CustomPaint(
      size: Size.square(size),
      painter: questClass == null ? _SproutPainter(c) : _SwordPainter(color),
    );
  }
}

/// Dua daun di atas batang pendek, digambar di kotak 30 x 30.
class _SproutPainter extends CustomPainter {
  _SproutPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final leaves = Path()
      ..moveTo(15, 20)
      ..cubicTo(6, 21, 1, 14, 0.5, 6.5)
      ..cubicTo(8, 6, 14.5, 10, 15, 20)
      ..moveTo(15, 20)
      ..cubicTo(15, 9, 21, 4, 29.5, 4)
      ..cubicTo(30, 13, 24.5, 19.5, 15, 20);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = colors.accent;
    canvas
      ..scale(size.width / 30)
      ..drawPath(leaves, Paint()..color = colors.accentSoft)
      ..drawPath(leaves, line)
      ..drawLine(const Offset(15, 20), const Offset(15, 27), line);
  }

  @override
  bool shouldRepaint(_SproutPainter old) => old.colors != colors;
}

class _BadgePainter extends CustomPainter {
  _BadgePainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final box = octagon(center, 18.5);
    canvas
      ..drawPath(octagon(center, 21.5), Paint()..color = c.glow)
      ..drawPath(box, Paint()..color = c.panel)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.colors != colors;
}

class _SwordPainter extends CustomPainter {
  _SwordPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas
      ..scale(size.width / 20)
      // Bilah, pelindung tangan, lalu gagangnya.
      ..drawPath(
        Path()
          ..moveTo(6, 11.5)
          ..lineTo(13.5, 4)
          ..lineTo(17.5, 2.5)
          ..lineTo(16, 6.5)
          ..lineTo(8.5, 14),
        line,
      )
      ..drawLine(const Offset(4, 10), const Offset(10, 16), line)
      ..drawLine(const Offset(6.7, 13.3), const Offset(3, 17), line);
  }

  @override
  bool shouldRepaint(_SwordPainter old) => old.color != color;
}
