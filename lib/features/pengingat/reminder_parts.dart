import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';
import 'reminder_plan.dart';

String reminderName(ReminderKind kind, AppLocalizations l10n) => switch (kind) {
  ReminderKind.plan => l10n.reminderPlan,
  ReminderKind.quest => l10n.dailyQuest,
  ReminderKind.review => l10n.reviewWeek,
};

/// Jam seperti kebiasaan HP, 24 jam atau AM/PM.
String reminderClock(BuildContext context, ReminderTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: time.hour, minute: time.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Segi delapan kecil berisi lambang pengingatnya.
class ReminderIcon extends StatelessWidget {
  const ReminderIcon(this.kind, {super.key, this.radius = 17});

  final ReminderKind kind;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final size = radius * 1.05;
    return CustomPaint(
      painter: _IconFrame(c, radius),
      child: SizedBox.square(
        dimension: radius * 2 + 4,
        child: Center(
          child: switch (kind) {
            ReminderKind.plan => Icon(
              Icons.light_mode_outlined,
              size: size,
              color: c.accent,
            ),
            ReminderKind.quest => ClassSymbol(QuestClass.warrior, size: size),
            ReminderKind.review => Icon(
              Icons.calendar_today_outlined,
              size: size - 2,
              color: c.accent,
            ),
          },
        ),
      ),
    );
  }
}

class _IconFrame extends CustomPainter {
  _IconFrame(this.colors, this.radius);

  final RelicColors colors;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = octagon(size.center(Offset.zero), radius);
    canvas
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = colors.glow,
      )
      ..drawPath(path, Paint()..color = colors.panel)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = colors.gold,
      );
  }

  @override
  bool shouldRepaint(_IconFrame old) =>
      old.colors != colors || old.radius != radius;
}
