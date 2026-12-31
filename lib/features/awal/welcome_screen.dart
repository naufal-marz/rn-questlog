import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/device/phone_design.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/navigation/router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_background.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../akun/auth_repository.dart';
import '../akun/widgets/account_page.dart';
import '../hari/daily_log_repository.dart';
import '../karakter/level_emblem.dart';
import 'first_open.dart';

/// Layar 3 Selamat Datang, sekali saja sesudah mendaftar.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key, this.webUrl = AppConfig.webUrl});

  final String webUrl;

  /// Ke Hari Ini, lalu halaman pilihannya dibuka di atasnya.
  Future<void> _go(WidgetRef ref, String? page) async {
    final router = ref.read(routerProvider);
    final logs = ref.read(dailyLogRepositoryProvider.future);
    ref.read(welcomePendingProvider.notifier).set(false);
    router.go('/hari-ini');
    if (page == null) return;
    await WidgetsBinding.instance.endOfFrame;
    unawaited(router.push(page));
    if (page != '/rencana-hari') return;
    // Supaya panduan hariannya tidak terbuka sekali lagi.
    try {
      await (await logs).open(today(), plan: true);
    } on Object catch (error) {
      debugPrint('Selamat Datang: $error');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final name = ref.watch(authRepositoryProvider).characterName?.trim() ?? '';
    final level = '${l10n.levelWord} 1 · Novice';
    final hello = name.isEmpty
        ? l10n.welcomeHelloPlain
        : l10n.welcomeHello(name);

    final title = Semantics(
      header: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          hello,
          maxLines: 1,
          style: TextStyle(
            fontFamily: titleFont,
            fontSize: wide ? 36 : 28,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: c.goldTitle,
          ),
        ),
      ),
    );
    final story = Text(
      l10n.welcomeStory,
      textAlign: TextAlign.center,
      style: TextStyle(color: c.text, fontSize: 16, height: 22 / 16),
    );
    final choices = [
      RelicSectionTitle(l10n.welcomeWhere),
      SizedBox(height: wide ? 20 : 12),
      _Choice(
        icon: Icons.checklist,
        title: l10n.welcomePlanTitle,
        text: l10n.welcomePlanText,
        primary: true,
        wide: wide,
        onTap: () => _go(ref, '/rencana-hari'),
      ),
      SizedBox(height: wide ? 22 : 14),
      _Choice(
        icon: Icons.lightbulb_outline,
        title: l10n.questBoardFrom,
        text: l10n.welcomeBoardText,
        primary: false,
        wide: wide,
        onTap: () => _go(ref, '/papan-quest'),
      ),
    ];
    final later = Center(
      child: TextButton(
        onPressed: () => _go(ref, null),
        style: TextButton.styleFrom(minimumSize: const Size(96, 48)),
        child: Text(
          l10n.reminderNotNow,
          style: TextStyle(
            color: c.textSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: c.textSecondary,
          ),
        ),
      ),
    );

    final Widget page;
    if (wide) {
      page = AccountPage(
        panelHeight: 632,
        panelWidth: 560,
        header: const SizedBox.shrink(),
        side: (width) => Padding(
          padding: const EdgeInsets.only(bottom: 42),
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Emblem(size: 224, lines: 380),
                const SizedBox(height: 36),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      maxLines: 1,
                      style: const TextStyle(
                        fontFamily: titleFont,
                        fontSize: 36,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Text(
                  level,
                  style: TextStyle(color: c.headerGold, fontSize: 16.5),
                ),
              ],
            ),
          ),
        ),
        children: [
          const SizedBox(height: 45),
          title,
          const SizedBox(height: 6),
          story,
          const SizedBox(height: 47),
          ...choices,
          const SizedBox(height: 79),
          later,
          const SizedBox(height: 12),
        ],
      );
    } else {
      page = Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            const RelicBackground(),
            LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Stack(
                    children: [
                      const Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 124,
                        child: RelicWash(),
                      ),
                      Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: 390,
                            minHeight: box.maxHeight,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 21),
                            // "Nanti saja" menempel di bawah kalau layarnya
                            // cukup tinggi.
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 128),
                                    const Center(
                                      child: _Emblem(size: 172, lines: 270),
                                    ),
                                    Transform.translate(
                                      offset: const Offset(0, -4),
                                      child: Center(child: _Plate(level)),
                                    ),
                                    const SizedBox(height: 9),
                                    title,
                                    const SizedBox(height: 3),
                                    story,
                                    const SizedBox(height: 29),
                                    ...choices,
                                    // Alamat web hanya ditawarkan di Android.
                                    if (phoneDesign && webUrl.isNotEmpty) ...[
                                      const SizedBox(height: 18),
                                      _WebRow(webUrl),
                                    ],
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 16,
                                    bottom: 30,
                                  ),
                                  child: later,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(ref, null);
      },
      child: wide
          ? page
          : AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: page,
            ),
    );
  }
}

