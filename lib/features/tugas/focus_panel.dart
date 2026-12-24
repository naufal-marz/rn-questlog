import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import 'task_row.dart';
import 'today_board.dart';

/// Panel paling menonjol di Hari Ini: bingkai emas ganda yang bersinar, corak
/// relik, dan papan nama berisi hitungan yang sudah selesai.
class FocusPanel extends StatelessWidget {
  const FocusPanel({super.key, required this.rows, required this.onPick});

  final List<BoardRow> rows;
  final VoidCallback onPick;

  /// Papan namanya menonjol sejauh ini di atas bingkai.
  static const _plaqueRise = 19.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final done = rows.where((row) => !row.leaving && row.task.isDone).length;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _plaqueRise, bottom: 5),
          child: CustomPaint(
            painter: _FramePainter(c),
            child: Padding(
              padding: const EdgeInsets.only(top: 18, bottom: 8),
              child: rows.isEmpty
                  ? _Empty(onPick: onPick)
                  : Column(
                      children: [
                        for (var i = 0; i < rows.length; i++)
                          BoardRowTile(rows, i, look: TaskLook.focus),
                      ],
                    ),
            ),
          ),
        ),
        _Plaque(
          title: l10n.focusTitle,
          count: rows.staying == 0 ? null : '$done / ${rows.staying}',
        ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.focusEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 15),
          ),
          TextButton(onPressed: onPick, child: Text(l10n.pickFocus)),
        ],
      ),
    );
  }
}

class _Plaque extends StatelessWidget {
  const _Plaque({required this.title, required this.count});

  final String title;
  final String? count;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: CustomPaint(
        painter: _PlaquePainter(c),
        child: Container(
          constraints: const BoxConstraints(minWidth: 158, minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Semantics(
            header: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: c.onButton,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                  ),
                ),
                if (count case final count?) ...[
                  const SizedBox(width: 18),
                  Text(
                    count,
                    style: TextStyle(
                      // Emas muda tidak terbaca di papan hijau tema gelap.
                      color: Color.lerp(
                        c.headerSubtitle,
                        c.onButton,
                        c.darkness,
                      ),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _cutBox(
  Canvas canvas,
  Rect rect,
  double cut, {
  Color? fill,
  Color? line,
  double width = 1,
}) {
  final path = cutCorners(cut).getOuterPath(rect);
  if (fill != null) canvas.drawPath(path, Paint()..color = fill);
  if (line != null) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = line,
    );
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final frame = Rect.fromLTRB(-2, 0, size.width + 2, size.height);
    _cutBox(canvas, frame.inflate(5), 19, fill: c.glow);
    _cutBox(canvas, frame, 16, fill: c.panel, line: c.gold, width: 2);
    _cutBox(canvas, frame.deflate(5), 13, line: c.gold, width: 0.8);

    // Corak segitiga berselang-seling, dari sudut sampai mendekati papan nama.
    final relief = Paint()..color = c.goldPale;
    final space = size.width / 2 - 79 - 24;
    for (var i = 0; i < 9 && i * 9.6 < space; i++) {
      final down = i.isOdd;
      for (final x in [24 + i * 9.6, size.width - 24 - i * 9.6]) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 3.4, down ? 9 : 15)
            ..relativeLineTo(6.8, 0)
            ..relativeLineTo(-3.4, down ? 6 : -6)
            ..close(),
          relief,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.colors != colors;
}

class _PlaquePainter extends CustomPainter {
  _PlaquePainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final outer = Offset.zero & size;
    final plaque = outer.deflate(4);
    _cutBox(canvas, outer, 12, fill: c.glow);
    _cutBox(canvas, plaque, 10, fill: c.button, line: c.gold, width: 1.6);
    _cutBox(canvas, plaque.deflate(4), 7, line: c.accentSoft, width: 0.8);
    for (final end in [plaque.centerLeft, plaque.centerRight]) {
      final diamond = Path()
        ..addPolygon([
          end + const Offset(0, -5),
          end + const Offset(5, 0),
          end + const Offset(0, 5),
          end + const Offset(-5, 0),
        ], true);
      canvas
        ..drawPath(diamond, Paint()..color = c.panel)
        ..drawPath(
          diamond,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = c.gold,
        );
    }
  }

  @override
  bool shouldRepaint(_PlaquePainter old) => old.colors != colors;
}
