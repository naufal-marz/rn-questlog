import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import 'fold.dart';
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
  const RelicPanelSliver({
    super.key,
    required this.sliver,
    this.open = 1,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 8, 12),
  });

  final Widget sliver;
  final EdgeInsets padding;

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
          padding: padding.copyWith(
            top: padding.top * open,
            bottom: padding.bottom * open,
          ),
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
    this.collapsed,
    this.dot,
    this.dotGlow,
  });

  /// Warna titiknya, kalau bukan biru atau merah.
  final Color? dot;
  final Color? dotGlow;

  final String title;

  /// Misalnya jumlah tugas.
  final String? info;

  /// Merah, khusus untuk bagian Terlambat.
  final bool danger;

  /// Kalau diisi, ada panah kecil di kanan yang berputar saat berubah.
  final bool? collapsed;

  static double _widthOf(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final infoStyle = TextStyle(color: c.textSecondary, fontSize: 13);
    final titleStyle = TextStyle(
      fontFamily: titleFont,
      color: danger ? c.danger : c.goldTitle,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Sisa lebar setelah titik, jarak, dan garis terpendek. Keterangannya
        // memakai lebarnya sendiri, dan judulnya mendapat sisanya. Kalau
        // keduanya tidak muat, keterangannya paling banyak 45%.
        final free = box.maxWidth - (collapsed == null ? 52 : 78);
        final infoWidth = info == null
            ? 0.0
            : math.min(
                _widthOf(context, info!, infoStyle),
                math.max(
                  free - _widthOf(context, title.toUpperCase(), titleStyle),
                  free * 0.45,
                ),
              );
        return Row(
          children: [
            Container(
              width: 12,
              height: 12,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: dotGlow ?? (danger ? c.dangerSoft : c.glow),
                shape: BoxShape.circle,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: dot ?? (danger ? c.danger : c.accent),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: free - infoWidth),
              child: Semantics(
                header: true,
                child: Text(title.toUpperCase(), style: titleStyle),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Divider(height: 1, thickness: 1.4, color: c.goldPale),
            ),
            if (info case final info?) ...[
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: infoWidth),
                child: Text(info, textAlign: TextAlign.end, style: infoStyle),
              ),
            ],
            if (collapsed case final collapsed?) ...[
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: collapsed ? 0.5 : 0,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : foldTime,
                curve: Curves.easeInOut,
                child: Icon(
                  Icons.keyboard_arrow_up,
                  size: 18,
                  color: c.textSecondary,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
