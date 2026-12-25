import 'package:flutter/material.dart';

import '../device/wide_layout.dart';

/// Berdampingan di tampilan komputer, tersusun ke bawah di layar lain.
class TwoColumns extends StatelessWidget {
  const TwoColumns({
    super.key,
    required this.left,
    required this.right,
    this.gap = 18,
  });

  final Widget left;
  final Widget right;

  /// Jarak saat tersusun ke bawah.
  final double gap;

  @override
  Widget build(BuildContext context) => wideLayout(context)
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 26),
            Expanded(child: right),
          ],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            left,
            SizedBox(height: gap),
            right,
          ],
        );
}
