import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/relic_colors.dart';

/// Logo di layar Masuk dan Daftar versi web. Ditekan untuk kembali ke home.
class HomeLogo extends StatelessWidget {
  const HomeLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.relic.darkness < 0.5 ? 'terang' : 'gelap';
    return Center(
      child: Tooltip(
        message: AppLocalizations.of(context).homeLogo,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: () => context.go('/'),
            child: Image.asset(
              'assets/images/logo-$theme.webp',
              width: 220,
              semanticLabel: 'RN Quest Log',
            ),
          ),
        ),
      ),
    );
  }
}
