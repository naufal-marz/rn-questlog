import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';
import 'xp_motion.dart';
import 'xp_repository.dart';

/// Bingkai level dengan empat angka di sekelilingnya, lalu XP-nya. Digambar di
/// bidang [_size], lalu dibesarkan atau dikecilkan menurut ruangnya.
class CharacterStats extends ConsumerWidget {
  const CharacterStats(this.game, {super.key});

  final GameState game;

  static const _size = Size(366, 196);
  static const _middle = Offset(183, 80);
  static const _emblem = 158.0;

  /// Tengah keempat angka: kiri atas, kiri bawah, kanan atas, kanan bawah.
  static const _places = [
    Offset(44, 36),
    Offset(44, 126),
    Offset(322, 36),
    Offset(322, 126),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final level = game.level;
    final facts = <({Widget icon, int value, String label})>[
      (
        icon: Icon(
          Icons.local_fire_department_outlined,
          size: 16,
          color: game.streak > 0 ? c.danger : c.textSecondary,
        ),
        value: game.streak,
        label: l10n.streakDays,
      ),
      (
        icon: ClassSymbol(QuestClass.warrior, size: 16, color: c.goldTitle),
        value: game.doneInAll,
        label: l10n.tasksDoneLabel,
      ),
      (
        icon: Icon(Icons.shield_outlined, size: 16, color: c.goldTitle),
        value: game.bestStreak,
        label: l10n.recordDays,
      ),
      (
        icon: Icon(Icons.arrow_upward, size: 16, color: c.goldTitle),
        value: level.needed - level.current,
        label: l10n.xpToLevel(level.level + 1),
      ),
    ];

    return FittedBox(
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: CustomPaint(
          painter: _LinesPainter(c),
          child: SizedBox.fromSize(
            size: _size,
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: _middle,
                    width: _emblem,
                    height: _emblem,
                  ),
                  child: LiveLevelEmblem(game, size: _emblem),
                ),
                for (final (i, fact) in facts.indexed)
                  Positioned(
                    left: _places[i].dx - 44,
                    top: _places[i].dy - 28,
                    width: 88,
                    // Yang terakhir, XP menuju level berikutnya, ikut bergerak.
                    child: i < facts.length - 1
                        ? _Fact(
                            icon: fact.icon,
                            value: '${fact.value}',
                            label: fact.label,
                          )
                        : LiveXp(
                            game,
                            builder: (level, current, needed) => _Fact(
                              icon: fact.icon,
                              value: '${needed - current}',
                              label: l10n.xpToLevel(level + 1),
                            ),
                          ),
                  ),
                Positioned(
                  left: 90,
                  right: 90,
                  bottom: 0,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: LiveXp(
                      game,
                      builder: (_, current, needed) => Text(
                        l10n.xpOfNext(current, needed),
                        style: TextStyle(
                          color: c.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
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

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value, required this.label});

  final Widget icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return MergeSemantics(
      child: Column(
        children: [
          SizedBox(
            width: 42,
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: c.text,
                      fontSize: 20,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 12.5,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Segi delapan tiap angka, dan garis yang menyambungnya ke bingkai level.
class _LinesPainter extends CustomPainter {
  _LinesPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    const middle = CharacterStats._middle;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;

    final lines = Path();
    for (final place in CharacterStats._places) {
      final side = place.dx < middle.dx ? -1.0 : 1.0;
      final edge = middle.dx + side * (CharacterStats._emblem / 2 - 2);
      lines
        ..moveTo(place.dx, place.dy)
        ..lineTo(edge + side * 22, place.dy)
        ..lineTo(edge + side * 7, middle.dy)
        ..lineTo(edge, middle.dy);
    }
    canvas
      ..drawPath(lines, line(c.glow, 6))
      ..drawPath(lines, line(c.accent, 2.2));
    for (final place in CharacterStats._places) {
      canvas
        ..drawPath(octagon(place, 33), Paint()..color = c.glow)
        ..drawPath(octagon(place, 30), Paint()..color = c.panel)
        ..drawPath(octagon(place, 30), line(c.gold, 1.5));
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) => old.colors != colors;
}
