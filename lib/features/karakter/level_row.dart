import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/phone_design.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/daily_quest.dart';
import '../../game/level.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import 'xp_motion.dart';
import 'xp_repository.dart';

/// Baris ringkas di atas Hari Ini: Api semangat, level dan class dengan garis
/// XP, lalu Daily Quest. Warnanya lembut supaya tugasnya lebih menonjol.
///
/// Di HP memudar saat layarnya mulai digulir. Di komputer digantikan karakter
/// besar di kolom kanan.
class LevelRow extends ConsumerWidget {
  const LevelRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final game = ref.watch(gameStateProvider);
    final streak = game?.streak ?? 0;
    final level = game?.level.level ?? 1;
    final done = math.min(game?.doneToday ?? 0, dailyQuestGoal);

    final row = MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Builder(
        builder: (context) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 300 * scale),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    flex: 5,
                    child: _Fact(
                      icon: Icon(
                        Icons.local_fire_department_outlined,
                        size: 19,
                        color: streak > 0 ? c.flame : c.textSecondary,
                      ),
                      value: '$streak',
                      label: l10n.streakDays,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 9,
                    child: MergeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _LevelBadge(level: level, label: l10n.levelWord),
                          const SizedBox(width: 9),
                          Flexible(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 86 * scale),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      game?.profile.questClass?.label ??
                                          'Novice',
                                      style: TextStyle(
                                        fontFamily: titleFont,
                                        color: c.softGold,
                                        fontSize: 15.5,
                                        height: 1.2,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  game == null
                                      ? const SizedBox(height: 10)
                                      : _SoftLine(game.level),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _Fact(value: '$done/$dailyQuestGoal', label: l10n.dailyQuest),
                ],
              ),
            ),
          );
        },
      ),
    );

    final body = Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      child: AnimatedOpacity(
        // Tempatnya tetap ada selama datanya belum terbaca.
        opacity: game == null ? 0 : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        child: HintAnchor(
          Hint.dailyQuest,
          enabled: (game?.doneToday ?? 0) > 0,
          child: row,
        ),
      ),
    );
    if (!phoneDesign) return body;
    final position = Scrollable.of(context).position;
    return ListenableBuilder(
      listenable: position,
      builder: (_, child) => Opacity(
        opacity: position.hasPixels
            ? 1 - (position.pixels / 60).clamp(0.0, 1.0)
            : 1,
        child: child,
      ),
      child: body,
    );
  }
}

/// Angka dengan keterangan di bawahnya.
class _Fact extends StatelessWidget {
  const _Fact({this.icon, required this.value, required this.label});

  final Widget? icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return MergeSemantics(
      // Mengecil kalau tidak muat, supaya tetap satu baris.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon case final icon?) ...[icon, const SizedBox(width: 4)],
                Text(
                  value,
                  style: TextStyle(
                    color: c.softNumber,
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              label,
              style: TextStyle(
                color: c.textSecondary,
                fontSize: 12.5,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.level, required this.label});

  final int level;

  /// Untuk pembaca layar.
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _BadgePainter(c),
      child: SizedBox.square(
        dimension: 40,
        child: Center(
          child: Text(
            '$level',
            semanticsLabel: '$label $level',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: titleFont,
              color: c.softNumber,
              // Level tiga angka tetap muat.
              fontSize: level < 100 ? 17 : 13,
              height: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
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
    final box = octagon(center, 18.4);
    canvas
      ..drawPath(
        octagon(center, 21.6),
        Paint()..color = c.glow.withValues(alpha: 0.6),
      )
      ..drawPath(box, Paint()..color = c.panel)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = c.softRing,
      );
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.colors != colors;
}

/// Garis XP yang lebih tipis dan pudar daripada garis kemajuan biasa.
class _SoftLine extends StatelessWidget {
  const _SoftLine(this.level);

  final LevelProgress level;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(level.fraction * 100).round()}%',
    child: XpMotion(
      level: level,
      builder: (_, fraction) => CustomPaint(
        size: const Size(double.infinity, 10),
        painter: _SoftLinePainter(context.relic, fraction),
      ),
    ),
  );
}

class _SoftLinePainter extends CustomPainter {
  _SoftLinePainter(this.colors, this.t);

  final RelicColors colors;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final y = size.height / 2;
    final start = Offset(1, y);
    final end = Offset(size.width - 4, y);
    Paint line(Color color, double width) => Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;

    canvas.drawLine(start, end, line(c.goldPale, 1.2));
    if (t <= 0) return;
    final tip = Offset.lerp(start, end, t)!;
    final glow = c.glow.withValues(alpha: 0.4);
    canvas
      ..drawLine(start, tip, line(glow, 4.5))
      ..drawCircle(tip, 4.6, Paint()..color = glow)
      ..drawLine(start, tip, line(c.accent.withValues(alpha: 0.55), 2))
      ..drawCircle(tip, 2.8, Paint()..color = c.panel)
      ..drawCircle(tip, 2.8, Paint()..color = c.accent.withValues(alpha: 0.6));
  }

  @override
  bool shouldRepaint(_SoftLinePainter old) =>
      old.t != t || old.colors != colors;
}
