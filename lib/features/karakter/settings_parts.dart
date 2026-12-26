import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_badge.dart';

/// Judul lembar bawah, dengan tombol tutup di kanan.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: TextStyle(
                fontFamily: titleFont,
                color: c.goldTitle,
                fontSize: 21,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context).close,
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.close, color: c.text),
        ),
      ],
    );
  }
}

/// Satu baris menu atau keterangan: lambang, nama, isinya, lalu tandanya.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.badge,
    required this.title,
    this.value,
    this.below = false,
    this.end,
    this.onTap,
  });

  final RelicBadge badge;
  final String title;
  final String? value;

  /// Isinya di bawah namanya, bukan di kanan.
  final bool below;

  /// Tanda di ujung kanan, misalnya panah.
  final IconData? end;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final name = Text(
      title,
      style: TextStyle(
        color: c.text,
        fontSize: 15.5,
        height: 1.25,
        fontWeight: FontWeight.w600,
      ),
    );
    final info = value == null
        ? null
        : Text(
            value!,
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 13,
              height: 1.25,
            ),
          );
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: Row(
                  children: [
                    badge,
                    const SizedBox(width: 12),
                    if (below)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [name, ?info],
                        ),
                      )
                    else ...[
                      // Berdampingan kalau muat. Kalau tidak, isinya turun.
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          children: [name, ?info],
                        ),
                      ),
                    ],
                    if (end != null) ...[
                      const SizedBox(width: 8),
                      Icon(end, size: 20, color: c.goldTitle),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
