import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';

/// Motif pusaran yang diulang ke segala arah. Gambarnya satu dan diwarnai saat
/// dipakai, jadi ikut berubah halus saat tema berganti.
DecorationImage relicMotif(
  Color color, {
  AlignmentGeometry alignment = Alignment.topLeft,
}) => DecorationImage(
  image: const AssetImage('assets/images/motif-pusaran.png'),
  scale: 3,
  repeat: ImageRepeat.repeat,
  alignment: alignment,
  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
);

/// Latar semua layar.
class RelicBackground extends StatelessWidget {
  const RelicBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.background,
          image: relicMotif(c.motif),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
