import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import 'intro_motion.dart';
import 'picture_parts.dart';

/// Gambar 24-3: pekerjaan besar dipecah jadi bab, lalu tugas.
class QuestPicture extends StatelessWidget {
  const QuestPicture({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;

    Widget wire(
      List<List<Offset>> paths, {
      required double start,
      bool active = false,
    }) => Positioned.fill(
      child: Drawn(
        start: start,
        length: 0.55,
        builder: (context, value) => CustomPaint(
          painter: WirePainter(
            paths,
            color: active ? c.accent : c.goldPale,
            width: 2.4,
            glow: active ? c.glow : null,
            value: value,
          ),
        ),
      ),
    );

    return PictureCanvas(
      height: 340,
      children: [
        const PictureFrame(),
        wire(const [
          [
            Offset(171, 80),
            Offset(171, 108),
            Offset(284, 108),
            Offset(284, 132),
          ],
          [Offset(171, 80), Offset(171, 132)],
        ], start: 0.3),
        wire(
          const [
            [
              Offset(171, 80),
              Offset(171, 108),
              Offset(58, 108),
              Offset(58, 132),
            ],
          ],
          start: 0.3,
          active: true,
        ),
        wire(
          const [
            [Offset(58, 170), Offset(58, 220)],
          ],
          start: 0.75,
          active: true,
        ),
        Positioned(
          left: 166,
          top: 103,
          child: Piece(
            4,
            pop: true,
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
        ),
        Positioned(
          left: 71,
          top: 22,
          width: 200,
          height: 58,
          child: Piece(
            0,
            pop: true,
            child: CutBox(
              cut: 13,
              fill: c.button,
              line: c.gold,
              width: 1.6,
              glow: c.glow,
              glowWidth: 4,
              child: Stack(
                children: [
                  pictureText(
                    l10n.introThesis,
                    y: 21,
                    left: 0,
                    align: TextAlign.center,
                    size: 20,
                    color: c.onButton,
                    weight: FontWeight.w700,
                    title: true,
                  ),
                  pictureText(
                    l10n.introBigWork,
                    y: 41,
                    left: 0,
                    align: TextAlign.center,
                    size: 13,
                    color: c.onButton,
                  ),
                ],
              ),
            ),
          ),
        ),
        for (var i = 0; i < 3; i++)
          Positioned(
            left: 15.0 + 113 * i,
            top: 132,
            width: 87,
            height: 43,
            child: Piece(
              5 + i,
              pop: true,
              child: CutBox(
                cut: 10,
                fill: c.panel,
                line: i == 0 ? c.accent : c.gold,
                width: i == 0 ? 1.8 : 1.2,
                glow: i == 0 ? c.glow : null,
                glowWidth: 4,
                child: Stack(
                  children: [
                    pictureText(
                      l10n.introChapter(i + 1),
                      y: 21.5,
                      left: 0,
                      width: 87,
                      align: TextAlign.center,
                      size: 15.5,
                      color: c.text,
                      weight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
            ),
          ),
        Positioned(
          left: 24,
          top: 216,
          width: 294,
          height: 42,
          child: Piece(9, child: DoneRow(l10n.introTaskPapers)),
        ),
        Positioned(
          left: 24,
          top: 270,
          width: 294,
          height: 46,
          child: Piece(
            11,
            child: CutBox(
              cut: 10,
              fill: c.panel,
              line: c.accent,
              width: 1.8,
              glow: c.glow,
              glowWidth: 4,
              child: Stack(
                children: [
                  const Positioned(left: 11, top: 12, child: Tick()),
                  pictureText(
                    l10n.introTaskBackground,
                    y: 23,
                    left: 45,
                    width: 176,
                    size: 15.5,
                    color: c.text,
                    weight: FontWeight.w700,
                  ),
                  Positioned(
                    right: 10,
                    top: 12,
                    width: 54,
                    height: 22,
                    child: CutBox(
                      cut: 6,
                      fill: c.glow,
                      line: c.accentSoft,
                      child: Stack(
                        children: [
                          pictureText(
                            l10n.dayToday,
                            y: 11,
                            left: 2,
                            width: 50,
                            align: TextAlign.center,
                            size: 12,
                            color: c.accent,
                            weight: FontWeight.w700,
                          ),
                        ],
                      ),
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
