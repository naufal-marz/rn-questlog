import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_shapes.dart';

/// Membuka lembar bawah. Bisa ditutup dengan digeser turun atau mengetuk
/// bagian yang redup. Isinya naik sendiri saat keyboard terbuka.
Future<T?> showRelicSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  constraints: const BoxConstraints(maxWidth: 560),
  sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (context) => _RelicSheet(child: Builder(builder: builder)),
);

class _RelicSheet extends StatelessWidget {
  const _RelicSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _SheetPainter(c.panel, c.gold, c.goldPale),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  _SheetPainter(this.fill, this.gold, this.pale);

  final Color fill;
  final Color gold;
  final Color pale;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;

    final edge = Path()
      ..moveTo(0, h)
      ..lineTo(0, 14)
      ..lineTo(14, 0)
      ..lineTo(w - 14, 0)
      ..lineTo(w, 14)
      ..lineTo(w, h);
    canvas
      ..drawPath(edge, Paint()..color = fill)
      ..drawPath(edge, line(gold, 1.6))
      ..drawPath(
        Path()
          ..moveTo(4, 17)
          ..lineTo(16, 5)
          ..lineTo(w - 16, 5)
          ..lineTo(w - 4, 17),
        line(pale, 1),
      )
      // Pegangan untuk menggeser.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w / 2 - 20, 12, 40, 4),
          const Radius.circular(2),
        ),
        Paint()..color = pale,
      );
    paintScroll(canvas, const Offset(9, 9), gold);
    paintScroll(canvas, Offset(w - 9, 9), gold, flipX: true);
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.fill != fill || old.gold != gold || old.pale != pale;
}
