import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Label kecil biru muda, misalnya "Bertahap" atau nama questline.
class RelicTag extends StatelessWidget {
  const RelicTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.glow,
        shape: cutCorners(6, color: c.accentSoft, width: 1.1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Color.lerp(c.accent, c.text, 0.35),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
