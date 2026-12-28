import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/device/phone_design.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/relic_colors.dart';

/// Logo besar di layar Masuk. Di web ditekan untuk kembali ke home, di HP
/// hanya gambar.
class HomeLogo extends StatelessWidget {
  const HomeLogo({super.key, this.width = 300, this.onWash = false});

  final double width;

  /// Di atas cat air: tema terang memakai tulisan putih.
  final bool onWash;

  @override
  Widget build(BuildContext context) {
    final darkness = context.relic.darkness;

    Widget image(String name) => Image.asset(
      'assets/images/$name.webp',
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );

    final logo = Semantics(
      image: true,
      label: 'RN Quest Log',
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: AspectRatio(
          aspectRatio: 300 / 200,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (darkness < 1)
                image(onWash ? 'logo-masuk-biru' : 'logo-masuk-terang'),
              if (darkness > 0)
                Opacity(opacity: darkness, child: image('logo-masuk-gelap')),
            ],
          ),
        ),
      ),
    );

    if (phoneDesign) return Center(child: logo);
    return Center(
      child: Tooltip(
        message: AppLocalizations.of(context).homeLogo,
        child: Semantics(
          button: true,
          child: InkWell(onTap: () => context.go('/'), child: logo),
        ),
      ),
    );
  }
}
