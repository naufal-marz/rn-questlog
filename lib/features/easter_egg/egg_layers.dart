import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import 'egg_painters.dart';
import 'egg_rules.dart';
import 'egg_scene.dart';
import 'egg_state.dart';

/// Balon yang sedang tampil di [tab], kalau ada.
EggScene? _balloonOn(WidgetRef ref, int tab) {
  final scene = ref.watch(eggSceneProvider);
  return scene != null && scene.egg == Egg.balloon && scene.tab == tab
      ? scene
      : null;
}

/// Gambar balon selebar halaman. Dipasang dua kali: di belakang isi halaman,
/// dan di header di bawah judul serta tombolnya.
class BalloonLayer extends ConsumerWidget {
  const BalloonLayer(this.tab, {super.key});

  final int tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = _balloonOn(ref, tab);
    if (scene == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _BalloonPainter(scene, context.relic),
      ),
    );
  }
}

class _BalloonPainter extends CustomPainter {
  _BalloonPainter(this.scene, this.colors) : super(repaint: scene);

  final EggScene scene;
  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final (:at, :angle) = scene.balloon;
    // Membesar sebentar saat diketuk.
    final grow = switch (scene.tappedAt) {
      final tapped? =>
        0.2 *
            math.sin(math.pi / 2 * ((scene.time - tapped) / 0.18).clamp(0, 1)),
      null => 0.0,
    };
    paintBalloon(
      canvas,
      colors,
      at: at,
      scale: scene.scale * (1 + grow),
      degrees: angle,
      opacity: scene.fade,
    );
  }

  @override
  bool shouldRepaint(_BalloonPainter old) =>
      old.scene != scene || old.colors != colors;
}

/// Tempat mengetuk balon di header. Judul dan tombol berada di atasnya.
class BalloonTarget extends ConsumerWidget {
  const BalloonTarget(this.tab, {super.key});

  final int tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = _balloonOn(ref, tab);
    if (scene == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: scene,
      builder: (context, _) {
        final centre = scene.balloonCentre;
        final size = math.max(48.0, 48 * scene.scale);
        return Stack(
          children: [
            if (scene.tappedAt == null)
              Positioned(
                left: centre.dx - size / 2,
                top: centre.dy - size / 2,
                width: size,
                height: size,
                child: Semantics(
                  button: true,
                  label: AppLocalizations.of(context).eggBalloonTitle,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: scene.tap,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Ketukan pada balon yang terlihat di antara isi halaman. Tombol dan kartu
/// yang bisa diketuk di atasnya selalu menang.
class BalloonCatcher extends ConsumerWidget {
  const BalloonCatcher(this.tab, {super.key, required this.child});

  final int? tab;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = tab == null ? null : _balloonOn(ref, tab!);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTapUp: scene == null
          ? null
          : (details) {
              if (scene.hits(details.globalPosition)) scene.tap();
            },
      child: child,
    );
  }
}
