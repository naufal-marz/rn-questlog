import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';

/// Lebar rancangan semua gambar perkenalan.
const pictureWidth = 342.0;

/// Gambar perkenalan digambar pada ukuran rancangannya, lalu dikecilkan utuh
/// kalau tempatnya sempit. Isinya hiasan, jadi tidak ikut huruf besar dan
/// tidak dibacakan; judul dan kalimat di sebelahnya yang menjelaskan.
class PictureCanvas extends StatelessWidget {
  const PictureCanvas({
    super.key,
    required this.height,
    required this.children,
  });

  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: MediaQuery.withNoTextScaling(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: pictureWidth,
          height: height,
          child: Stack(clipBehavior: Clip.none, children: children),
        ),
      ),
    ),
  );
}

/// Kotak bersudut potong, dengan garis dan sinar di sekelilingnya.
class CutBox extends StatelessWidget {
  const CutBox({
    super.key,
    this.cut = 9,
    required this.fill,
    this.line,
    this.width = 1.2,
    this.glow,
    this.glowWidth = 3,
    this.child,
  });

  final double cut;
  final Color fill;
  final Color? line;
  final double width;
  final Color? glow;
  final double glowWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: fill,
      shadows: [
        if (glow case final glow?)
          BoxShadow(color: glow, spreadRadius: glowWidth),
      ],
      shape: cutCorners(cut, color: line, width: width),
    ),
    child: child,
  );
}

/// Bingkai emas ganda di belakang tiap gambar.
class PictureFrame extends StatelessWidget {
  const PictureFrame({super.key, this.top = 0});

  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Positioned.fill(
      top: top,
      child: CutBox(
        cut: 18,
        fill: c.panel,
        line: c.gold,
        width: 1.8,
        glow: c.glow,
        glowWidth: 5,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: CutBox(
            cut: 15,
            fill: Colors.transparent,
            line: c.goldPale,
            width: 1,
          ),
        ),
      ),
    );
  }
}

/// Teks satu baris pada gambar, ditaruh menurut titik tengah tingginya.
Widget pictureText(
  String text, {
  required double y,
  double? left,
  double? right,
  double width = 200,
  TextAlign align = TextAlign.left,
  required double size,
  required Color color,
  FontWeight weight = FontWeight.w400,
  bool title = false,
  bool struck = false,
  double spacing = 0,
}) => Positioned(
  left: left,
  right: right,
  top: y - size,
  width: width,
  height: size * 2,
  child: Align(
    alignment: switch (align) {
      TextAlign.center => Alignment.center,
      TextAlign.right => Alignment.centerRight,
      _ => Alignment.centerLeft,
    },
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyle(
          fontFamily: title ? titleFont : bodyFont,
          fontSize: size,
          height: 1.2,
          color: color,
          fontWeight: weight,
          letterSpacing: spacing,
          decoration: struck ? TextDecoration.lineThrough : null,
          decorationColor: color,
          decorationThickness: 1.6,
        ),
      ),
    ),
  ),
);

/// Kotak centang segi delapan pada gambar.
class Tick extends StatelessWidget {
  const Tick({super.key, this.done = false, this.ring, this.size = 22});

  final bool done;
  final Color? ring;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _TickPainter(context.relic, done, ring),
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.colors, this.done, this.ring);

  final RelicColors colors;
  final bool done;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final r = size.width / 2;
    final box = octagon(size.center(Offset.zero), r);
    if (done) canvas.drawPath(box, Paint()..color = c.accent);
    canvas.drawPath(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = ring ?? c.gold,
    );
    if (!done) return;
    canvas.drawPath(
      Path()
        ..moveTo(r * .55, r)
        ..lineTo(r * .88, r * 1.33)
        ..lineTo(r * 1.48, r * .7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.1
        ..color = c.panel,
    );
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.done != done || old.ring != ring || old.colors != colors;
}

/// Baris tugas yang sudah selesai: pucat dan tercoret.
class DoneRow extends StatelessWidget {
  const DoneRow(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CutBox(
      cut: 9,
      fill: c.background,
      line: c.goldPale,
      child: Stack(
        children: [
          const Positioned(left: 11, top: 0, bottom: 0, child: _Center(true)),
          pictureText(
            title,
            y: 20,
            left: 45,
            size: 14.5,
            color: c.textSecondary,
            weight: FontWeight.w700,
            struck: true,
          ),
        ],
      ),
    );
  }
}

class _Center extends StatelessWidget {
  const _Center(this.done);

  final bool done;

  @override
  Widget build(BuildContext context) => Center(child: Tick(done: done));
}

/// Garis yang tergambar sejauh [value] dari panjang tiap jalurnya.
class WirePainter extends CustomPainter {
  WirePainter(
    this.paths, {
    required this.color,
    this.width = 2,
    this.glow,
    this.value = 1,
  });

  final List<List<Offset>> paths;
  final Color color;
  final Color? glow;
  final double width;
  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    if (value <= 0) return;
    for (final points in paths) {
      final path = Path()..addPolygon(points, false);
      final metric = path.computeMetrics().single;
      final part = metric.extractPath(0, metric.length * value);
      Paint line(Color color, double width) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color;
      if (glow case final glow?) {
        canvas.drawPath(part, line(glow, width + 5));
      }
      canvas.drawPath(part, line(color, width));
    }
  }

  @override
  bool shouldRepaint(WirePainter old) =>
      old.value != value || old.color != color || old.glow != glow;
}
