import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Kotak centang. Area sentuhnya 48 dp walau gambarnya kecil.
class RelicCheckbox extends StatelessWidget {
  const RelicCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.large = false,
    this.dense = false,
    this.ring,
    this.missed = false,
    this.box,
  });

  /// Area sentuh yang lebih kecil, untuk baris yang sangat rapat.
  final Size? box;

  /// Tugas Terlewat: lingkaran merah redup bergaris, dan tidak bisa dicentang.
  final bool missed;

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Dibacakan oleh pembaca layar, misalnya nama tugasnya.
  final String label;

  /// Segi delapan yang lebih besar dan bersinar, khusus untuk panel Fokus.
  final bool large;

  /// Sedikit lebih kecil, untuk daftar yang rapat.
  final bool dense;

  /// Warna garis lingkarannya, misalnya menurut prioritas. Kosong berarti emas.
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final onChanged = missed ? null : this.onChanged;
    return Semantics(
      container: true,
      checked: value,
      enabled: onChanged != null,
      label: label,
      value: missed ? AppLocalizations.of(context).missed : null,
      child: InkResponse(
        radius: 24,
        onTap: onChanged == null ? null : () => onChanged(!value),
        child: SizedBox.fromSize(
          size: box ?? Size.square(dense ? 40 : 48),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value ? 1 : 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeInOut,
            builder: (_, t, _) => CustomPaint(
              painter: missed
                  ? _MissedPainter(c, large ? 12.5 : (dense ? 9 : 11), large)
                  : large
                  ? _OctagonPainter(c, t, ring)
                  : _CheckPainter(c, t, ring, dense ? 9 : 11),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.colors, this.t, this.ring, this.r);

  final RelicColors colors;
  final Color? ring;
  final double r;

  /// 0 belum dicentang, 1 sudah dicentang.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..color = color;
    Color fade(Color color, double a) => color.withValues(alpha: color.a * a);

    canvas
      ..drawCircle(
        center,
        r,
        Paint()..color = Color.lerp(c.panel, c.accent, t)!,
      )
      ..drawCircle(
        center,
        r * .65,
        stroke(fade(ring?.withValues(alpha: .45) ?? c.goldPale, 1 - t), 1.1),
      )
      ..drawCircle(
        center,
        r,
        stroke(
          Color.lerp(ring ?? c.gold, c.accent, t)!,
          ring == null ? 1.4 : 2 - .6 * t,
        ),
      )
      ..drawCircle(center, r + 3, stroke(fade(c.accentSoft, t), 1));
    if (t == 0) return;

    _paintCheck(canvas, center, r, t, c.panel);
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.t != t || old.ring != ring || old.colors != colors;
}

class _OctagonPainter extends CustomPainter {
  _OctagonPainter(this.colors, this.t, this.ring);

  final RelicColors colors;
  final Color? ring;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    final box = octagon(center, 12.5);
    canvas
      ..drawPath(octagon(center, 16), Paint()..color = c.glow)
      ..drawPath(box, Paint()..color = Color.lerp(c.panel, c.accent, t)!)
      ..drawPath(
        octagon(center, 7.8),
        stroke(
          (ring ?? c.goldPale).withValues(
            alpha: (ring == null ? 1 : .45) * (1 - t),
          ),
          1.1,
        ),
      )
      ..drawPath(
        box,
        stroke(
          Color.lerp(ring ?? c.gold, c.gold, t)!,
          ring == null ? 1.7 : 2.1 - .4 * t,
        ),
      );
    if (t > 0) _paintCheck(canvas, center, 12.5, t, c.panel);
  }

  @override
  bool shouldRepaint(_OctagonPainter old) =>
      old.t != t || old.ring != ring || old.colors != colors;
}

/// Garis pendek di tengah lingkaran atau segi delapan. Tidak diisi, jadi
/// mengikuti warna kartunya.
class _MissedPainter extends CustomPainter {
  _MissedPainter(this.colors, this.r, this.eightSided);

  final RelicColors colors;
  final double r;
  final bool eightSided;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..color = colors.missedMark;
    if (eightSided) {
      canvas.drawPath(octagon(center, r), line);
    } else {
      canvas.drawCircle(center, r, line);
    }
    canvas.drawLine(
      center.translate(-r * .45, 0),
      center.translate(r * .45, 0),
      line,
    );
  }

  @override
  bool shouldRepaint(_MissedPainter old) =>
      old.r != r || old.eightSided != eightSided || old.colors != colors;
}

/// Centang yang seperti sedang ditulis, sejauh [t].
void _paintCheck(Canvas canvas, Offset center, double r, double t, Color c) {
  final check = Path()
    ..moveTo(center.dx - .45 * r, center.dy)
    ..relativeLineTo(.33 * r, .33 * r)
    ..relativeLineTo(.6 * r, -.7 * r);
  final metric = check.computeMetrics().single;
  canvas.drawPath(
    metric.extractPath(0, metric.length * t),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.2
      ..color = c,
  );
}
