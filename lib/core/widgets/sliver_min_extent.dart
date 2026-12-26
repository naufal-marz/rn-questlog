import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Membuat [sliver] setinggi paling sedikit [extent], walau isinya pendek.
class SliverMinExtent extends SingleChildRenderObjectWidget {
  const SliverMinExtent({
    super.key,
    required this.extent,
    required Widget sliver,
  }) : super(child: sliver);

  final double extent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMinExtent(extent);

  @override
  void updateRenderObject(
    BuildContext context,
    // Tipe render object-nya memang hanya dipakai di file ini.
    // ignore: library_private_types_in_public_api
    _RenderMinExtent renderObject,
  ) => renderObject.extent = extent;
}

class _RenderMinExtent extends RenderProxySliver {
  _RenderMinExtent(this._extent);

  double _extent;
  set extent(double value) {
    if (value == _extent) return;
    _extent = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    final own = child!.geometry!;
    if (own.scrollExtent >= _extent || own.scrollOffsetCorrection != null) {
      geometry = own;
      return;
    }
    final shown = calculatePaintOffset(constraints, from: 0, to: _extent);
    geometry = SliverGeometry(
      scrollExtent: _extent,
      paintExtent: shown,
      maxPaintExtent: _extent,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: _extent),
      hasVisualOverflow: own.hasVisualOverflow || shown < _extent,
    );
  }
}
