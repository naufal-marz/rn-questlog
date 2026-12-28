import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Gerakan lima gambar perkenalan. Dipakai halaman home web, dan nanti
/// perkenalan di Android.
///
/// Waktunya dalam detik. Tanpa [IntroMotion] di atasnya, semua bagian langsung
/// tampil utuh.
class IntroMotion extends InheritedWidget {
  const IntroMotion({super.key, required this.animation, required super.child});

  /// Dari 0 sampai 1, sepanjang [duration].
  final Animation<double> animation;

  static const duration = Duration(seconds: 2);

  /// Bagian ke-[order] mulai masuk pada detik ini.
  static double startOf(int order) => 0.05 + 0.065 * order;

  static Animation<double>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IntroMotion>()?.animation;

  @override
  bool updateShouldNotify(IntroMotion old) => old.animation != animation;
}

/// Kemajuan gerak yang mulai pada detik [start] selama [length] detik.
class Drawn extends StatelessWidget {
  const Drawn({
    super.key,
    required this.start,
    this.length = 0.6,
    this.curve = Curves.easeInOut,
    required this.builder,
  });

  final double start;
  final double length;
  final Curve curve;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) {
    final animation = IntroMotion.of(context);
    if (animation == null) return builder(context, 1);
    final total = IntroMotion.duration.inMilliseconds / 1000;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = (animation.value * total - start) / length;
        return builder(context, curve.transform(t.clamp(0.0, 1.0)));
      },
    );
  }
}

/// Satu bagian yang masuk sambil memudar. Biasanya naik sedikit; [pop]
/// membesar dari kecil.
class Piece extends StatelessWidget {
  const Piece(
    this.order, {
    super.key,
    this.from = const Offset(0, 20),
    this.pop = false,
    required this.child,
  });

  final int order;
  final Offset from;
  final bool pop;
  final Widget child;

  @override
  Widget build(BuildContext context) => Drawn(
    start: IntroMotion.startOf(order),
    length: 0.42,
    curve: Curves.linear,
    builder: (context, t) {
      final moved = Curves.easeOutCubic.transform(t);
      return Opacity(
        opacity: math.min(1, moved),
        // Pembaca layar membacanya sejak awal.
        alwaysIncludeSemantics: true,
        child: pop
            ? Transform.scale(
                scale: 0.72 + 0.28 * Curves.easeOutBack.transform(t),
                child: child,
              )
            : Transform.translate(offset: from * (1 - moved), child: child),
      );
    },
  );
}
