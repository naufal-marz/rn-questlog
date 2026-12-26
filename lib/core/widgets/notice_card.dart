import 'package:flutter/material.dart';

import '../theme/relic_colors.dart';
import 'relic_badge.dart';
import 'relic_shapes.dart';

/// Kartu pemberitahuan biru muda dengan tombol kecil di kanan. Seluruh kartunya
/// bisa ditekan.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.button,
    required this.onTap,
    this.primary = true,
  });

  final IconData icon;
  final String title;
  final String body;

  /// Tulisan tombolnya.
  final String button;
  final VoidCallback onTap;

  /// Tombolnya berwarna penuh. Dimatikan kalau di layarnya sudah ada tombol
  /// utama lain.
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      button: true,
      child: Material(
        color: c.glow,
        shape: cutCorners(12, color: c.accentSoft, width: 1.4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: [
                RelicBadge.icon(icon),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 15.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        body,
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: primary ? c.button : c.panel,
                    shape: cutCorners(8, color: c.gold, width: 1.3),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      button,
                      style: TextStyle(
                        color: primary ? c.onButton : c.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
