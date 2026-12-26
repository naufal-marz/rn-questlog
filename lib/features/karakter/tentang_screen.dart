import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config/app_config.dart';
import '../../core/device/phone_design.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_badge.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import 'account_page.dart';
import 'settings_parts.dart';
import 'web_address.dart';

/// Layar 17-3 Tentang Aplikasi. Di komputer terbagi dua: logo di kiri.
class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key, this.webUrl = AppConfig.webUrl});

  final String webUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = wideLayout(context);
    final details = _Details(webUrl: phoneDesign ? webUrl : '', wide: wide);
    return RelicPage(
      tab: wide ? 3 : null,
      wide: const WidePage(maxWidth: 1120),
      title: l10n.aboutApp,
      leading: RelicRoundButton(
        icon: Icons.chevron_left,
        tooltip: l10n.back,
        onPressed: () => backToCharacter(context),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: wide
              ? Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Row(
                    children: [
                      const Expanded(child: _Logo(width: 440)),
                      const SizedBox(width: 40),
                      Expanded(child: details),
                    ],
                  ),
                )
              : Column(
                  children: [
                    const SizedBox(height: 16),
                    const _Logo(width: 300),
                    const SizedBox(height: 20),
                    details,
                  ],
                ),
        ),
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    Widget art(String theme) => Image.asset(
      'assets/images/logo-$theme.webp',
      width: width,
      excludeFromSemantics: true,
    );
    return Column(
      children: [
        Semantics(
          label: 'RN Quest Log',
          image: true,
          child: Stack(
            children: [
              Opacity(opacity: 1 - c.darkness, child: art('terang')),
              Opacity(opacity: c.darkness, child: art('gelap')),
            ],
          ),
        ),
        const SizedBox(height: 18),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.glow,
            shape: cutCorners(8, color: c.accentSoft, width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              l10n.versionLabel(AppConfig.version),
              style: TextStyle(
                color: c.accent,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.webUrl, required this.wide});

  /// Kosong berarti barisnya tidak tampil.
  final String webUrl;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final align = wide ? TextAlign.start : TextAlign.center;
    final rows = [
      SettingsRow(
        badge: const RelicBadge.icon(Icons.edit_outlined),
        title: l10n.madeBy,
        value: 'Naufal Marz',
      ),
      if (webUrl.isNotEmpty)
        SettingsRow(
          badge: const RelicBadge.icon(Icons.language),
          title: l10n.webVersion,
          value: shortAddress(webUrl),
          end: Icons.open_in_new,
          onTap: () => openAddress(context, webUrl),
        ),
      SettingsRow(
        badge: const RelicBadge.icon(Icons.code),
        title: l10n.sourceCode,
        value: 'GitHub',
        end: Icons.open_in_new,
        onTap: () => openAddress(context, AppConfig.sourceUrl),
      ),
      SettingsRow(
        badge: const RelicBadge.icon(Icons.description_outlined),
        title: l10n.licences,
        end: Icons.chevron_right,
        onTap: () => showLicensePage(
          context: context,
          applicationName: 'RN Quest Log',
          applicationVersion: AppConfig.version,
          useRootNavigator: true,
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.aboutLead,
          textAlign: align,
          style: wide
              ? TextStyle(
                  fontFamily: titleFont,
                  color: c.goldTitle,
                  fontSize: 27,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                )
              : TextStyle(
                  color: c.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.aboutBody,
          textAlign: align,
          style: TextStyle(color: c.textSecondary, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 22),
        RelicPanel(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) Divider(height: 7, indent: 46, color: c.divider),
                row,
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.madeWith,
          textAlign: align,
          style: TextStyle(color: c.textSecondary, fontSize: 13),
        ),
      ],
    );
  }
}

/// Lisensi huruf yang dipakai. Lisensi paket Flutter sudah terdaftar sendiri.
void registerFontLicences() => LicenseRegistry.addLicense(() async* {
  for (final (font, file) in const [
    ('Cinzel', 'Cinzel-OFL.txt'),
    ('Roboto Condensed', 'RobotoCondensed-OFL.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString('assets/fonts/$file'));
  }
});
