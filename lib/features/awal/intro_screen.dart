import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/device/device_preferences.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_background.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_header.dart';
import '../../core/widgets/relic_shapes.dart';
import '../intro/intro_motion.dart';
import '../intro/picture_focus.dart';
import '../intro/picture_level.dart';
import '../intro/picture_parts.dart';
import '../intro/picture_quest.dart';
import '../intro/picture_sync.dart';
import '../intro/picture_week.dart';
import '../pengingat/reminder_service.dart';
import '../pengingat/reminder_state.dart';
import 'first_open.dart';

const _pictures = <Widget>[
  FocusPicture(),
  WeekPicture(),
  QuestPicture(),
  LevelPicture(),
  SyncPicture(),
];

/// Tepi bawah gambar tiap halaman, pada rancangan 390 x 844.
const _pictureBottom = [502.0, 504.0, 504.0, 510.0, 498.0];

/// Layar 24 Perkenalan Aplikasi: lima halaman, sekali saja per HP.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key, this.webUrl = AppConfig.webUrl});

  final String webUrl;

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen>
    with TickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    duration: IntroMotion.duration,
  );
  late final _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  var _page = 0;

  /// 1 kalau isinya keluar ke kiri, -1 kalau ke kanan (mundur).
  var _direction = 1.0;
  var _moving = false;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _enter.forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    _exit.dispose();
    super.dispose();
  }

  Future<void> _show(int page) async {
    if (_moving || page == _page || page < 0 || page >= _pictures.length) {
      return;
    }
    _moving = true;
    _direction = page > _page ? 1 : -1;
    if (!_still) await _exit.forward(from: 0);
    if (!mounted) return;
    setState(() => _page = page);
    _exit.value = 0;
    _enter.forward(from: 0);
    _moving = false;
  }

  Future<void> _finish(String target) async {
    if (_moving) return;
    _moving = true;
    _direction = 1;
    if (!_still) await _exit.forward(from: 0);
    if (!mounted) return;
    final preferences = ref.read(devicePreferencesProvider);
    final preview = ref.read(awalSwitchProvider) == 'perkenalan';
    if (preview) {
      ref.read(previewIntroDoneProvider.notifier).finish();
    } else {
      markIntroSeen(preferences);
    }
    final ask =
        ref.read(reminderServiceProvider) != null &&
        (preview || !reminderIntroDone(preferences));
    final next = target == '/daftar' ? 'daftar' : 'masuk';
    context.go(
      ask ? '/pengingat?lanjut=$next${preview ? '&pratinjau=1' : ''}' : target,
    );
  }

  List<(String, String)> _words(AppLocalizations l10n) => [
    (l10n.intro1Title, l10n.intro1Text),
    (l10n.intro2Title, l10n.intro2Text),
    (l10n.intro3Title, l10n.intro3Text),
    (l10n.intro4Title, l10n.intro4Text),
    (l10n.intro5Title, l10n.intro5Text),
  ];

  @override
  Widget build(BuildContext context) {
    final last = _page == _pictures.length - 1;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(_page - 1);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (details) {
              final speed = details.primaryVelocity ?? 0;
              if (speed.abs() < 100) return;
              _show(speed < 0 ? _page + 1 : _page - 1);
            },
            child: Stack(
              children: [
                const Positioned.fill(child: RelicBackground()),
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, box) => _layout(context, box, last),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Ukurannya mengikuti rancangan 390 x 844, diperbesar atau diperkecil
  /// seluruhnya. Layar pendek atau huruf besar memakai susunan yang digulir.
  Widget _layout(BuildContext context, BoxConstraints box, bool last) {
    final scale = math.min(
      1.15,
      math.min(box.maxWidth / 390, 1.0 * box.maxHeight / 760),
    );
    final s = math.max(scale, 0.8);
    final width = box.maxWidth / s;
    final height = box.maxHeight / s;
    final large = MediaQuery.textScalerOf(context).scale(10) > 12;
    final scrolled = large || height < 800 || width < 380;

    final nav = _Navigation(
      page: _page,
      count: _pictures.length,
      onShow: _show,
    );
    final skip = Positioned(
      top:
          math.max(
            57 * (scrolled ? 1 : s),
            MediaQuery.paddingOf(context).top + 4,
          ) -
          9,
      right: scrolled ? 18 : (width - 390) / 2 * s + 18 * s,
      child: _Skip(onPressed: () => _finish('/masuk')),
    );

    if (scrolled) {
      return Stack(
        children: [
          Column(
            children: [
              const SizedBox(
                height: 110,
                width: double.infinity,
                child: RelicWash(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: _animated(_column(context, last)),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SizedBox(
                    width: math.min(box.maxWidth, 390),
                    height: 62,
                    child: nav,
                  ),
                ),
              ),
            ],
          ),
          if (!last) skip,
        ],
      );
    }

    final middle = width / 2;
    final extra = (height - 844) / 2;
    return Stack(
      children: [
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 124,
          child: RelicWash(),
        ),
        Positioned.fill(
          child: _Scaled(
            scale: s,
            child: Stack(
              children: [
                Positioned(
                  left: middle - 195,
                  width: 390,
                  top: extra,
                  height: 844,
                  child: _animated(_placed(context, last)),
                ),
                Positioned(
                  left: middle - 195,
                  width: 390,
                  bottom: 844 - 790 - 31,
                  height: 62,
                  child: nav,
                ),
              ],
            ),
          ),
        ),
        if (!last) skip,
      ],
    );
  }

  /// Isi halaman masuk berurutan, lalu keluar bersama-sama.
  Widget _animated(Widget child) {
    final content = KeyedSubtree(
      key: ValueKey(_page),
      child: _still ? child : IntroMotion(animation: _enter, child: child),
    );
    return AnimatedBuilder(
      animation: _exit,
      builder: (context, child) => Opacity(
        opacity: 1 - _exit.value,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(-36 * _direction * _exit.value, 0),
          child: child,
        ),
      ),
      child: content,
    );
  }

  Widget _title(BuildContext context, String text) => Piece(
    8,
    child: Semantics(
      header: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: titleFont,
          fontSize: text.length >= 22 ? 22.5 : 25,
          height: 1.2,
          fontWeight: FontWeight.w700,
          color: context.relic.goldTitle,
        ),
      ),
    ),
  );

  Widget _sentence(BuildContext context, String text, double line) => Piece(
    9,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: context.relic.text,
        fontSize: 16,
        height: line / 16,
      ),
    ),
  );

  List<Widget> _buttons(AppLocalizations l10n) => [
    Piece(
      11,
      child: RelicButton(
        label: l10n.signUp,
        minHeight: 40,
        onPressed: () => _finish('/daftar'),
      ),
    ),
    const SizedBox(height: 8),
    Piece(
      12,
      child: RelicButton(
        label: '${l10n.haveAccount} ${l10n.signIn}',
        primary: false,
        minHeight: 40,
        onPressed: () => _finish('/masuk'),
      ),
    ),
  ];

  Widget? get _address => widget.webUrl.isEmpty
      ? null
      : Piece(10, child: Center(child: _Address(widget.webUrl)));

  /// Susunan persis seperti mockup.
  Widget _placed(BuildContext context, bool last) {
    final l10n = AppLocalizations.of(context);
    final (title, text) = _words(l10n)[_page];
    Widget baseline(double y, Widget child) => Positioned(
      left: 0,
      right: 0,
      top: y - 40,
      child: Baseline(
        baseline: 40,
        baselineType: TextBaseline.alphabetic,
        // Selebar layar, supaya teksnya di tengah.
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (_page == 0)
          const Positioned(
            left: 0,
            right: 0,
            top: 146,
            child: Piece(0, child: Center(child: _Wordmark(305))),
          ),
        Positioned(
          left: 24,
          width: pictureWidth,
          bottom: 844 - _pictureBottom[_page],
          child: _pictures[_page],
        ),
        baseline(last ? 549 : 564, _title(context, title)),
        baseline(last ? 577 : 594, _sentence(context, text, last ? 21 : 22)),
        if (last) ...[
          if (_address case final address?)
            Positioned(left: 0, right: 0, top: 609, child: address),
          Positioned(
            left: 24,
            width: 342,
            top: 650,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _buttons(l10n),
            ),
          ),
        ],
      ],
    );
  }

  Widget _column(BuildContext context, bool last) {
    final l10n = AppLocalizations.of(context);
    final (title, text) = _words(l10n)[_page];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_page == 0) ...[
              const Piece(0, child: Center(child: _Wordmark(260))),
              const SizedBox(height: 12),
            ],
            Center(
              child: SizedBox(width: pictureWidth, child: _pictures[_page]),
            ),
            const SizedBox(height: 24),
            _title(context, title),
            const SizedBox(height: 8),
            // Barisnya boleh patah sendiri kalau hurufnya besar.
            _sentence(context, text.replaceAll('\n', ' '), 22),
            if (last) ...[
              const SizedBox(height: 12),
              ?_address,
              const SizedBox(height: 16),
              ..._buttons(l10n),
            ],
          ],
        ),
      ),
    );
  }
}

