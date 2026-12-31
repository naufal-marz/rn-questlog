import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import 'egg_painters.dart';

/// Gelar di layar Karakter: balon kecil dan namanya. [onHeader] untuk header HP.
class EggTitle extends StatelessWidget {
  const EggTitle({super.key, this.onHeader = false});

  final bool onHeader;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final size = onHeader ? 14.0 : 16.0;
    final height = MediaQuery.textScalerOf(context).scale(size) * 1.25;
    return Semantics(
      label: l10n.eggTitleBadge(l10n.eggTitleName),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomPaint(
            size: Size(height * 0.65, height * 1.1),
            painter: BalloonIcon(c),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l10n.eggTitleName,
              style: TextStyle(
                color: onHeader ? c.headerSubtitle : c.textSecondary,
                fontSize: size,
                height: 1.25,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
