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
    final icon = switch (questClass) {
      QuestClass.scholar => Icons.menu_book_outlined,
      QuestClass.monk => Icons.favorite_border,
      QuestClass.druid => Icons.eco_outlined,
      QuestClass.warrior => null, // Tidak ada pedang di ikon bawaan Flutter.
      null => Icons.label_outline,
    };
    return CustomPaint(
      painter: _BadgePainter(c),
      child: SizedBox.square(
        dimension: 42,
        child: icon == null
            ? CustomPaint(painter: _SwordPainter(c.accent))
            : Icon(icon, size: 20, color: c.accent),
      ),
    );
  }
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
      ..translate(size.width / 2 - 10, size.height / 2 - 10)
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
