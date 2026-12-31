import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/easter_egg/egg_anchor.dart';
import '../../features/easter_egg/egg_layers.dart';
import '../l10n/app_localizations.dart';
import '../navigation/page_transitions.dart';
import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import 'relic_header.dart';
import 'relic_shapes.dart';

/// Header selebar layar di tampilan komputer: logo, judul, lalu tombolnya.
class WideHeader extends StatelessWidget {
  const WideHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.beside,
    this.actions = const [],
    this.menuWidth,
    this.smallLogo = false,
    this.onHome,
    this.eggTab,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// Di sebelah kanan judul. Mengisi ruang yang ada, misalnya kotak pencarian.
  final Widget? beside;
  final List<Widget> actions;

  /// Judulnya dimulai di tepi menu samping. Tanpa menu, judulnya di tengah.
  final double? menuWidth;

  /// Hanya lambangnya, saat menu samping diperkecil.
  final bool smallLogo;

  /// Yang terjadi saat logonya ditekan. Kosong berarti membuka Hari Ini.
  final VoidCallback? onHome;

  /// Tab yang bisa didatangi easter egg balon.
  final int? eggTab;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final logo = Tooltip(
      message: AppLocalizations.of(context).tabToday,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onHome ?? () => context.go('/hari-ini'),
          child: Image.asset(
            'assets/images/${smallLogo ? 'lambang' : 'logo'}-header.webp',
            width: smallLogo ? 42 : 196,
            semanticLabel: 'RN Quest Log',
          ),
        ),
      ),
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, action) in actions.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          action,
        ],
      ],
    );

    return SizedBox(
      height: RelicHeader.heightOf(context),
      child: Material(
        type: MaterialType.transparency,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const RelicWash(),
              if (eggTab case final tab?) ...[
                // Dipotong di tepi header: di bawahnya balon digambar di belakang
                // isi halaman.
                ClipRect(child: BalloonLayer(tab)),
                BalloonTarget(tab),
              ],
              Positioned(
                top: top,
                left: 0,
                right: 0,
                height: 62,
                child: switch (menuWidth) {
                  final width? => Row(
                    children: [
                      SizedBox(
                        width: width,
                        child: Padding(
                          padding: EdgeInsets.only(left: smallLogo ? 0 : 6),
                          child: Center(child: logo),
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: MovingPart(
                          child: LayoutBuilder(
                            builder: (context, box) => Row(
                              children: [
                                if (leading case final leading?) ...[
                                  leading,
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Row(
                                    children: [
                                      if (beside case final beside?) ...[
                                        ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: box.maxWidth * 0.22,
                                          ),
                                          child: _title(context, center: false),
                                        ),
                                        const SizedBox(width: 24),
                                        Flexible(
                                          child: EggAnchor(
                                            EggSpot.obstacle,
                                            child: beside,
                                          ),
                                        ),
                                      ] else
                                        Flexible(
                                          child: _title(context, center: false),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: box.maxWidth * 0.55,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: EggAnchor(
                                      EggSpot.obstacle,
                                      child: buttons,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                    ],
                  ),
                  null => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: NavigationToolbar(
                      leading: Center(widthFactor: 1, child: logo),
                      middle: MovingPart(child: _title(context, center: true)),
                      trailing: Center(widthFactor: 1, child: buttons),
                    ),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(BuildContext context, {required bool center}) {
    final c = context.relic;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: center ? Alignment.center : Alignment.centerLeft,
      child: EggAnchor(
        EggSpot.obstacle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: center
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            if (subtitle case final subtitle?)
              Text(
                subtitle.toUpperCase(),
                style: TextStyle(
                  color: c.headerSubtitle,
                  fontSize: 11.5,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.2,
                ),
              ),
            Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: titleFont,
                  color: c.headerTitle,
                  fontSize: 27,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol di header: bergaris tipis, atau terisi kalau paling penting.
class HeaderButton extends StatelessWidget {
  const HeaderButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.icon,
    this.height = 38,
  });

  final String label;

  /// Kalau diisi, tulisannya hanya menjadi keterangan.
  final IconData? icon;

  /// Kosong berarti belum bisa ditekan.
  final VoidCallback? onPressed;
  final bool primary;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final button = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(height, height),
        padding: EdgeInsets.symmetric(horizontal: icon == null ? 13 : 8),
        foregroundColor: primary ? c.accent : c.headerTitle,
        backgroundColor: primary
            ? c.panel
            : Colors.white.withValues(alpha: 0.08),
        side: BorderSide(
          color: primary ? c.gold : c.headerTitle.withValues(alpha: 0.6),
          width: primary ? 1.4 : 1.1,
        ),
        shape: cutCorners(8),
        textStyle: TextStyle(
          fontFamily: bodyFont,
          fontSize: 13.5,
          fontWeight: primary ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      child: icon == null ? Text(label) : Icon(icon, size: 20),
    );
    return icon == null ? button : Tooltip(message: label, child: button);
  }
}
