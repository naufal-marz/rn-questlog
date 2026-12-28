import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../intro/intro_motion.dart';
import '../intro/picture_focus.dart';
import '../intro/picture_level.dart';
import '../intro/picture_parts.dart';
import '../intro/picture_quest.dart';
import '../intro/picture_sync.dart';
import '../intro/picture_week.dart';

/// Jarak antar nomor di garis, di tampilan lebar.
const _step = 285.0;

/// Nomor pertama, dari atas bagian ini.
const _first = 170.0;

const _pictures = <Widget>[
  FocusPicture(),
  WeekPicture(),
  QuestPicture(),
  LevelPicture(),
  SyncPicture(),
];

/// Lima isi perkenalan, disusun ke bawah dan dihubungkan garis bernomor.
///
/// Di layar lebar gambar dan teksnya berselang-seling. Di layar sempit atau
/// berhuruf besar disusun satu kolom.
class Journey extends StatefulWidget {
  const Journey({super.key, required this.scroll});

  final ScrollController scroll;

  @override
  State<Journey> createState() => _JourneyState();
}

class _JourneyState extends State<Journey> {
  /// Sejauh mana garis sudah sampai, dari atas bagian ini.
  final _reach = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_grow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _grow());
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_grow);
    _reach.dispose();
    super.dispose();
  }

  void _grow() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final position = widget.scroll.hasClients ? widget.scroll.position : null;
    // Sudah di ujung bawah: semua nomor menyala, juga di layar yang tinggi.
    final atEnd =
        position != null &&
        position.hasContentDimensions &&
        position.pixels >= position.maxScrollExtent - 4;
    final edge = atEnd
        ? box.size.height
        : MediaQuery.sizeOf(context).height * 0.7 -
              box.localToGlobal(Offset.zero).dy;
    // Garis hanya memanjang, tidak menyusut saat digulir balik.
    if (edge > _reach.value) _reach.value = edge;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parts = [
      (l10n.intro1Title, l10n.intro1Text),
      (l10n.intro2Title, l10n.intro2Text),
      (l10n.intro3Title, l10n.intro3Text),
      (l10n.intro4Title, l10n.intro4Text),
      (l10n.intro5Title, l10n.intro5Text),
    ];
    final still = MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth >= 900 &&
            MediaQuery.textScalerOf(context).scale(10) <= 13;
        if (!wide) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              children: [
                for (final (i, part) in parts.indexed)
                  Padding(
                    padding: const EdgeInsets.only(top: 28),
                    child: _PlayInView(
                      scroll: widget.scroll,
                      child: Column(
                        children: [
                          _Node(i + 1, lit: true),
                          const SizedBox(height: 12),
                          _Words(part.$1, part.$2, align: TextAlign.center),
                          const SizedBox(height: 20),
                          SizedBox(width: pictureWidth, child: _pictures[i]),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        }

        final center = box.maxWidth / 2;
        return SizedBox(
          height: _first + _step * 4 + 260,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _Line(context.relic, _reach, still),
                ),
              ),
              for (final (i, part) in parts.indexed) ...[
                // Gambar di kiri untuk bagian ganjil, di kanan untuk genap.
                Positioned(
                  top: _first + _step * i,
                  left: i.isEven ? center - 268 - pictureWidth / 2 : null,
                  right: i.isEven ? null : center - 268 - pictureWidth / 2,
                  width: pictureWidth,
                  child: FractionalTranslation(
                    translation: const Offset(0, -0.5),
                    child: _PlayInView(
                      scroll: widget.scroll,
                      child: _pictures[i],
                    ),
                  ),
                ),
                Positioned(
                  top: _first + _step * i,
                  left: i.isEven ? center + 82 : 24,
                  right: i.isEven ? 24 : center + 82,
                  child: FractionalTranslation(
                    translation: const Offset(0, -0.5),
                    child: _PlayInView(
                      scroll: widget.scroll,
                      child: _Words(
                        part.$1,
                        part.$2,
                        align: i.isEven ? TextAlign.left : TextAlign.right,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: _first + _step * i - _Node.size / 2,
                  left: center - _Node.size / 2,
                  child: ValueListenableBuilder(
                    valueListenable: _reach,
                    builder: (context, reach, _) =>
                        _Node(i + 1, lit: still || reach >= _first + _step * i),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Memutar gerak isinya satu kali, saat sekitar setengahnya sudah terlihat.
class _PlayInView extends StatefulWidget {
  const _PlayInView({required this.scroll, required this.child});

  final ScrollController scroll;
  final Widget child;

  @override
  State<_PlayInView> createState() => _PlayInViewState();
}

class _PlayInViewState extends State<_PlayInView>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: IntroMotion.duration,
  );

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_check);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _motion.value = 1;
    MediaQuery.sizeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_check);
    _motion.dispose();
    super.dispose();
  }

  void _check() {
    if (!mounted || _motion.value > 0 || _motion.isAnimating) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final screen = MediaQuery.sizeOf(context).height;
    final half = math.min(box.size.height, screen) / 2;
    if (box.localToGlobal(Offset.zero).dy + half < screen) _motion.forward();
  }

  @override
  Widget build(BuildContext context) =>
      IntroMotion(animation: _motion, child: widget.child);
}

/// Judul dan kalimat satu bagian.
class _Words extends StatelessWidget {
  const _Words(this.title, this.text, {required this.align});

  final String title;
  final String text;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final centered = align == TextAlign.center;
    return Column(
      crossAxisAlignment: switch (align) {
        TextAlign.left => CrossAxisAlignment.start,
        TextAlign.right => CrossAxisAlignment.end,
        _ => CrossAxisAlignment.center,
      },
      children: [
        Piece(
          3,
          child: Semantics(
            header: true,
            child: Text(
              title,
              textAlign: align,
              style: TextStyle(
                fontFamily: titleFont,
                fontSize: centered ? 26 : 33,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: c.goldTitle,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Piece(
          5,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Text(
              text,
              textAlign: align,
              style: TextStyle(
                fontSize: centered ? 17 : 19.5,
                height: 1.43,
                color: c.text,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Nomor di garis. Menyala saat garisnya sampai.
class _Node extends StatelessWidget {
  const _Node(this.number, {required this.lit});

  static const size = 48.0;

  final int number;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: lit ? 1 : 0),
        duration: duration,
        builder: (context, t, child) =>
            CustomPaint(painter: _NodePainter(c, t), child: child),
        child: Center(
          child: Text(
            '$number',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: titleFont,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: lit ? c.onButton : c.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _NodePainter extends CustomPainter {
  _NodePainter(this.colors, this.lit);

  final RelicColors colors;
  final double lit;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    canvas
      ..drawPath(
        octagon(center, 24),
        Paint()..color = Color.lerp(c.background, c.glow, lit)!,
      )
      ..drawPath(
        octagon(center, 20),
        Paint()..color = Color.lerp(c.panel, c.button, lit)!,
      )
      ..drawPath(
        octagon(center, 20),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_NodePainter old) =>
      old.lit != lit || old.colors != colors;
}

/// Garis cahaya di tengah, memanjang mengikuti guliran.
class _Line extends CustomPainter {
  _Line(this.colors, this.reach, this.still) : super(repaint: reach);

  final RelicColors colors;
  final ValueNotifier<double> reach;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final x = size.width / 2;
    const end = _first + _step * 4;
    Paint line(Color color, double width) => Paint()
      ..strokeWidth = width
      ..color = color;
    canvas.drawLine(Offset(x, _first), Offset(x, end), line(c.goldPale, 2));
    final to = still ? end : reach.value.clamp(_first, end);
    if (to <= _first) return;
    canvas
      ..drawLine(Offset(x, _first), Offset(x, to), line(c.glow, 8))
      ..drawLine(Offset(x, _first), Offset(x, to), line(c.accent, 3));
  }

  @override
  bool shouldRepaint(_Line old) => old.colors != colors || old.still != still;
}
