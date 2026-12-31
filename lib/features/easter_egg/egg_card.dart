import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import 'egg_painters.dart';

/// Kartu cerita setelah balon diketuk. Ketuk di mana saja, Esc, atau Kembali
/// menutupnya.
Future<void> showEggCard(BuildContext context) =>
    showDialog<void>(context: context, builder: (context) => const EggCard());

class EggCard extends StatelessWidget {
  const EggCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = MediaQuery.sizeOf(context).width >= 700;

    final card = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: wide ? 420 : 358),
      child: RelicPanel(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: wide ? 140 : 132,
              child: CustomPaint(painter: _Medallion(c, wide: wide)),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                l10n.eggBalloonTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: titleFont,
                  color: c.goldTitle,
                  fontSize: 22,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.eggBalloonStory,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.text, fontSize: 15, height: 1.35),
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: c.button,
                shape: cutCorners(10, color: c.gold, width: 1.4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 34,
                  vertical: 9,
                ),
                child: Text(
                  l10n.eggTitleBadge(l10n.eggTitleName),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: c.onButton,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              kIsWeb ? l10n.eggClickClose : l10n.eggTapClose,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      onTapHint: l10n.close,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.85, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                builder: (_, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Material(type: MaterialType.transparency, child: card),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Balon di dalam bingkai segi delapan.
class _Medallion extends CustomPainter {
  _Medallion(this.colors, {required this.wide});

  final RelicColors colors;
  final bool wide;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final centre = size.center(Offset.zero);
    final [outer, frame, inner] = wide
        ? [70.0, 63.0, 55.0]
        : [66.0, 60.0, 52.0];
    Paint fill(Color color) => Paint()..color = color;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(octagon(centre, outer), fill(c.glow))
      ..drawPath(octagon(centre, frame), fill(c.panel))
      ..drawPath(octagon(centre, frame), line(c.gold, 1.7))
      ..drawPath(octagon(centre, inner), fill(c.glow))
      ..drawPath(octagon(centre, inner), line(c.accentSoft, 1.2));
    final scale = wide ? 1.2 : 1.15;
    paintBalloon(
      canvas,
      c,
      at: centre - Offset(0, 11 * scale),
      scale: scale,
      degrees: 5,
    );
  }

  @override
  bool shouldRepaint(_Medallion old) =>
      old.colors != colors || old.wide != wide;
}
