import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import 'intro_motion.dart';
import 'picture_parts.dart';

/// Gambar 24-5: web dan Android tersinkron, data tiap akun terpisah.
class SyncPicture extends StatelessWidget {
  const SyncPicture({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return PictureCanvas(
      height: 340,
      children: [
        const PictureFrame(),
        const Positioned(
          left: 20,
          top: 22,
          width: 206,
          height: 140,
          child: Piece(
            0,
            from: Offset(-34, 0),
            child: _Window(
              name: 'Web',
              bar: 26,
              dots: true,
              rows: [(46.0, 122.0), (71.0, 108.0), (96.0, 122.0)],
              tick: 24,
            ),
          ),
        ),
        const Positioned(
          left: 238,
          top: 22,
          width: 82,
          height: 146,
          child: Piece(
            1,
            from: Offset(34, 0),
            child: _Window(
              name: 'Android',
              bar: 22,
              rows: [(48.0, 36.0), (69.0, 22.0), (90.0, 36.0)],
              tick: 18,
            ),
          ),
        ),
        Positioned(
          left: 208,
          top: 134,
          child: Piece(
            4,
            pop: true,
            child: Drawn(
              start: 0.55,
              length: 0.7,
              builder: (context, turn) => CustomPaint(
                size: const Size.square(44),
                painter: _SyncBadge(c),
                child: SizedBox.square(
                  dimension: 44,
                  child: Transform.rotate(
                    angle: (turn - 1) * 200 * math.pi / 180,
                    child: Icon(Icons.sync, color: c.onButton, size: 24),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 24,
          top: 191,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accent,
              boxShadow: [BoxShadow(color: c.glow, spreadRadius: 4)],
            ),
          ),
        ),
        pictureText(
          l10n.introSeparate.toUpperCase(),
          y: 196,
          left: 43,
          width: 224,
          size: 12.5,
          color: c.goldTitle,
          weight: FontWeight.w700,
          title: true,
          spacing: 1.2,
        ),
        Positioned(
          left: 278,
          top: 195,
          width: 40,
          height: 1.5,
          child: ColoredBox(color: c.goldPale),
        ),
        for (final (i, name) in const ['Arka', 'Bima'].indexed)
          Positioned(
            left: 20.0 + 156 * i,
            top: 214,
            width: 146,
            height: 102,
            child: Piece(
              6 + i,
              child: _Account(name: name, tasks: i == 0 ? 6 : 3),
            ),
          ),
      ],
    );
  }
}

class _Window extends StatelessWidget {
  const _Window({
    required this.name,
    required this.bar,
    required this.rows,
    required this.tick,
    this.dots = false,
  });

  final String name;
  final double bar;
  final bool dots;

  /// Letak baris dan panjang garisnya. Baris terakhir belum selesai.
  final List<(double, double)> rows;
  final double tick;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      foregroundPainter: _WindowLine(c.gold),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: cutCorners(10)),
        child: ColoredBox(
          color: c.background,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: bar,
                child: ColoredBox(color: c.header),
              ),
              if (dots)
                for (var i = 0; i < 3; i++)
                  Positioned(
                    left: 13.0 + 13 * i,
                    top: bar / 2 - 3,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.headerTitle,
                      ),
                    ),
                  ),
              pictureText(
                name,
                y: bar + (dots ? 18 : 14),
                left: dots ? 16 : 11,
                width: dots ? 120 : 62,
                size: 15.5,
                color: c.text,
                weight: FontWeight.w700,
              ),
              for (final (i, (y, length)) in rows.indexed) ...[
                Positioned(
                  left: dots ? 16 : 11,
                  top: bar + y - tick / 2 + (dots ? 0 : -2),
                  child: Tick(done: i < 2, size: tick),
                ),
                Positioned(
                  left: dots ? 16 + tick + 9 : 11 + tick + 8,
                  top: bar + y - 2 + (dots ? 0 : -2),
                  width: length,
                  height: 3.5,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: i < 2 ? c.goldPale : c.accent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WindowLine extends CustomPainter {
  _WindowLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    cutCorners(10).getOuterPath(Offset.zero & size),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color,
  );

  @override
  bool shouldRepaint(_WindowLine old) => old.color != color;
}

class _SyncBadge extends CustomPainter {
  _SyncBadge(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    canvas
      ..drawPath(octagon(center, 27), Paint()..color = c.panel)
      ..drawPath(octagon(center, 22), Paint()..color = c.button)
      ..drawPath(
        octagon(center, 22),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_SyncBadge old) => old.colors != colors;
}

class _Account extends StatelessWidget {
  const _Account({required this.name, required this.tasks});

  final String name;
  final int tasks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return CutBox(
      cut: 11,
      fill: c.background,
      line: c.chipBorder,
      child: Stack(
        children: [
          Positioned(
            left: 12,
            top: 15,
            width: 34,
            height: 34,
            child: CutBox(
              cut: 10,
              fill: c.panel,
              line: c.gold,
              glow: c.glow,
              child: Icon(Icons.person_outline, size: 20, color: c.accent),
            ),
          ),
          pictureText(
            name,
            y: 24,
            left: 56,
            width: 84,
            size: 16,
            color: c.text,
            weight: FontWeight.w700,
          ),
          pictureText(
            l10n.introTaskCount(tasks),
            y: 43,
            left: 56,
            width: 84,
            size: 13,
            color: c.textSecondary,
          ),
          Positioned(
            left: 14,
            right: 14,
            top: 63,
            height: 1,
            child: ColoredBox(color: c.goldPale),
          ),
          Positioned(
            left: 18,
            top: 73,
            child: Icon(Icons.lock_outline, size: 15, color: c.goldTitle),
          ),
          pictureText(
            l10n.introOnly(name),
            y: 81,
            left: 41,
            width: 100,
            size: 13.5,
            color: c.text,
            weight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}
