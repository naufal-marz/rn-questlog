import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../navigation/page_transitions.dart';
import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import 'relic_background.dart';
import 'relic_shapes.dart';

/// Header cat air di atas layar.
///
/// [pull] adalah jarak layar ditarik ke bawah: catnya memanjang, judulnya
/// turun, dan penanda "Menyinkronkan..." masuk dari atas.
class RelicHeader extends StatelessWidget {
  const RelicHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.pull = 0,
    this.syncing = false,
    this.shrink = 0,
    this.titleSize = 28,
    this.middle,
  });

  final String title;
  final String? subtitle;

  /// Biasanya [RelicRoundButton].
  final Widget? leading;
  final Widget? trailing;
  final double pull;
  final bool syncing;

  /// 0 ukuran biasa, 1 pendek dengan judul di kiri. Dipakai saat digulir.
  final double shrink;

  /// Judul panduan langkah lebih kecil, karena di kanannya ada tombol Lewati.
  final double titleSize;

  /// Menggantikan judulnya, misalnya kotak pencarian. Tidak bisa mengecil.
  final Widget? middle;

  /// Jarak turun selama menyinkronkan.
  static const syncExtent = 48.0;

  /// Tinggi header saat tidak ditarik, termasuk baris status di atasnya.
  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + 90;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final top = MediaQuery.paddingOf(context).top;
    final small = shrink;
    final height = heightOf(context) - 30 * small + pull;

    return SizedBox(
      height: height,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RelicWash(shrink: small),
            if (pull > 0)
              Positioned(
                left: 16,
                right: 16,
                height: 40,
                // Dari luar layar sampai tepat di bawah baris status.
                top: -40 + (top + 42) * math.min(pull / syncExtent, 1),
                child: _SyncMark(spinning: syncing),
              ),
            Positioned(
              top: top + pull - 7 * small,
              left: 20,
              right: 20,
              height: 60,
              child: _ButtonShrink(
                shrink: small,
                child: NavigationToolbar(
                  leading: _centered(leading),
                  trailing: _centered(trailing),
                  middleSpacing: 8,
                  middle: switch (middle) {
                    final middle? => middle,
                    _ when small == 0 => MovingPart(child: _title(c)),
                    _ => const SizedBox.expand(),
                  },
                ),
              ),
            ),
            if (small > 0)
              // Dari tengah ke kiri, tepat di sebelah tombol daftar.
              Positioned(
                top: top + pull - 7 * small,
                left: 20 + 42 * small,
                right: 20 + 42 * small,
                height: 60,
                child: Align(
                  alignment: Alignment(-small, 0),
                  child: MovingPart(child: _title(c)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _title(RelicColors c) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (subtitle case final subtitle?)
          ClipRect(
            child: Align(
              heightFactor: 1 - shrink,
              // Sudah tidak terlihat, jadi tidak lagi melebarkan judulnya.
              widthFactor: math.min(1, 2 - 2 * shrink),
              child: Opacity(
                opacity: math.max(0, 1 - 2 * shrink),
                child: Text(
                  subtitle.toUpperCase(),
                  style: TextStyle(
                    color: c.headerSubtitle,
                    fontSize: 11.5,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.2,
                  ),
                ),
              ),
            ),
          ),
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontFamily: titleFont,
              color: c.headerTitle,
              fontSize: titleSize - 8 * shrink,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );

  Widget? _centered(Widget? child) =>
      child == null ? null : Center(widthFactor: 1, child: child);
}

/// Cat air, motif, dan dua garis emas di latar header. Mengisi ruang yang ada.
class RelicWash extends StatelessWidget {
  const RelicWash({super.key, this.shrink = 0});

  /// Garis emas dan motifnya mendekat ke tepi bawah saat headernya pendek.
  final double shrink;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final wide = MediaQuery.sizeOf(context).width >= 700 ? '-lebar' : '';

    Widget wash(String theme) => Image.asset(
      'assets/images/header$wide-$theme.webp',
      fit: BoxFit.fill,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        if (c.darkness < 1) wash('terang'),
        if (c.darkness > 0) Opacity(opacity: c.darkness, child: wash('gelap')),
        Padding(
          padding: EdgeInsets.only(bottom: 34 - 18 * shrink),
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: relicMotif(
                Colors.white.withValues(alpha: 0.07),
                alignment: Alignment.bottomLeft,
              ),
            ),
          ),
        ),
        CustomPaint(painter: _GoldLines(c.gold, c.headerGold, shrink)),
      ],
    );
  }
}

/// Tombol bulat di kiri atau kanan header.
class RelicRoundButton extends StatelessWidget {
  const RelicRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final shrink = _ButtonShrink.of(context);
    final size = Size.square(38 - 10 * shrink);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 20 - 4 * shrink,
      style: IconButton.styleFrom(
        fixedSize: size,
        minimumSize: size,
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: EdgeInsets.zero,
        backgroundColor: c.panel,
        foregroundColor: c.text,
        side: BorderSide(color: c.gold, width: 1.4),
      ),
      icon: Icon(icon),
    );
  }
}

/// Memberi tahu tombol di header seberapa kecil headernya. Area sentuhnya
/// tidak ikut mengecil.
class _ButtonShrink extends InheritedWidget {
  const _ButtonShrink({required this.shrink, required super.child});

  final double shrink;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ButtonShrink>()?.shrink ?? 0;

  @override
  bool updateShouldNotify(_ButtonShrink old) => old.shrink != shrink;
}

/// Dua garis emas yang bergelombang di tepi bawah header.
class _GoldLines extends CustomPainter {
  _GoldLines(this.dark, this.light, this.shrink);

  final double shrink;
  final Color dark;
  final Color light;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;
    void wave(double y, double a, double b, double end) => canvas.drawPath(
      Path()
        ..moveTo(0, y)
        ..cubicTo(size.width * .24, a, size.width * .52, b, size.width, end),
      paint,
    );
    // Dihitung dari tepi bawah, supaya ikut turun saat layar ditarik.
    final base = size.height - 24 + 12 * shrink;
    final flat = 1 - 0.35 * shrink;
    paint
      ..color = dark
      ..strokeWidth = 1.1;
    wave(base, base + 19 * flat, base - 21 * flat, base + 5 * flat);
    paint
      ..color = light
      ..strokeWidth = 0.8;
    final second = base + 8 * flat;
    wave(second, second - 13 * flat, second + 11 * flat, second - 12 * flat);
  }

  @override
  bool shouldRepaint(_GoldLines old) =>
      old.dark != dark || old.light != light || old.shrink != shrink;
}

class _SyncMark extends StatefulWidget {
  const _SyncMark({required this.spinning});

  final bool spinning;

  @override
  State<_SyncMark> createState() => _SyncMarkState();
}

class _SyncMarkState extends State<_SyncMark>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_SyncMark old) {
    super.didUpdateWidget(old);
    _update();
  }

  void _update() {
    final spin = widget.spinning && !MediaQuery.disableAnimationsOf(context);
    if (spin && !_turn.isAnimating) _turn.repeat();
    if (!spin) _turn.stop();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: ShapeDecoration(
              color: c.panel,
              shape: cutCorners(9, color: c.gold, width: 1.5),
            ),
            child: RotationTransition(
              turns: _turn,
              child: Icon(Icons.sync, size: 19, color: c.accent),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            AppLocalizations.of(context).syncing,
            style: TextStyle(
              color: c.headerTitle,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
