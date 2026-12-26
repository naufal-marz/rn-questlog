import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/daily_quest.dart';

/// Daily Quest hari ini: satu segi delapan untuk tiap tugas yang perlu
/// diselesaikan.
class DailyQuestPanel extends StatelessWidget {
  const DailyQuestPanel({super.key, required this.done, this.gap = 8});

  /// Tugas yang selesai hari ini. Boleh lebih dari tujuannya.
  final int done;

  /// Jarak di atas dan di bawah garisnya.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final count = math.min(done, dailyQuestGoal);
    return RelicPanel(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RelicSectionTitle(
            l10n.dailyQuest,
            info: l10n.habitsCount(count, dailyQuestGoal),
          ),
          SizedBox(height: gap),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ExcludeSemantics(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: count.toDouble()),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  builder: (_, t, _) => CustomPaint(
                    size: const Size(double.infinity, 36),
                    painter: _QuestPainter(c, t),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: gap - 2),
          Text(
            count < dailyQuestGoal
                ? l10n.questsLeft(dailyQuestGoal - count)
                : l10n.questsMet,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}

class _QuestPainter extends CustomPainter {
  _QuestPainter(this.colors, this.done);

  final RelicColors colors;

  /// Banyaknya yang sudah selesai. Pecahannya untuk animasi.
  final double done;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final y = size.height / 2;
    final step = (size.width - 44) / (dailyQuestGoal - 1);
    Offset at(double index) => Offset(22 + step * index, y);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;

    canvas.drawLine(at(0), at(dailyQuestGoal - 1), stroke(c.goldPale, 3));
    if (done > 1) {
      canvas
        ..drawLine(at(0), at(done - 1), stroke(c.glow, 7))
        ..drawLine(at(0), at(done - 1), stroke(c.accent, 2.6));
    }
    for (var i = 0; i < dailyQuestGoal; i++) {
      final center = at(i.toDouble());
      final lit = (done - i).clamp(0.0, 1.0);
      final box = octagon(center, 12.5);
      canvas
        ..drawPath(
          octagon(center, 16),
          Paint()..color = Color.lerp(c.panel, c.glow, lit)!,
        )
        ..drawPath(box, Paint()..color = Color.lerp(c.panel, c.accent, lit)!)
        ..drawPath(box, stroke(c.gold, 1.5));
      if (lit < 1) continue;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - 5, y)
          ..relativeLineTo(3.7, 3.7)
          ..relativeLineTo(6.6, -7.8),
        stroke(c.panel, 2.1),
      );
    }
  }

  @override
  bool shouldRepaint(_QuestPainter old) =>
      old.done != done || old.colors != colors;
}
