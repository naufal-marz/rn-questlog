import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_background.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_shapes.dart';
import 'journey.dart';

/// Lebar isi terbesar halaman home.
const _maxWidth = 1280.0;

/// Halaman home web (Layar 00), untuk yang belum masuk akun.
///
/// Mengikuti bahasa dan tema perangkat.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: buildAppTheme(MediaQuery.platformBrightnessOf(context)),
    child: const _Home(),
  );
}

class _Home extends StatefulWidget {
  const _Home();

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  final _scroll = ScrollController();
  final _features = GlobalKey();
  final _about = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _show(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: RelicBackground()),
          Scrollbar(
            controller: _scroll,
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(
                    onFeatures: () => _show(_features),
                    onAbout: () => _show(_about),
                  ),
                  const _Hero(),
                  Padding(
                    key: _features,
                    padding: const EdgeInsets.fromLTRB(20, 56, 20, 0),
                    child: Column(
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.homeSectionTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: titleFont,
                              fontSize: MediaQuery.sizeOf(context).width < 900
                                  ? 26
                                  : 36,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: c.goldTitle,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.homeSectionSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17.5,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _maxWidth),
                      child: Journey(scroll: _scroll),
                    ),
                  ),
                  _Closing(key: _about),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onFeatures, required this.onAbout});

  final VoidCallback onFeatures;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final width = MediaQuery.sizeOf(context).width;
    final roomy = width >= 720;
    final edge = width >= 900 ? 64.0 : 16.0;

    Widget link(String label, VoidCallback onPressed, {bool bold = false}) =>
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: c.headerTitle,
            minimumSize: const Size(44, 44),
            padding: EdgeInsets.symmetric(horizontal: width < 360 ? 6 : 12),
            textStyle: TextStyle(
              fontFamily: bodyFont,
              fontSize: 16.5,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          child: Text(label),
        );

    return SizedBox(
      height: MediaQuery.paddingOf(context).top + 104,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RelicWash(),
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(edge, 12, edge, 0),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              // Logonya yang mengalah kalau sempit.
                              Flexible(
                                child: Image.asset(
                                  'assets/images/logo-header.webp',
                                  width: width >= 900 ? 212 : 150,
                                  semanticLabel: 'RN Quest Log',
                                ),
                              ),
                              if (roomy) ...[
                                SizedBox(width: width >= 900 ? 62 : 8),
                                link(l10n.homeFeatures, onFeatures),
                                link(l10n.homeAbout, onAbout),
                              ],
                            ],
                          ),
                        ),
                        // Huruf besar di layar sempit: keduanya ikut mengecil.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: width - edge * 2,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                link(
                                  l10n.signIn,
                                  () => context.go('/masuk'),
                                  bold: true,
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: () => context.go('/daftar'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: c.panel,
                                    foregroundColor: c.accent,
                                    minimumSize: const Size(64, 40),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: width < 360 ? 10 : 18,
                                    ),
                                    shape: cutCorners(
                                      10,
                                      color: c.gold,
                                      width: 1.4,
                                    ),
                                  ),
                                  child: Text(l10n.signUp),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final narrow = MediaQuery.sizeOf(context).width < 900;
    // Barisnya diatur sendiri hanya kalau tempatnya lapang.
    String lines(String text) => narrow ? text.replaceAll('\n', ' ') : text;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, narrow ? 24 : 40, 20, 0),
      child: Column(
        children: [
          Semantics(
            header: true,
            child: Text(
              lines(l10n.homeHeroTitle),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: titleFont,
                fontSize: narrow ? 34 : 58,
                height: 1.17,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            lines(l10n.homeHeroSubtitle),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: narrow ? 17 : 19,
              height: 1.42,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: 234,
            child: RelicButton(
              label: l10n.homeStart,
              onPressed: () => context.go('/daftar'),
              large: true,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sync, size: 20, color: c.goldTitle),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  l10n.homeOneAccount,
                  style: TextStyle(fontSize: 15, color: c.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          const _AppPicture(),
        ],
      ),
    );
  }
}

/// Gambar Hari Ini versi web, berisi data karangan.
class _AppPicture extends StatelessWidget {
  const _AppPicture();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final language = l10n.localeName == 'id' ? 'id' : 'en';
    final theme = Theme.of(context).brightness == Brightness.dark
        ? 'gelap'
        : 'terang';
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 850),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: c.panel,
            shadows: [BoxShadow(color: c.glow, spreadRadius: 5)],
            shape: cutCorners(22, color: c.gold, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: cutCorners(16)),
              child: AspectRatio(
                aspectRatio: 1.6,
                child: Image.asset(
                  'assets/images/home-$language-$theme.webp',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  semanticLabel: l10n.homeAppPicture,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Penutup: cat air dengan tepi atas bergelombang.
class _Closing extends StatelessWidget {
  const _Closing({super.key});

  Future<void> _openSource() => launchUrl(
    Uri.parse(AppConfig.sourceUrl),
    mode: LaunchMode.externalApplication,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 900;
    const wave = 104.0;
    final white = c.headerTitle;
    final footer = TextStyle(fontSize: 14.5, color: white);

    final source = TextButton(
      onPressed: _openSource,
      style: TextButton.styleFrom(
        foregroundColor: white,
        padding: EdgeInsets.zero,
        textStyle: const TextStyle(fontFamily: bodyFont, fontSize: 14.5),
      ),
      child: Text(l10n.homeSource),
    );
    final made = Text(l10n.homeMadeBy('Naufal Marz'), style: footer);
    final built = Text(l10n.homeBuiltWith, style: footer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cat air header yang dibalik, jadi tepi bergelombangnya di atas.
        SizedBox(
          height: wave,
          child: Transform.flip(flipY: true, child: const RelicWash()),
        ),
        ColoredBox(
          color: c.header,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  narrow ? 20 : 64,
                  8,
                  narrow ? 20 : 64,
                  20,
                ),
                child: Column(
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.homeReadyTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: titleFont,
                          fontSize: narrow ? 26 : 38,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.homeReadySubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, color: white),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 240),
                      child: RelicButton(
                        label: l10n.homeStart,
                        primary: false,
                        onPressed: () => context.go('/daftar'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.homeHaveAccount,
                          style: TextStyle(fontSize: 15, color: white),
                        ),
                        TextButton(
                          onPressed: () => context.go('/masuk'),
                          style: TextButton.styleFrom(
                            foregroundColor: white,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          child: Text(
                            l10n.signIn,
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Divider(color: white.withValues(alpha: 0.35), height: 1),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: math.min(width, _maxWidth),
                      child: Wrap(
                        alignment: narrow
                            ? WrapAlignment.center
                            : WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 24,
                        runSpacing: 4,
                        children: [made, built, source],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
