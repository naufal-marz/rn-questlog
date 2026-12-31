import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../features/easter_egg/egg_anchor.dart';
import '../../features/easter_egg/egg_layers.dart';
import '../device/phone_design.dart';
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
    this.eggTab,
    this.note,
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

  /// Menggantikan judulnya, misalnya kotak pencarian. Ukurannya tetap.
  final Widget? middle;

  /// Tab yang bisa didatangi easter egg balon.
  final int? eggTab;

  /// Baris di bawah judul. Headernya lebih tinggi [noteExtent].
  final Widget? note;

  static const noteExtent = 20.0;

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
    final extra = note == null ? 0.0 : noteExtent;
    final height = heightOf(context) + extra - 30 * small + pull;

    final header = SizedBox(
      height: height,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RelicWash(shrink: small),
            if (eggTab case final tab?) ...[
              // Dipotong di tepi header: di bawahnya balon digambar di belakang
              // isi halaman.
              ClipRect(child: BalloonLayer(tab)),
              BalloonTarget(tab),
            ],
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
              height: 60 + extra,
              child: _ButtonShrink(
                shrink: small,
                child: CustomMultiChildLayout(
                  delegate: _HeaderRow(small, middle != null),
                  children: [
                    if (leading case final leading?)
                      LayoutId(
                        id: _Slot.leading,
                        child: EggAnchor(EggSpot.obstacle, child: leading),
                      ),
                    if (trailing case final trailing?)
                      LayoutId(
                        id: _Slot.trailing,
                        child: EggAnchor(EggSpot.obstacle, child: trailing),
                      ),
                    LayoutId(
                      id: _Slot.middle,
                      child: switch (middle) {
                        final middle? => EggAnchor(
                          EggSpot.obstacle,
                          child: middle,
                        ),
                        null => MovingPart(child: _title(c)),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return eggTab == null ? header : EggAnchor(EggSpot.header, child: header);
  }

  /// Judul yang panjang mengecil sedikit, lalu dipotong dengan titik-titik.
  Widget _title(RelicColors c) => LayoutBuilder(
    builder: (context, box) => FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: box.maxWidth / 0.7),
        child: EggAnchor(EggSpot.obstacle, child: _titleLines(c)),
      ),
    ),
  );

  Widget _titleLines(RelicColors c) {
    // Judul besar mengecil sampai 20. Judul yang sudah kecil tetap.
    final smallSize = math.min(titleSize, 20.0);
    return Column(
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: titleFont,
              color: c.headerTitle,
              fontSize: titleSize + (smallSize - titleSize) * shrink,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?note,
      ],
    );
  }
}

enum _Slot { leading, middle, trailing }

/// Tombol di tepi kiri dan kanan, judul di antaranya. Saat headernya pendek,
/// judulnya bergeser dari tengah ke kiri, tepat di sebelah tombol kiri.
class _HeaderRow extends MultiChildLayoutDelegate {
  _HeaderRow(this.shrink, this.box);

  final double shrink;

  /// Isinya kotak, misalnya pencarian, yang memakai seluruh sisa lebarnya.
  final bool box;

  static const _gap = 8.0;

  @override
  void performLayout(Size size) {
    Size side(_Slot slot, {required bool right}) {
      if (!hasChild(slot)) return Size.zero;
      final child = layoutChild(slot, BoxConstraints.loose(size));
      positionChild(
        slot,
        Offset(
          right ? size.width - child.width : 0,
          (size.height - child.height) / 2,
        ),
      );
      return child;
    }

    final left = side(_Slot.leading, right: false).width;
    final right = side(_Slot.trailing, right: true).width;
    // Gambar tombolnya mengecil, area sentuhnya tidak. Jadi judul yang pendek
    // boleh sedikit masuk ke area sentuh itu.
    final start = left == 0 ? 0.0 : left + _gap - 14 * shrink;
    final end = size.width - (right == 0 ? 0 : right + _gap);
    if (box) {
      final from = left == 0 ? 0.0 : left + _gap;
      final child = layoutChild(
        _Slot.middle,
        BoxConstraints(
          minWidth: math.max(0, end - from),
          maxWidth: math.max(0, end - from),
          maxHeight: size.height,
        ),
      );
      positionChild(
        _Slot.middle,
        Offset(from, (size.height - child.height) / 2),
      );
      return;
    }
    final child = layoutChild(
      _Slot.middle,
      BoxConstraints(
        maxWidth: math.max(0, end - start),
        maxHeight: size.height,
      ),
    );
    final centered = math.max(
      start,
      math.min((size.width - child.width) / 2, end - child.width),
    );
    positionChild(
      _Slot.middle,
      Offset(
        centered + (start - centered) * shrink,
        (size.height - child.height) / 2,
      ),
    );
  }

  @override
  bool shouldRelayout(_HeaderRow old) => old.shrink != shrink || old.box != box;
}

/// Seberapa kecil header menurut jarak gulir: penuh setelah 90 dp.
double headerShrink(double offset) =>
    Curves.easeInOut.transform((offset / 90).clamp(0.0, 1.0));

/// Untuk halaman yang isinya digulir sendiri di bawah header: memberi tahu
/// [builder] seberapa kecil headernya. [page] berubah saat isinya berganti,
/// supaya headernya besar lagi.
class ShrinkOnScroll extends StatefulWidget {
  const ShrinkOnScroll({super.key, this.page, required this.builder});

  final Object? page;
  final Widget Function(BuildContext context, ValueListenable<double> shrink)
  builder;

  @override
  State<ShrinkOnScroll> createState() => _ShrinkOnScrollState();
}

class _ShrinkOnScrollState extends State<ShrinkOnScroll> {
  final _shrink = ValueNotifier<double>(0);

  @override
  void didUpdateWidget(ShrinkOnScroll old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _shrink.value = 0;
      });
    }
  }

  @override
  void dispose() {
    _shrink.dispose();
    super.dispose();
  }

  bool _track(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      _shrink.value = phoneDesign ? headerShrink(metrics.pixels) : 0;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _track(n.metrics, n.depth),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (n) => _track(n.metrics, n.depth),
          child: widget.builder(context, _shrink),
        ),
      );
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