/// Medali level 1 dengan garis dan simpul di kiri-kanannya.
class _Emblem extends StatelessWidget {
  const _Emblem({required this.size, required this.lines});

  final double size;

  /// Jarak antara kedua simpul.
  final double lines;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: size,
    child: CustomPaint(
      painter: _Lines(context.relic, lines, size / 2),
      child: LevelEmblem(level: 1, fraction: 0.001, size: size),
    ),
  );
}

class _Lines extends CustomPainter {
  _Lines(this.colors, this.length, this.radius);

  final RelicColors colors;
  final double length;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (final side in const [-1.0, 1.0]) {
      final from = center + Offset(side * radius, 0);
      final to = center + Offset(side * length / 2, 0);
      canvas
        ..drawLine(
          from,
          to,
          Paint()
            ..strokeWidth = 6
            ..color = colors.glow,
        )
        ..drawLine(
          from,
          to,
          Paint()
            ..strokeWidth = 2.2
            ..color = colors.accent,
        )
        ..drawCircle(to, 8, Paint()..color = colors.glow)
        ..drawCircle(to, 5, Paint()..color = colors.accent);
    }
  }

  @override
  bool shouldRepaint(_Lines old) =>
      old.colors != colors || old.length != length || old.radius != radius;
}

class _Plate extends StatelessWidget {
  const _Plate(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.button,
        shadows: [BoxShadow(color: c.glow, spreadRadius: 3)],
        shape: cutCorners(10, color: c.gold, width: 1.6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
        child: Text(
          text,
          style: TextStyle(
            color: c.onButton,
            fontSize: 15,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Satu pilihan untuk memulai.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.text,
    required this.primary,
    required this.wide,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String text;
  final bool primary;
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final shape = cutCorners(14, color: c.gold, width: 1.6);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: primary ? c.glow : Colors.transparent,
            shape: cutCorners(15),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Material(
              color: primary ? c.button : c.panel,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: wide ? 102 : 76),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 28 : 17,
                      10,
                      wide ? 24 : 14,
                      10,
                    ),
                    child: Row(
                      children: [
                        DecoratedBox(
                          decoration: ShapeDecoration(
                            color: c.panel,
                            shadows: [
                              BoxShadow(color: c.glow, spreadRadius: 3),
                            ],
                            shape: cutCorners(14, color: c.gold, width: 1.4),
                          ),
                          child: SizedBox.square(
                            dimension: wide ? 56 : 48,
                            child: Icon(icon, color: c.accent, size: 24),
                          ),
                        ),
                        SizedBox(width: wide ? 22 : 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  color: primary ? c.onButton : c.text,
                                  fontSize: wide ? 20 : 18,
                                  height: 1.3,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                text,
                                style: TextStyle(
                                  color: primary ? c.onButton : c.textSecondary,
                                  fontSize: 14.5,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (wide)
                          Icon(
                            Icons.chevron_right,
                            color: primary ? c.onButton : c.gold,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Versi web" dan alamatnya, bisa ditekan untuk membukanya.
class _WebRow extends StatelessWidget {
  const _WebRow(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return InkWell(
      onTap: () =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          child: Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 9),
                    child: Icon(Icons.language, size: 17, color: c.goldTitle),
                  ),
                ),
                TextSpan(
                  text: '${AppLocalizations.of(context).webVersion} ',
                  style: TextStyle(color: c.textSecondary),
                ),
                TextSpan(
                  text: url.replaceFirst(RegExp('^https?://'), ''),
                  style: TextStyle(
                    color: c.accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14.5),
          ),
        ),
      ),
    );
  }
}
