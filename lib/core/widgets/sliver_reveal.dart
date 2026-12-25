import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'fold.dart';

/// Membuka dan menutup [sliver] dari bawah sambil memudar. Isi di bawahnya ikut
/// bergeser. Selama tertutup, isinya tidak dibuat.
class SliverReveal extends StatelessWidget {
  const SliverReveal({super.key, required this.open, required this.sliver});

  final bool open;
  final Widget sliver;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 1 : 0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : foldTime,
    curve: Curves.easeInOut,
    builder: (_, t, child) => _Reveal(
      t: t,
      sliver: open || t > 0
          ? SliverOpacity(opacity: t, sliver: child)
          : const SliverToBoxAdapter(),
    ),
    child: sliver,
  );
}

class _Reveal extends SingleChildRenderObjectWidget {
  const _Reveal({required this.t, required Widget sliver})
    : super(child: sliver);

  final double t;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReveal(t);

  @override
  void updateRenderObject(BuildContext context, _RenderReveal renderObject) =>
      renderObject.t = t;
}

/// Isinya disusun seperti biasa, lalu hanya bagian atasnya yang dihitung.
class _RenderReveal extends RenderProxySliver {
  _RenderReveal(this._t);

  double _t;
  set t(double value) {
    if (value == _t) return;
    _t = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    final full = child!.geometry!;
    if (_t >= 1 || full.scrollOffsetCorrection != null) {
      geometry = full;
      return;
    }
    final extent = full.scrollExtent * _t;
    final shown = math.min(
      full.paintExtent,
      math.max(0.0, extent - constraints.scrollOffset),
    );
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintExtent: shown,
      maxPaintExtent: extent,
      cacheExtent: math.max(shown, math.min(full.cacheExtent, extent)),
      hasVisualOverflow: true,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_t >= 1) {
      layer = null;
      return super.paint(context, offset);
    }
    if (geometry!.paintExtent <= 0) return;
    // Sampingnya dilonggarkan untuk ukiran sudut panel.
    context.pushClipRect(
      needsCompositing,
      offset,
      Rect.fromLTRB(
        -20,
        0,
        constraints.crossAxisExtent + 20,
        geometry!.paintExtent,
      ),
      super.paint,
    );
  }
}
