import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Tombol besar bersudut potong. [primary] berwarna penuh, untuk satu tindakan
/// utama di layar.
class RelicButton extends StatelessWidget {
  const RelicButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
    this.danger = false,
    this.oneLine = false,
    this.large = false,
    this.icon,
    this.minHeight,
    this.busyChild,
  });

  final String label;

  /// Kosong berarti tombol belum bisa ditekan.
  final VoidCallback? onPressed;
  final bool primary;

  /// Tulisannya merah, untuk menghapus.
  final bool danger;

  /// Tulisannya selalu satu baris, dan mengecil kalau tidak muat.
  final bool oneLine;

  /// Lebih tinggi dan tulisannya lebih besar, untuk halaman home.
  final bool large;
  final IconData? icon;

  /// Tinggi bidang tombolnya, kalau bukan ukuran biasa.
  final double? minHeight;

  /// Menggantikan tulisannya selama menunggu. Tombolnya mati tanpa memudar.
  final Widget? busyChild;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final onTap = busyChild == null ? onPressed : null;
    final color = danger
        ? c.danger
        : primary
        ? c.onButton
        : c.accent;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: large ? 19 : 16,
        fontWeight: FontWeight.w700,
      ),
    );

    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        // Sinar di sekeliling tombol utama.
        decoration: ShapeDecoration(
          color: primary ? c.glow : Colors.transparent,
          shape: cutCorners(13),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: _Pressable(
            onTap: onTap,
            color: primary ? c.button : c.panel,
            shape: cutCorners(12, color: c.gold, width: 1.6),
            child: Container(
              constraints: BoxConstraints(
                minHeight: minHeight ?? (large ? 52 : 48),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: oneLine ? 12 : 20,
                vertical: 8,
              ),
              foregroundDecoration: ShapeDecoration(
                shape: _InsetBorder(primary ? c.accentSoft : c.goldPale),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null && busyChild == null) ...[
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: busyChild != null
                        ? DefaultTextStyle.merge(
                            style: text.style,
                            child: busyChild!,
                          )
                        : oneLine
                        ? FittedBox(fit: BoxFit.scaleDown, child: text)
                        : text,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol persegi berisi ikon, untuk menyimpan di sebelah isian.
class RelicSquareButton extends StatelessWidget {
  const RelicSquareButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;

  /// Kosong berarti tombol belum bisa ditekan.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: _Pressable(
          onTap: onPressed,
          color: c.button,
          shape: cutCorners(12, color: c.gold, width: 1.4),
          child: SizedBox.square(
            dimension: 48,
            child: Icon(icon, color: c.onButton),
          ),
        ),
      ),
    );
  }
}

/// Tombol pilihan kecil, misalnya "Hari ini" atau "Besok".
class RelicChip extends StatelessWidget {
  const RelicChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.oneLine = false,
    this.trailing,
  });

  final String label;

  /// Di kanan tulisannya, misalnya ikon questline.
  final Widget? trailing;

  /// Tulisan panjang dipotong, untuk nama tugas.
  final bool oneLine;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return _Pressable(
      onTap: onTap,
      selected: selected,
      color: selected ? c.accent : c.panel,
      shape: cutCorners(8, color: selected ? c.gold : c.chipBorder, width: 1.3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: oneLine ? 1 : null,
                overflow: oneLine ? TextOverflow.ellipsis : null,
                style: TextStyle(
                  color: selected ? c.panel : c.text,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
      ),
    );
  }
}

/// Bidang berbentuk [shape] yang bisa ditekan. Area sentuhnya minimal 48 dp
/// walau gambarnya lebih kecil.
class _Pressable extends StatelessWidget {
  const _Pressable({
    required this.onTap,
    required this.color,
    required this.shape,
    required this.child,
    this.selected,
  });

  final VoidCallback? onTap;
  final Color color;
  final ShapeBorder shape;
  final Widget child;
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: Align(
            widthFactor: 1,
            heightFactor: 1,
            child: Material(
              color: color,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(customBorder: shape, onTap: onTap, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Garis tipis kedua di bagian dalam tombol.
class _InsetBorder extends ShapeBorder {
  const _InsetBorder(this.color);

  final Color color;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      cutCorners(10).getOuterPath(rect.deflate(4));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      canvas.drawPath(
        getInnerPath(rect),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = color,
      );

  @override
  ShapeBorder scale(double t) => this;
}
