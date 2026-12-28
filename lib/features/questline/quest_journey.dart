import 'package:flutter/material.dart';

import 'dart:math' as math;

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import 'quest_medallion.dart';
import 'quest_star.dart';
import 'questline_icons.dart';
import 'questline_view.dart';

/// Garis perjalanan di atas Detail Questline: persen di kiri, hasil akhir di
/// kanan. Yang bertahap memuat milestone-nya di sepanjang garis. Ukurannya
/// mengikuti mockup w13, w13-2, 13, dan 13-2.
class QuestJourney extends StatelessWidget {
  const QuestJourney(this.view, {super.key, required this.wide, this.counts});

  final QuestlineView view;
  final bool wide;

  /// Hitungan selesai dan terlewat, di komputer sebaris dengan hasil akhirnya.
  final Widget? counts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final questline = view.questline;
    final staged = questline.isStaged;
    final goal = questline.goal ?? '';
    final strong = TextStyle(
      color: context.relic.text,
      fontSize: wide ? 16 : 13.5,
      fontWeight: FontWeight.w700,
    );
    Widget clamped(Widget child) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child);

    final milestones = [
      if (staged)
        for (final section in view.sections)
          if (section.section != null) section,
    ];
    final count = milestones.length;
    final current = view.current;
    final now = current == null ? -1 : milestones.indexOf(current);
    // Letak milestone di sepanjang garis, dari 0 sampai 1.
    double spot(int i) => !wide
        ? (i + 1) / (count + 1)
        : count == 1
        ? 0.5
        : 0.245 + i * 0.635 / (count - 1);

    // Sampai mana garisnya berwarna.
    final double reached;
    if (!staged) {
      reached = view.progress;
    } else if (now < 0) {
      reached = view.sections.isNotEmpty && current == null ? 1 : 0;
    } else if (!wide) {
      // Di HP garisnya sampai ke bintang yang sedang dikerjakan.
      reached = spot(now);
    } else {
      final section = milestones[now];
      final part = section.tasks.isEmpty
          ? 0.0
          : section.done / section.tasks.length;
      final before = now == 0 ? 0.0 : spot(now - 1);
      reached = before + part * (spot(now) - before);
    }

    final track = _Track(
      view,
      wide: wide,
      milestones: milestones,
      now: now,
      spot: spot,
      reached: reached,
    );

    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Semantics(
          container: true,
          label: [
            '${view.percent}%',
            l10n.questTasks(view.done, view.total),
            if (view.missed > 0) l10n.countMissed(view.missed),
            if (goal.isNotEmpty) l10n.goalLine(goal),
          ].join(', '),
          excludeSemantics: true,
          child: clamped(track),
        ),
        if (wide)
          Padding(
            // Hitungannya di bawah lingkaran persen.
            padding: EdgeInsets.only(top: counts == null ? 108 : 128),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: counts ?? const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(width: 16),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 148,
                    maxWidth: 240,
                  ),
                  child: ExcludeSemantics(
                    child: clamped(
                      Text(goal, textAlign: TextAlign.center, style: strong),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          )
        else
          ExcludeSemantics(
            child: clamped(
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 92, 8, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (staged)
                      Expanded(
                        child: Text(
                          l10n.questTasks(view.done, view.total),
                          style: strong,
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        goal,
                        textAlign: TextAlign.end,
                        style: strong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Garis, lingkaran persen, milestone, dan hasil akhirnya. Garis dan persennya
/// bergerak bersama saat kemajuannya berubah.
class _Track extends StatelessWidget {
  const _Track(
    this.view, {
    required this.wide,
    required this.milestones,
    required this.now,
    required this.spot,
    required this.reached,
  });

  final QuestlineView view;
  final bool wide;
  final List<SectionView> milestones;
  final int now;
  final double Function(int i) spot;
  final double reached;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final staged = view.questline.isStaged;
    final medallion = wide ? 124.0 : 78.0;
    final inset = wide ? 2.0 : 6.0;
    // Titik tengah lingkaran persen dan hasil akhir dari atas.
    final middle = wide ? 66.0 : 48.0;
    final goalMiddle = wide ? 53.0 : 42.0;
    final base = wide && !staged ? 72.0 : goalMiddle;
    final amplitude = wide ? (staged ? 13.0 : 10.0) : (staged ? 9.0 : 7.0);
    final goalRadius = wide ? 36.0 : 20.0;
    final goalInset = wide ? 60.0 : 34.0;

    return SizedBox(
      height: wide ? 126 : 88,
      child: LayoutBuilder(
        builder: (_, box) {
          final start = wide ? 112.0 : 80.0;
          final end = box.maxWidth - (wide ? 121 : 73);
          Offset at(double t) => Offset(
            start + (end - start) * t,
            base - amplitude * math.sin(t * math.pi * 3),
          );
          final step =
              (end - start) * (milestones.length < 2 ? 1 : spot(1) - spot(0));

          return TweenAnimationBuilder<Offset>(
            // Persen di dx, ujung garis di dy.
            tween: Tween(end: Offset(view.progress, reached)),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 800),
            curve: Curves.easeInOut,
            builder: (_, shown, _) => Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TrackPainter(
                      c,
                      at: at,
                      reached: shown.dy,
                      missed: view.missed > 0,
                      dot: !staged || (wide && now >= 0),
                      scale: wide ? 1 : 0.76,
                    ),
                  ),
                ),
                Positioned(
                  left: inset,
                  top: middle - medallion / 2,
                  child: QuestMedallion(
                    progress: shown.dx,
                    percent: shown.dx == view.progress
                        ? view.percent
                        : (shown.dx * 100).round(),
                    size: medallion,
                  ),
                ),
                Positioned(
                  left: box.maxWidth - goalInset - goalRadius * 1.62,
                  top: goalMiddle - goalRadius * 1.62,
                  child: _Goal(view.questline.icon, radius: goalRadius),
                ),
                for (final (i, section) in milestones.indexed) ...[
                  Positioned(
                    left: at(spot(i)).dx - 24,
                    top: at(spot(i)).dy - 24,
                    child: SizedBox.square(
                      dimension: 48,
                      child: Center(
                        child: wide
                            ? _NumberNode(
                                i + 1,
                                current: i == now,
                                finished: section.isFinished,
                              )
                            : DecoratedBox(
                                // Garisnya terputus di sekitar bintang.
                                decoration: BoxDecoration(
                                  color: c.background,
                                  shape: BoxShape.circle,
                                ),
                                child: QuestStar(
                                  finished: section.isFinished,
                                  current: i == now,
                                ),
                              ),
                      ),
                    ),
                  ),
                  if (wide || i == now)
                    Positioned(
                      left: at(spot(i)).dx - (wide ? step / 2 : 50),
                      width: wide ? step : 100,
                      top: wide ? null : at(spot(i)).dy + 21,
                      bottom: wide ? box.maxHeight - at(spot(i)).dy + 22 : null,
                      child: Text(
                        section.section!.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: i == now ? c.text : c.textSecondary,
                          fontSize: wide ? 14.5 : 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (wide && section.tasks.isNotEmpty)
                    Positioned(
                      left: at(spot(i)).dx - step / 2,
                      width: step,
                      top: at(spot(i)).dy + 22,
                      child: Text(
                        AppLocalizations.of(context)
                            .countOf(section.done, section.tasks.length),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary, fontSize: 13),
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter(
    this.colors, {
    required this.at,
    required this.reached,
    required this.missed,
    required this.dot,
    required this.scale,
  });

  final RelicColors colors;
  final Offset Function(double t) at;
  final double reached;
  final bool missed;
  final bool dot;

  /// Ukuran titik ujungnya, di HP lebih kecil.
  final double scale;

  /// Panjang ujung merah kalau ada yang terlewat.
  static const _missedPart = 0.11;

  Path _part(double from, double to) {
    final path = Path()..moveTo(at(from).dx, at(from).dy);
    const steps = 80;
    for (var i = 1; i <= steps; i++) {
      final point = at(from + (to - from) * i / steps);
      path.lineTo(point.dx, point.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    final all = _part(0, 1);
    canvas
      ..drawPath(all, line(c.background, 13))
      ..drawPath(all, line(c.goldPale, 2));
    if (missed) {
      canvas.drawPath(_part(1 - _missedPart, 1), line(c.missedText, 3));
    }
    final done = math.min(reached, missed ? 1 - _missedPart : 1.0);
    if (done <= 0) return;
    final path = _part(0, done);
    canvas
      ..drawPath(path, line(c.glow, 11))
      ..drawPath(path, line(c.accent, 3.2));
    if (dot && reached < 1) {
      final tip = at(done);
      canvas
        ..drawCircle(
          tip,
          13 * scale,
          Paint()..color = c.accentSoft.withValues(alpha: 0.55),
        )
        ..drawCircle(tip, 8.5 * scale, Paint()..color = c.panel)
        ..drawCircle(tip, 5.5 * scale, Paint()..color = c.accent);
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) => true;
}

/// Nomor milestone di garis versi komputer.
class _NumberNode extends StatelessWidget {
  const _NumberNode(
    this.number, {
    required this.current,
    required this.finished,
  });

  final int number;
  final bool current;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final radius = current ? 15.5 : 13.0;
    return CustomPaint(
      painter: _NodePainter(
        c,
        radius: radius,
        current: current,
        finished: finished,
      ),
      child: SizedBox.square(
        dimension: (radius + 8) * 2,
        child: Center(
          child: finished
              ? Icon(Icons.check, size: 16, color: c.panel)
              : Text(
                  '$number',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: current ? c.accent : c.textSecondary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}

class _NodePainter extends CustomPainter {
  _NodePainter(
    this.colors, {
    required this.radius,
    required this.current,
    required this.finished,
  });

  final RelicColors colors;
  final double radius;
  final bool current;
  final bool finished;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    // Garisnya terputus di sekitar nomor.
    canvas.drawCircle(center, radius + 8, Paint()..color = c.background);
    if (current) {
      canvas.drawPath(octagon(center, radius * 1.24), Paint()..color = c.glow);
    }
    final shape = octagon(center, radius);
    canvas
      ..drawPath(shape, Paint()..color = finished ? c.accent : c.panel)
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = current ? 1.9 : 1.5
          ..color = current || finished ? c.accent : c.gold,
      );
  }

  @override
  bool shouldRepaint(_NodePainter old) =>
      old.colors != colors ||
      old.radius != radius ||
      old.current != current ||
      old.finished != finished;
}

/// Hasil akhirnya: ikon questline di segi delapan yang bersinar.
class _Goal extends StatelessWidget {
  const _Goal(this.icon, {required this.radius});

  final String? icon;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _GoalPainter(c, radius),
      child: SizedBox.square(
        dimension: radius * 3.24,
        child: Center(
          child: QuestIcon(
            icon,
            size: radius * 1.02,
            color: c.accent,
            stroke: radius > 30 ? 1.6 : 1.4,
          ),
        ),
      ),
    );
  }
}

class _GoalPainter extends CustomPainter {
  _GoalPainter(this.colors, this.radius);

  final RelicColors colors;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final r = radius;
    canvas.drawCircle(center, r * 1.62, Paint()..color = c.background);
    final ray = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6
      ..color = c.headerGold;
    for (var i = 0; i < 16; i++) {
      // Sudut kanan atas dipakai dua bintang kecil.
      if (i == 14 || i == 15) continue;
      final angle = i * math.pi / 8;
      canvas.drawLine(
        center + Offset.fromDirection(angle, r * 1.24),
        center + Offset.fromDirection(angle, r * (i.isEven ? 1.5 : 1.36)),
        ray,
      );
    }
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(octagon(center, r * 1.13), Paint()..color = c.glow)
      ..drawPath(octagon(center, r), Paint()..color = c.panel)
      ..drawPath(octagon(center, r), line(c.gold, 2))
      ..drawPath(octagon(center, r * 0.86), line(c.goldPale, 1));
    final gold = Paint()..color = c.gold;
    canvas
      ..drawPath(starPath(center + Offset(r * 1.02, -r * 1.02), r * 0.34), gold)
      ..drawPath(
        starPath(center + Offset(r * 1.42, -r * 0.62), r * 0.17),
        gold,
      );
  }

  @override
  bool shouldRepaint(_GoalPainter old) =>
      old.colors != colors || old.radius != radius;
}
