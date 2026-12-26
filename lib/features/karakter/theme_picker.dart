import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/theme/theme_choice.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import 'settings_parts.dart';

/// Pilihan tema sesuai urutan tampilnya.
const _modes = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];

String themeLabel(ThemeMode mode, AppLocalizations l10n) => switch (mode) {
  ThemeMode.system => l10n.themeDevice,
  ThemeMode.light => l10n.themeLight,
  ThemeMode.dark => l10n.themeDark,
};

/// Layar 17-2 Tampilan sebagai lembar bawah.
Future<void> showThemePicker(BuildContext context) => showRelicSheet<void>(
  context,
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      SheetTitle(AppLocalizations.of(context).appearance),
      const SizedBox(height: 8),
      const ThemePicker(),
    ],
  ),
);

/// Tiga pilihan tema dengan gambar kecilnya. Temanya langsung berubah saat
/// ditekan.
class ThemePicker extends ConsumerWidget {
  const ThemePicker({super.key, this.stacked = false});

  /// Tersusun ke bawah dengan gambar versi web. Kalau tidak, berdampingan
  /// dengan gambar versi HP.
  final bool stacked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final chosen = ref.watch(themeChoiceProvider);
    Widget option(ThemeMode mode) => _Option(
      mode: mode,
      wide: stacked,
      selected: mode == chosen,
      onTap: () => ref.read(themeChoiceProvider.notifier).choose(mode),
    );
    final note = Text(
      '${l10n.themeInstant}${stacked ? ' ' : '\n'}${l10n.themeThisDevice}',
      textAlign: TextAlign.center,
      style: TextStyle(color: c.textSecondary, fontSize: 13.5, height: 1.45),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (stacked)
          for (final mode in _modes)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: option(mode),
            )
        else ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, mode) in _modes.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: option(mode)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
        ],
        note,
        const SizedBox(height: 6),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.mode,
    required this.wide,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool wide;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final name = Text(
      themeLabel(mode, l10n),
      textAlign: wide ? TextAlign.start : TextAlign.center,
      style: TextStyle(
        color: c.text,
        fontSize: wide ? 16 : 14,
        height: 1.25,
        fontWeight: FontWeight.w700,
      ),
    );
    final mark = CustomPaint(
      size: const Size.square(26),
      painter: _MarkPainter(c, selected: selected),
    );
    final picture = CustomPaint(
      size: wide ? const Size(150, 106) : const Size(72, 120),
      painter: _PreviewPainter(mode, c.gold, wide: wide),
    );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.glow : c.panel,
        shape: cutCorners(
          14,
          color: selected ? c.accent : c.chipBorder,
          width: selected ? 1.8 : 1.3,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: wide
              ? Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Flexible(
                        flex: 3,
                        child: FittedBox(fit: BoxFit.scaleDown, child: picture),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            name,
                            const SizedBox(height: 3),
                            Text(
                              switch (mode) {
                                ThemeMode.system => l10n.themeDeviceInfo,
                                ThemeMode.light => l10n.themeLightInfo,
                                ThemeMode.dark => l10n.themeDarkInfo,
                              },
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 13.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      mark,
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(6, 14, 6, 12),
                  child: Column(
                    children: [
                      picture,
                      const SizedBox(height: 12),
                      Expanded(child: Center(child: name)),
                      const SizedBox(height: 8),
                      mark,
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.colors, {required this.selected});

  final RelicColors colors;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    final box = octagon(center, 11);
    canvas
      ..drawPath(box, Paint()..color = selected ? c.accent : c.panel)
      ..drawPath(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = c.gold,
      );
    if (!selected) return;
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - 4.5, center.dy)
        ..relativeLineTo(3.3, 3.3)
        ..relativeLineTo(5.9, -7),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2
        ..color = c.panel,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.colors != colors || old.selected != selected;
}

/// Gambar kecil aplikasinya. "Ikuti perangkat" terbagi miring: terang di kiri,
/// gelap di kanan. Warnanya tidak ikut tema yang sedang dipakai.
class _PreviewPainter extends CustomPainter {
  _PreviewPainter(this.mode, this.gold, {required this.wide});

  final ThemeMode mode;
  final Color gold;
  final bool wide;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final frame = cutCorners(9).getOuterPath(Offset.zero & size);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = gold;
    canvas
      ..save()
      ..clipPath(frame);
    _app(
      canvas,
      size,
      mode == ThemeMode.dark ? RelicColors.dark : RelicColors.light,
    );
    if (mode == ThemeMode.system) {
      final top = Offset(w * 0.62, 0);
      final bottom = Offset(w * 0.38, h);
      canvas
        ..save()
        ..clipPath(
          Path()..addPolygon([top, Offset(w, 0), Offset(w, h), bottom], true),
        );
      _app(canvas, size, RelicColors.dark);
      canvas
        ..restore()
        ..drawLine(top, bottom, line);
    }
    canvas
      ..restore()
      ..drawPath(frame, line);
  }

  void _app(Canvas canvas, Size size, RelicColors c) {
    final Size(width: w, height: h) = size;
    void bar(double x, double y, double width, double height, Color color) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, width, height),
            Radius.circular(height / 2),
          ),
          Paint()..color = color,
        );
    final head = h * (wide ? 0.21 : 0.2);
    final left = wide ? w * 0.2 : 0.0;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = c.background)
      ..drawRect(Rect.fromLTWH(0, 0, w, head), Paint()..color = c.header);
    bar(w * (wide ? 0.42 : 0.28), head * 0.42, w * 0.3, 3.5, c.headerTitle);
    if (wide) {
      canvas.drawRect(
        Rect.fromLTRB(0, head, left, h),
        Paint()..color = c.panel,
      );
      for (var i = 0; i < 4; i++) {
        bar(
          w * 0.04,
          head + 10 + i * 13,
          w * 0.12,
          i == 0 ? 6 : 3.5,
          i == 0 ? c.accent : c.goldPale,
        );
      }
    }
    final space = w - left;
    final card = Rect.fromLTWH(
      left + space * 0.1,
      head + h * 0.1,
      space * 0.8,
      h * 0.24,
    );
    final shape = cutCorners(5).getOuterPath(card);
    canvas
      ..drawPath(shape, Paint()..color = c.panel)
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = c.gold,
      )
      ..drawCircle(
        Offset(card.left + 11, card.center.dy),
        3.6,
        Paint()..color = c.accent,
      );
    bar(card.left + 20, card.center.dy - 2, card.width - 32, 4, c.goldPale);
    for (var i = 0; i < 3; i++) {
      bar(
        card.left + 3,
        card.bottom + h * 0.09 + i * h * 0.085,
        card.width * (i == 1 ? 0.65 : 0.9),
        3.5,
        c.goldPale,
      );
    }
    if (!wide) {
      canvas
        ..drawRect(Rect.fromLTRB(0, h * 0.87, w, h), Paint()..color = c.panel)
        ..drawCircle(Offset(w / 2, h * 0.87), 6, Paint()..color = c.accent);
    }
  }

  @override
  bool shouldRepaint(_PreviewPainter old) =>
      old.mode != mode || old.gold != gold || old.wide != wide;
}
