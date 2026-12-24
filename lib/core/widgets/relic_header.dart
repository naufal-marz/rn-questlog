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
  });

  final String title;
  final String? subtitle;

  /// Biasanya [RelicRoundButton].
  final Widget? leading;
  final Widget? trailing;
  final double pull;
  final bool syncing;

  /// Jarak turun selama menyinkronkan.
  static const syncExtent = 48.0;

  /// Tinggi header saat tidak ditarik, termasuk baris status di atasnya.
  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + 90;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final top = MediaQuery.paddingOf(context).top;
    final height = heightOf(context) + pull;

    return SizedBox(
      height: height,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RelicWash(),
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
              top: top + pull,
              left: 20,
              right: 20,
              height: 60,
              child: NavigationToolbar(
                leading: _centered(leading),
                trailing: _centered(trailing),
                middleSpacing: 8,
                middle: MovingPart(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (subtitle case final subtitle?)
                          Text(
                            subtitle.toUpperCase(),
                            style: TextStyle(
                              color: c.headerSubtitle,
                              fontSize: 11.5,
                              height: 1.2,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.2,
                            ),
                          ),
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: TextStyle(
                              fontFamily: titleFont,
                              color: c.headerTitle,
                              fontSize: 28,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _centered(Widget? child) =>
      child == null ? null : Center(widthFactor: 1, child: child);
}

/// Cat air, motif, dan dua garis emas di latar header. Mengisi ruang yang ada.
class RelicWash extends StatelessWidget {
  const RelicWash({super.key});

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
          padding: const EdgeInsets.only(bottom: 34),
          child: DecoratedBox(
            decoration: BoxDecoration(
              image: relicMotif(
                Colors.white.withValues(alpha: 0.07),
                alignment: Alignment.bottomLeft,
              ),
            ),
          ),
        ),
        CustomPaint(painter: _GoldLines(c.gold, c.headerGold)),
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
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 20,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(38),
        minimumSize: const Size.square(38),
        padding: EdgeInsets.zero,
        backgroundColor: c.panel,
        foregroundColor: c.text,
        side: BorderSide(color: c.gold, width: 1.4),
      ),
      icon: Icon(icon),
    );
  }
}

/// Dua garis emas yang bergelombang di tepi bawah header.
class _GoldLines extends CustomPainter {
  _GoldLines(this.dark, this.light);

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
    final base = size.height - 24;
    paint
      ..color = dark
      ..strokeWidth = 1.1;
    wave(base, base + 19, base - 21, base + 5);
    paint
      ..color = light
      ..strokeWidth = 0.8;
    wave(base + 8, base - 5, base + 19, base - 4);
  }

  @override
  bool shouldRepaint(_GoldLines old) => old.dark != dark || old.light != light;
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