/// Memperbesar seluruh isinya [scale] kali, dengan ruang rancangan yang ikut
/// disesuaikan.
class _Scaled extends StatelessWidget {
  const _Scaled({required this.scale, required this.child});

  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.fill,
    child: LayoutBuilder(
      builder: (context, _) {
        final size = MediaQuery.sizeOf(context);
        return SizedBox(
          width: size.width / scale,
          height: size.height / scale,
          child: child,
        );
      },
    ),
  );
}

/// Nama aplikasi saja, dipotong dari gambar logo.
class _Wordmark extends StatelessWidget {
  const _Wordmark(this.width);

  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    Widget art(String theme) => ClipRect(
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: (763 - 505) / 763,
        child: Image.asset('assets/images/logo-$theme.webp', width: width),
      ),
    );
    return ExcludeSemantics(child: art(c.darkness < 0.5 ? 'terang' : 'gelap'));
  }
}

/// Tombol Lewati di atas cat air.
class _Skip extends StatelessWidget {
  const _Skip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onPressed,
      customBorder: cutCorners(9),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        alignment: Alignment.center,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: cutCorners(
              9,
              color: Colors.white.withValues(alpha: 0.55),
              width: 1,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 30, minWidth: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              child: Text(
                AppLocalizations.of(context).skip,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Alamat versi web di halaman terakhir.
class _Address extends StatelessWidget {
  const _Address(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.glow,
        shape: cutCorners(9, color: c.accentSoft, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language, size: 17, color: c.accent),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                url.replaceFirst(RegExp('^https?://'), ''),
                style: TextStyle(
                  color: c.accent,
                  fontSize: 16,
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

/// Baris bawah: tombol kiri, lima titik, dan tombol kanan.
class _Navigation extends StatelessWidget {
  const _Navigation({
    required this.page,
    required this.count,
    required this.onShow,
  });

  final int page;
  final int count;
  final ValueChanged<int> onShow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return LayoutBuilder(
      builder: (context, box) {
        final middle = box.maxWidth / 2;
        // Di layar 390: tombol di x 56 dan 334, titik tiap 30.
        final side = math.min(139.0, middle - 31);
        return Stack(
          children: [
            Positioned(
              left: middle - side - 31,
              top: 0,
              child: _Arrow(
                label: l10n.back,
                icon: Icons.chevron_left,
                primary: false,
                onPressed: page == 0 ? null : () => onShow(page - 1),
              ),
            ),
            Positioned(
              left: middle + side - 31,
              top: 0,
              child: _Arrow(
                label: l10n.next,
                icon: Icons.chevron_right,
                primary: true,
                onPressed: page == count - 1 ? null : () => onShow(page + 1),
              ),
            ),
            for (var i = 0; i < count; i++)
              Positioned(
                left: middle + 30 * (i - (count - 1) / 2) - 15,
                top: 7,
                width: 30,
                height: 48,
                child: Semantics(
                  button: true,
                  selected: i == page,
                  label: l10n.introPage(i + 1, count),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onShow(i),
                    child: Center(
                      child: CustomPaint(
                        size: const Size.square(12),
                        painter: _DotPainter(c),
                      ),
                    ),
                  ),
                ),
              ),
            AnimatedPositioned(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 450),
              curve: Curves.easeInOutCubic,
              left: middle + 30 * (page - (count - 1) / 2) - 18,
              top: 31 - 10,
              width: 36,
              height: 20,
              child: IgnorePointer(
                child: CustomPaint(painter: _ActiveDotPainter(c)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: Opacity(
        opacity: onPressed == null ? 0.32 : 1,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: CustomPaint(
            painter: _ArrowPainter(c, primary),
            child: SizedBox.square(
              dimension: 62,
              child: Icon(
                icon,
                size: 26,
                color: primary ? c.onButton : c.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.colors, this.primary);

  final RelicColors colors;
  final bool primary;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    canvas
      ..drawPath(octagon(center, 29), Paint()..color = c.glow)
      ..drawPath(
        octagon(center, 25),
        Paint()..color = primary ? c.button : c.panel,
      )
      ..drawPath(octagon(center, 25), line(c.gold, 1.6))
      ..drawPath(
        octagon(center, 21),
        line(primary ? c.accentSoft : c.goldPale, 1),
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.colors != colors || old.primary != primary;
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final path = octagon(size.center(Offset.zero), 6);
    canvas
      ..drawPath(path, Paint()..color = colors.panel)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = colors.gold,
      );
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.colors != colors;
}

/// Titik halaman yang sedang dibuka: permata dengan garis pendek di sisinya.
class _ActiveDotPainter extends CustomPainter {
  _ActiveDotPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    Paint bar(Color color, double width) => Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    final from = center - const Offset(11, 0);
    final to = center + const Offset(11, 0);
    canvas
      ..drawLine(from, to, bar(colors.glow, 10))
      ..drawCircle(center, 10, Paint()..color = colors.glow)
      ..drawLine(from, to, bar(colors.accent, 3.6))
      ..drawPath(octagon(center, 7), Paint()..color = colors.accent);
  }

  @override
  bool shouldRepaint(_ActiveDotPainter old) => old.colors != colors;
}
