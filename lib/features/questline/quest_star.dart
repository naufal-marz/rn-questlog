import 'package:flutter/material.dart';

import '../../core/theme/relic_colors.dart';

/// Bintang empat sudut seperti di logo.
Path starPath(Offset center, double r) {
  final path = Path()..moveTo(center.dx, center.dy - r);
  // Ujung berikutnya, dan titik kendali dekat pusat supaya sisinya
  // melengkung ke dalam.
  for (final (x, y, cx, cy) in const [
    (1, 0, 1, -1),
    (0, 1, 1, 1),
    (-1, 0, -1, 1),
    (0, -1, -1, -1),
  ]) {
    path.quadraticBezierTo(
      center.dx + cx * r * 0.2,
      center.dy + cy * r * 0.2,
      center.dx + x * r,
      center.dy + y * r,
    );
  }
  return path..close();
}

/// Milestone di HP: terisi berarti selesai, lebih besar dan bercahaya berarti
/// sedang dikerjakan, garis tepi saja berarti belum.
class QuestStar extends StatelessWidget {
  const QuestStar({super.key, required this.finished, required this.current});

  final bool finished;
  final bool current;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 36,
    child: CustomPaint(
      painter: _StarPainter(
        context.relic,
        finished: finished,
        current: current,
      ),
    ),
  );
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.colors, {required this.finished, required this.current});

  final RelicColors colors;
  final bool finished;
  final bool current;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    if (current) {
      final star = starPath(center, 16);
      canvas
        ..drawCircle(center, 17, Paint()..color = c.glow)
        ..drawCircle(center, 17, line(c.accentSoft, 1.2))
        ..drawPath(star, Paint()..color = c.accent)
        ..drawPath(star, line(c.gold, 1.4));
      return;
    }
    final star = starPath(center, 12);
    canvas.drawPath(star, Paint()..color = finished ? c.accent : c.panel);
    if (!finished) canvas.drawPath(star, line(c.gold, 1.5));
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.colors != colors ||
      old.finished != finished ||
      old.current != current;
}
