import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/relic_colors.dart';
import '../relic_background.dart';
import '../relic_header.dart';
import '../relic_progress_line.dart';

/// Loading satu layar penuh: logo dan garis cahaya. Dipakai saat belum ada
/// yang bisa ditampilkan sama sekali.
///
/// Susunannya sama dengan loading di web/index.html, supaya di web keduanya
/// terlihat menyambung.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({
    super.key,
    this.progress,
    this.done = false,
    this.showLogo = true,
    this.start = 0,
    this.art,
    this.line = true,
    this.label,
  });

  /// Pengganti gambar logo, dipakai layar pembuka. Ukurannya sama.
  final Widget Function(double width)? art;

  /// `false` menyembunyikan garis cahayanya.
  final bool line;

  /// Bacaan untuk pembaca layar. Tanpa ini, "Memuat".
  final String? label;

  /// Bagian data yang sudah diunduh, 0 sampai 1. Kosong kalau belum diketahui.
  final double? progress;

  /// Garisnya dipenuhi sebelum layar ini memudar.
  final bool done;

  /// `false` menampilkan latarnya saja.
  final bool showLogo;

  /// Tempat garisnya mulai, 0 sampai 1.
  final double start;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      label: label ?? AppLocalizations.of(context).loading,
      child: LayoutBuilder(
        builder: (context, box) {
          final Size(width: w, height: h) = box.biggest;
          final wide = w >= 700;
          final logo = math.min(
            wide ? 420.0 : 338.0,
            math.min(w - 40, h * 0.62),
          );
          final logoHeight = logo * 763 / 1056;
          final center = h * 0.475;
          final lineWidth = wide ? 180.0 : 132.0;
          final washTop = wide ? -18.0 : -38.0;

          Widget themed(String theme) =>
              Image.asset('assets/images/logo-$theme.webp', width: logo);

          return Stack(
            children: [
              const Positioned.fill(child: RelicBackground()),
              Positioned.fill(
                child: CustomPaint(painter: _ClearCenter(c.background)),
              ),
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: showLogo ? 1 : 0,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  child: !showLogo
                      ? null
                      : Stack(
                          children: [
                            Positioned(
                              top: washTop,
                              left: 0,
                              right: 0,
                              height: 126,
                              child: const RelicWash(),
                            ),
                            Positioned(
                              bottom: washTop,
                              left: 0,
                              right: 0,
                              height: 126,
                              child: const RotatedBox(
                                quarterTurns: 2,
                                child: RelicWash(),
                              ),
                            ),
                            Positioned(
                              left: (w - logo) / 2,
                              top: center - logoHeight / 2,
                              child:
                                  art?.call(logo) ??
                                  Stack(
                                    children: [
                                      if (c.darkness < 1) themed('terang'),
                                      if (c.darkness > 0)
                                        Opacity(
                                          opacity: c.darkness,
                                          child: themed('gelap'),
                                        ),
                                    ],
                                  ),
                            ),
                            if (line)
                              Positioned(
                                left: (w - lineWidth) / 2,
                                width: lineWidth,
                                top:
                                    center +
                                    logoHeight / 2 +
                                    (wide ? 48 : 56) -
                                    7,
                                child: _CreepingLine(
                                  progress: progress,
                                  done: done,
                                  start: start,
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// [LoadingScreen] yang memudar masuk dan keluar di atas halaman. Awalnya hanya
/// latar, lalu logonya menyusul kalau [showLogo]. Sebelum memudar keluar,
/// garisnya dipenuhi dulu.
class LoadingCover extends StatefulWidget {
  const LoadingCover({
    super.key,
    required this.visible,
    required this.showLogo,
    this.progress,
    this.start = 0,
  });

  final bool visible;
  final bool showLogo;
  final double start;
  final double? progress;

  @override
  State<LoadingCover> createState() => _LoadingCoverState();
}

class _LoadingCoverState extends State<LoadingCover>
    with SingleTickerProviderStateMixin {
  static const _exit = Duration(milliseconds: 500);
  static const _quickExit = Duration(milliseconds: 200);

  /// Tetap `true` selama memudar keluar.
  late var _logo = widget.showLogo;

  late final _shown = AnimationController(
    vsync: this,
    value: widget.visible ? 1 : 0,
    duration: const Duration(milliseconds: 200),
    reverseDuration: _exit,
  )..addStatusListener((_) => setState(() {}));

  late final _opacity = CurvedAnimation(
    parent: _shown,
    curve: Curves.easeInOut,
    // Separuh pertama waktu keluar dipakai untuk memenuhi garis.
    reverseCurve: const Interval(0, 0.5, curve: Curves.easeInOut),
  );

  @override
  void didUpdateWidget(LoadingCover old) {
    super.didUpdateWidget(old);
    if (widget.visible) _logo = widget.showLogo;
    if (widget.visible == old.visible) return;
    if (widget.visible) {
      _shown.forward();
    } else {
      // Tanpa logo, tidak ada garis yang perlu dipenuhi.
      _shown
        ..reverseDuration = _logo ? _exit : _quickExit
        ..reverse();
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_shown.isDismissed) return const SizedBox.shrink();
    return IgnorePointer(
      ignoring: !widget.visible,
      child: FadeTransition(
        opacity: _opacity,
        child: LoadingScreen(
          progress: widget.progress,
          done: !widget.visible,
          showLogo: _logo,
          start: widget.start,
        ),
      ),
    );
  }
}

/// Garis yang tidak pernah mundur. Kalau kemajuannya belum diketahui, garisnya
/// merayap pelan sampai sekitar 90%.
class _CreepingLine extends StatefulWidget {
  const _CreepingLine({
    required this.progress,
    required this.done,
    required this.start,
  });

  final double? progress;
  final bool done;
  final double start;

  @override
  State<_CreepingLine> createState() => _CreepingLineState();
}

class _CreepingLineState extends State<_CreepingLine>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final _value = ValueNotifier<double>(widget.start);

  /// Lama merayap yang sudah terwakili oleh [_CreepingLine.start].
  late final _head = -4 * math.log(1 - math.min(widget.start / 0.9, 0.99));
  var _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final seconds = _head + elapsed.inMicroseconds / 1e6;
    final goal = widget.done
        ? 1.0
        : widget.progress ?? 0.9 * (1 - math.exp(-seconds / 4));
    if (goal > _value.value) {
      _value.value += (goal - _value.value) * (1 - math.exp(-dt / 0.08));
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return RepaintBoundary(
      child: ValueListenableBuilder(
        valueListenable: _value,
        builder: (_, value, _) => CustomPaint(
          size: const Size(double.infinity, 14),
          painter: RelicLinePainter(c, value),
        ),
      ),
    );
  }
}

/// Mengosongkan motif di sekitar logo. Motifnya hanya samar di tepi layar.
class _ClearCenter extends CustomPainter {
  _ClearCenter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.48),
      width: size.width * 1.24,
      height: size.height * 0.84,
    );
    canvas
      ..save()
      ..translate(area.center.dx, area.center.dy)
      ..scale(area.width / 2, area.height / 2)
      ..drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0.35, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ClearCenter old) => old.color != color;
}
