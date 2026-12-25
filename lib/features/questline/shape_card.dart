import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import 'questline.dart';
import 'questline_labels.dart';

/// Kartu pilihan bentuk questline, dengan gambar kecil susunannya.
class ShapeCard extends StatelessWidget {
  const ShapeCard(
    this.shape, {
    super.key,
    required this.selected,
    required this.onTap,
  });

  final QuestShape shape;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.glow : c.panel,
        shape: cutCorners(
          12,
          color: selected ? c.accent : c.goldPale,
          width: selected ? 1.8 : 1.2,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: CustomPaint(
                    size: const Size(double.infinity, 58),
                    painter: _ShapePainter(c, shape, selected: selected),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  shape.label(l10n),
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  shape == QuestShape.staged
                      ? l10n.shapeStagedInfo
                      : l10n.shapeListInfo,
                  style: TextStyle(
                    color: c.textSecondary,
                    fontSize: 13.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.colors, this.shape, {required this.selected});

  final RelicColors colors;
  final QuestShape shape;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;

    if (shape == QuestShape.staged) {
      final y = size.height / 2 + 2;
      Offset at(int number) => Offset(13 + 38.0 * (number - 1), y);
      canvas
        ..drawLine(at(1), at(3), line(c.goldPale, 2.6))
        ..drawLine(at(1), at(2), line(c.accent, 2.2));
      for (var n = 1; n <= 3; n++) {
        final box = octagon(at(n), 13);
        canvas
          ..drawPath(box, Paint()..color = n == 1 ? c.accent : c.panel)
          ..drawPath(box, line(c.gold, 1.3));
        final text = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: '$n',
            style: TextStyle(
              fontFamily: bodyFont,
              color: n == 1 ? c.panel : c.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        )..layout();
        text.paint(canvas, at(n) - Offset(text.width / 2, text.height / 2));
        text.dispose();
      }
    } else {
      for (final (i, width) in const [74.0, 58.0, 68.0].indexed) {
        final center = Offset(9, 9 + 21.0 * i);
        final done = i < 2;
        canvas
          ..drawCircle(center, 7, Paint()..color = done ? c.accent : c.panel)
          ..drawCircle(center, 7, line(done ? c.accentSoft : c.gold, 1.2))
          ..drawLine(
            center + const Offset(17, 0),
            center + Offset(17 + width, 0),
            line(c.goldPale, 3),
          );
        if (done) {
          canvas.drawPath(
            Path()
              ..moveTo(center.dx - 3, center.dy)
              ..relativeLineTo(2.2, 2.2)
              ..relativeLineTo(4, -4.6),
            line(c.panel, 1.6),
          );
        }
      }
    }
    if (!selected) return;
    // Tanda terpilih di sudut kanan atas.
    final center = Offset(size.width - 4, 4);
    canvas
      ..drawPath(octagon(center, 11), Paint()..color = c.accent)
      ..drawPath(octagon(center, 11), line(c.gold, 1.2))
      ..drawPath(
        Path()
          ..moveTo(center.dx - 4, center.dy)
          ..relativeLineTo(3, 3)
          ..relativeLineTo(5.4, -6.2),
        line(c.panel, 1.8),
      );
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.selected != selected || old.shape != shape || old.colors != colors;
}
