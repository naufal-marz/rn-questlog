import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import 'intro_motion.dart';
import 'picture_parts.dart';

/// Gambar 24-2: satu minggu contoh dengan tugas di tiga hari.
class WeekPicture extends StatelessWidget {
  const WeekPicture({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final locale = l10n.localeName;
    // Minggu contoh: 21 sampai 27 Desember 2026, hari ini Rabu.
    final days = [for (var i = 0; i < 7; i++) DateTime(2026, 12, 21 + i)];
    String name(DateTime day) => DateFormat.E(locale).format(day);
    final month = DateFormat.MMM(locale).format(days.first);
    final range = locale == 'id' ? '21 – 27 $month' : '$month 21 – 27';

    return PictureCanvas(
      height: 330,
      children: [
        // Dua lembar di belakang: minggu-minggu berikutnya.
        Positioned(
          left: 40,
          top: 0,
          width: 262,
          height: 40,
          child: Piece(
            0,
            child: CutBox(
              cut: 24,
              fill: c.glow,
              line: c.accentSoft,
              width: 1.4,
            ),
          ),
        ),
        Positioned(
          left: 26,
          top: 13,
          width: 290,
          height: 40,
          child: Piece(
            1,
            child: CutBox(cut: 22, fill: c.panel, line: c.goldPale),
          ),
        ),
        const PictureFrame(top: 25),
        pictureText(
          l10n.introThisWeek,
          y: 56,
          left: 24,
          size: 19,
          color: c.goldTitle,
          weight: FontWeight.w700,
          title: true,
        ),
        pictureText(
          range,
          y: 57,
          right: 24,
          width: 110,
          align: TextAlign.right,
          size: 14,
          color: c.textSecondary,
        ),
        for (final (i, day) in days.indexed) ...[
          pictureText(
            name(day),
            y: 87,
            left: 16 + 44.3 * i,
            width: 44,
            align: TextAlign.center,
            size: 13,
            color: i == 2 ? c.accent : c.textSecondary,
            weight: i == 2 ? FontWeight.w700 : FontWeight.w400,
          ),
          if (i == 2)
            Positioned(
              left: 20 + 44.3 * i,
              top: 95,
              child: Piece(
                3,
                pop: true,
                child: CustomPaint(
                  size: const Size.square(36),
                  painter: _Today(c),
                ),
              ),
            ),
          pictureText(
            '${day.day}',
            y: 113,
            left: 16 + 44.3 * i,
            width: 44,
            align: TextAlign.center,
            size: 16,
            color: i == 2 ? c.onButton : c.text,
            weight: FontWeight.w700,
          ),
        ],
        for (final (i, row) in [
          (days[0], l10n.introTaskReport, true),
          (days[2], l10n.introTaskBackground, false),
          (days[5], l10n.introTaskGroceries, false),
        ].indexed) ...[
          pictureText(
            name(row.$1),
            y: 166.0 + 56 * i,
            left: 24,
            width: 36,
            size: 14,
            color: i == 1 ? c.accent : c.textSecondary,
            weight: FontWeight.w700,
          ),
          Positioned(
            left: 60,
            top: 144.0 + 56 * i,
            width: 258,
            height: 44,
            child: Piece(
              5 + i * 2,
              from: const Offset(34, 0),
              child: row.$3
                  ? DoneRow(row.$2)
                  : CutBox(
                      fill: c.panel,
                      line: c.chipBorder,
                      child: Stack(
                        children: [
                          const Positioned(left: 11, top: 11, child: Tick()),
                          pictureText(
                            row.$2,
                            y: 22,
                            left: 45,
                            size: 15,
                            color: c.text,
                            weight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Today extends CustomPainter {
  _Today(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    canvas
      ..drawPath(octagon(center, 19), Paint()..color = c.glow)
      ..drawPath(octagon(center, 16), Paint()..color = c.button)
      ..drawPath(
        octagon(center, 16),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_Today old) => old.colors != colors;
}
