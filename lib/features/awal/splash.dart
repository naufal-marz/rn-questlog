import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/loading/loading_screen.dart';
import '../../core/widgets/loading/page_progress.dart'
    if (dart.library.js_interop) '../../core/widgets/loading/page_progress_web.dart';

/// `true` selama layar pembuka menutupi aplikasi. Easter egg dan petunjuk
/// menunggu sampai `false`.
final splashShowing = ValueNotifier<bool>(false);

/// Menampilkan layar pembuka sementara aplikasinya disiapkan di belakangnya,
/// jadi pemuatan yang lama tidak ikut bertambah.
class AppBoot extends StatefulWidget {
  const AppBoot({
    super.key,
    required this.themeMode,
    required this.start,
    required this.app,
  });

  /// Tema yang dipilih di perangkat ini.
  final ThemeMode themeMode;

  /// Persiapan yang harus selesai sebelum aplikasinya dipasang.
  final Future<void> Function() start;

  /// Dipanggil sekali saja, sesudah [start] selesai.
  final Widget Function() app;

  @override
  State<AppBoot> createState() => _AppBootState();
}

class _AppBootState extends State<AppBoot> with TickerProviderStateMixin {
  /// Nama muncul, lalu tebasan. Sekitar satu detik.
  late final _intro = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  late final _fade = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 220),
  );

  Widget? _app;
  var _played = false;
  var _gone = false;
  var _still = false;
  Timer? _hold;

  /// Sejauh mana garis loading di halaman web sudah maju.
  late final double _webStart = pageLoadingProgress;

  @override
  void initState() {
    super.initState();
    splashShowing.value = true;
    widget.start().then((_) {
      if (!mounted) return;
      setState(() => _app = widget.app());
      _leave();
    });
    _still = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (_still) {
      // Langsung gambar akhirnya.
      _intro.value = 1;
      _hold = Timer(const Duration(milliseconds: 400), _finishPlaying);
    } else {
      // Di web, namanya sudah terlihat di halaman loading. Tinggal tebasannya.
      if (_webStart > 0.07) _intro.value = _SplashLogo.nameEnd;
      _intro.forward().whenComplete(_finishPlaying);
    }
  }

  void _finishPlaying() {
    _played = true;
    _leave();
  }

  Future<void> _leave() async {
    if (!mounted || !_played || _app == null || _gone) return;
    // Aplikasinya digambar dulu, baru layar pembukanya memudar.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (!_still) await _fade.reverse();
    if (!mounted) return;
    setState(() => _gone = true);
    splashShowing.value = false;
  }

  @override
  void dispose() {
    _hold?.cancel();
    _intro.dispose();
    _fade.dispose();
    splashShowing.value = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (_app case final app?)
          KeyedSubtree(key: const ValueKey('app'), child: app),
        if (!_gone)
          FadeTransition(
            key: const ValueKey('splash'),
            opacity: _fade,
            child: AbsorbPointer(child: _splash(context)),
          ),
      ],
    ),
  );

  Widget _splash(BuildContext context) {
    final brightness = switch (widget.themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Theme(
        data: buildAppTheme(brightness),
        child: LoadingScreen(
          label: 'RN Quest Log',
          // Garisnya hanya ada kalau masih ada yang dimuat.
          line: _app == null && _intro.isCompleted,
          start: _webStart,
          art: (width) => _SplashLogo(
            width: width,
            theme: brightness == Brightness.dark ? 'gelap' : 'terang',
            animation: _intro,
          ),
        ),
      ),
    );
  }
}

/// Lambang yang diam, nama yang muncul, lalu tebasan pedang dari kiri.
class _SplashLogo extends StatelessWidget {
  const _SplashLogo({
    required this.width,
    required this.theme,
    required this.animation,
  });

  final double width;
  final String theme;
  final Animation<double> animation;

  static const nameEnd = 0.35;
  static const _cut = Interval(0.42, 0.82, curve: Curves.easeIn);

  /// Batas antara lambang dan nama, sebagai bagian dari tinggi gambar.
  static const _wordTop = 500 / 763;

  @override
  Widget build(BuildContext context) {
    final height = width * 763 / 1056;
    final plain = Image.asset(
      'assets/images/logo-polos-$theme.png',
      width: width,
      gaplessPlayback: true,
    );
    final slashed = Image.asset(
      'assets/images/logo-$theme.webp',
      width: width,
      gaplessPlayback: true,
    );
    return SizedBox(
      width: width,
      height: height,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final name = Curves.easeOut.transform(
            (animation.value / nameEnd).clamp(0.0, 1.0),
          );
          final cut = _cut.transform(animation.value);
          if (cut >= 1) return slashed;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRect(
                clipper: const _Part(bottom: _wordTop),
                child: plain,
              ),
              Transform.translate(
                offset: Offset(0, 8 * (1 - name)),
                child: Opacity(
                  opacity: name,
                  child: ClipRect(
                    clipper: _Part(top: _wordTop, left: cut),
                    child: plain,
                  ),
                ),
              ),
              if (cut > 0) ...[
                ClipRect(
                  clipper: _Part(top: _wordTop, right: cut),
                  child: slashed,
                ),
                // Kilau di ujung tebasan, mengikuti kemiringan garisnya.
                Positioned(
                  left: cut * width - 11,
                  top: height * (674 - 37 * cut) / 763 - 11,
                  child: const _Glint(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Glint extends StatelessWidget {
  const _Glint();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 22,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0xFFFFFFFF), Color(0x99E9CE8C), Color(0x00E9CE8C)],
          stops: [0, 0.35, 1],
        ),
      ),
    ),
  );
}

/// Potongan gambar, dalam bagian dari lebar dan tingginya.
class _Part extends CustomClipper<Rect> {
  const _Part({this.top = 0, this.bottom = 1, this.left = 0, this.right = 1});

  final double top;
  final double bottom;
  final double left;
  final double right;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    size.width * left,
    size.height * top,
    size.width * right,
    size.height * bottom,
  );

  @override
  bool shouldReclip(_Part old) =>
      old.top != top ||
      old.bottom != bottom ||
      old.left != left ||
      old.right != right;
}
