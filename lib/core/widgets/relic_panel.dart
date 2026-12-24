import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Panel dengan garis tipis dan ukiran gulungan emas di empat sudut.
class RelicPanel extends StatelessWidget {
  const RelicPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 12),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _PanelPainter(c.panel, c.goldPale, c.gold),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// [RelicPanel] untuk daftar panjang: isinya sliver, jadi hanya baris yang
/// terlihat yang dibuat.
class RelicPanelSliver extends StatelessWidget {
  const RelicPanelSliver({super.key, required this.sliver, this.open = 1});

  final Widget sliver;

  /// 1 terbuka penuh, 0 terlipat dan tidak terlihat.
  final double open;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return SliverOpacity(
      opacity: open,
      sliver: DecoratedSliver(
        decoration: _PanelDecoration(c.panel, c.goldPale, c.gold),
        sliver: SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 8 * open, 8, 12 * open),
          sliver: sliver,
        ),
      ),
    );
  }
}

class _PanelDecoration extends Decoration {
  const _PanelDecoration(this.fill, this.line, this.scroll);

  final Color fill;
  final Color line;
  final Color scroll;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _PanelBoxPainter(_PanelPainter(fill, line, scroll));

  @override
  bool operator ==(Object other) =>
      other is _PanelDecoration &&
      other.fill == fill &&
      other.line == line &&
      other.scroll == scroll;

  @override
  int get hashCode => Object.hash(fill, line, scroll);
}

class _PanelBoxPainter extends BoxPainter {
  _PanelBoxPainter(this.painter);

  final _PanelPainter painter;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    painter.paint(canvas, configuration.size!);
    canvas.restore();
  }
}

class _PanelPainter extends CustomPainter {
  _PanelPainter(this.fill, this.line, this.scroll);

  final Color fill;
  final Color line;
  final Color scroll;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);

    // Garis tepi berhenti sebelum ukiran sudut.
    const gap = 26.0;
    final paint = Paint()
      ..color = line
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final y in [0.0, h]) {
      canvas.drawLine(Offset(gap, y), Offset(w - gap, y), paint);
    }
    if (h > gap * 2) {
      for (final x in [0.0, w]) {
        canvas.drawLine(Offset(x, gap), Offset(x, h - gap), paint);
      }
    }

    const out = 5.0;
    for (final right in [false, true]) {
      for (final bottom in [false, true]) {
        paintScroll(
          canvas,
          Offset(right ? w + out : -out, bottom ? h + out : -out),
          scroll,
          flipX: right,
          flipY: bottom,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PanelPainter old) =>
      old.fill != fill || old.line != line || old.scroll != scroll;
}

/// Judul bagian: titik menyala, nama bagian, garis, lalu keterangan di kanan.
class RelicSectionTitle extends StatelessWidget {
  const RelicSectionTitle(
    this.title, {
    super.key,
    this.info,
    this.danger = false,
  });

  final String title;

  /// Misalnya jumlah tugas.
  final String? info;

  /// Merah, khusus untuk bagian Terlambat.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return LayoutBuilder(
      builder: (context, box) {
        // Sisa lebar setelah titik, jarak, dan garis terpendek.
        final free = box.maxWidth - 52;
        return Row(
          children: [
            Container(
              width: 12,
              height: 12,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: danger ? c.dangerSoft : c.glow,
                shape: BoxShape.circle,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: danger ? c.danger : c.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: info == null ? free : free * 0.65,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: danger ? c.danger : c.goldTitle,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Divider(height: 1, thickness: 1.4, color: c.goldPale),
            ),
            if (info case final info?) ...[
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: free * 0.35),
                child: Text(
                  info,
                  textAlign: TextAlign.end,
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
