import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/daily_quest.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import 'xp_motion.dart';
import 'xp_repository.dart';

/// Karakter besar: nama, class, bingkai level, Api semangat, Daily Quest, dan
/// XP-nya. Digambar selebar [_width], lalu mengecil kalau ruangnya kurang.
class CharacterView extends ConsumerWidget {
  const CharacterView({super.key});

  static const _width = 350.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final game = ref.watch(gameStateProvider);
    // Tempatnya tetap ada selama datanya belum terbaca.
    if (game == null) return const SizedBox.shrink();
    final profile = game.profile;
    final done = math.min(game.doneToday, dailyQuestGoal);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: HintAnchor(
        Hint.dailyQuest,
        enabled: game.doneToday > 0,
        child: SizedBox(
          width: _width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CharacterTitle(profile),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Fact(
                      icon: Icon(
                        Icons.local_fire_department_outlined,
                        size: 18,
                        color: game.streak > 0 ? c.danger : c.textSecondary,
                      ),
                      value: '${game.streak}',
                      label: l10n.streakDays,
                      lineOnRight: true,
                    ),
                  ),
                  LiveLevelEmblem(game, size: 146),
                  Expanded(
                    child: _Fact(
                      icon: ClassSymbol(
                        QuestClass.warrior,
                        size: 18,
                        color: c.goldTitle,
                      ),
                      value: '$done/$dailyQuestGoal',
                      label: l10n.dailyQuest,
                      lineOnRight: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LiveXp(
                game,
                builder: (_, current, needed) => Text(
                  l10n.xpOfNext(current, needed),
                  style: TextStyle(
                    color: c.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nama karakter dengan garis emas di kedua sisinya, lalu class-nya.
class CharacterTitle extends StatelessWidget {
  const CharacterTitle(this.profile, {super.key, this.scale = 1});

  final Profile profile;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Expanded(child: _NameLine(start: true)),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 270 * scale),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    profile.name,
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: c.goldTitle,
                      fontSize: 28 * scale,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            const Expanded(child: _NameLine(start: false)),
          ],
        ),
        const SizedBox(height: 4),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.glow,
            shape: cutCorners(8, color: c.accentSoft, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              classLabelOf(profile).toUpperCase(),
              style: TextStyle(
                fontFamily: titleFont,
                color: c.accent,
                fontSize: 14 * scale,
                letterSpacing: 1.6,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Nama class-nya, atau Novice kalau belum memilih.
String classLabelOf(Profile? profile) => profile?.questClass?.label ?? 'Novice';

/// Garis emas yang memudar ke tepi, dengan titik di dekat namanya.
class _NameLine extends StatelessWidget {
  const _NameLine({required this.start});

  final bool start;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final inner = start ? Alignment.centerRight : Alignment.centerLeft;
    // Bertumpuk, supaya titiknya tidak meluap kalau namanya memakai semua
    // lebarnya.
    return Stack(
      alignment: inner,
      children: [
        Container(
          height: 1.2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: inner,
              end: -inner,
              colors: [c.goldPale, c.goldPale.withValues(alpha: 0)],
            ),
          ),
        ),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(color: c.goldPale, shape: BoxShape.circle),
        ),
      ],
    );
  }
}

/// Angka di segi delapan kecil, disambung garis ke bingkai level.
class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.value,
    required this.label,
    required this.lineOnRight,
  });

  final Widget icon;
  final String value;
  final String label;
  final bool lineOnRight;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return MergeSemantics(
      child: CustomPaint(
        painter: _FactPainter(c, lineOnRight: lineOnRight),
        child: Column(
          children: [
            // Tengahnya sejajar dengan tengah bingkai level.
            const SizedBox(height: 73 - 33),
            SizedBox(
              height: 66,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  Text(
                    value,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: c.text,
                      fontSize: 22,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactPainter extends CustomPainter {
  _FactPainter(this.colors, {required this.lineOnRight});

  final RelicColors colors;
  final bool lineOnRight;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = Offset(size.width / 2, 73);
    final edge = Offset(lineOnRight ? size.width : 0, 73);
    final box = octagon(center, 35);
    canvas
      ..drawLine(
        center,
        edge,
        Paint()
          ..strokeWidth = 6
          ..color = c.glow,
      )
      ..drawLine(
        center,
        edge,
        Paint()
          ..strokeWidth = 2.4
          ..color = c.accent,
      )
      ..drawPath(octagon(center, 38), Paint()..color = c.glow)
      ..drawPath(box, Paint()..color = c.panel)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_FactPainter old) =>
      old.colors != colors || old.lineOnRight != lineOnRight;
}
