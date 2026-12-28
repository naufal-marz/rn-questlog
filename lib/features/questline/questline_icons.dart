import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../../core/widgets/svg_path.dart';

/// Ikon questline, sesuai urutan di lembar pilihannya. Kuncinya disimpan di
/// database, jadi jangan diganti. Isinya garis SVG di bidang 24x24.
const questIcons = <String, String>{
  'map': 'M3.5 6.5l5.5-2.5 6 2.5 5.5-2.5v13.5l-5.5 2.5-6-2.5-5.5 2.5ZM9 4v13.5M15 6.5V20',
  'book': 'M12 6.5C10 5 7 4.5 3.5 4.5V18.5C7 18.5 10 19 12 20.5C14 19 17 18.5 20.5 18.5V4.5C17 4.5 14 5 12 6.5ZM12 6.5V20.5',
  'school': 'M2.5 9.5L12 5l9.5 4.5L12 14ZM6.5 11.5v5c3 2.7 8 2.7 11 0v-5M21.5 9.5v5.5',
  'work': 'M3.5 8h17v11.5h-17ZM8.5 8V5h7v3M3.5 13h17M12 12v2.5',
  'rocket': 'M9 15c-.5-5 2-10 8.5-11.5C19.5 9 15.5 14 11 16.5ZM9.5 11L5.5 12 4 15l4 .2M13 15.5L12.5 19.5 9.5 21l-.3-3.8M14.5 8.8v.1M6 18l-2.5 2.5',
  'flag': 'M6 21V4M6 5c4-2.5 7 2 12.5 0v8.5C13 15.5 10 11 6 13.5',
  'star': 'M12 3.5l2.6 5.5 6 .8-4.4 4.2 1.1 6L12 17l-5.3 3 1.1-6L3.4 9.8l6-.8Z',
  'heart': 'M12 20S3.5 15 3.5 9A4.5 4.5 0 0 1 12 7a4.5 4.5 0 0 1 8.5 2C20.5 15 12 20 12 20Z',
  'home': 'M3.5 11.5L12 4l8.5 7.5M6 9.5V20h12V9.5M10 20v-5.5h4V20',
  'code': 'M8 7l-5 5 5 5M16 7l5 5-5 5M13.5 5l-3 14',
  'brush': 'M20 4L10.5 13.5M10.5 13.5c-2-1.5-4.5-.3-5 2-.3 1.7-1 2.7-2.5 3.5 3.5 1.5 8 1 8.5-2.5.2-1.2-.2-2.3-1-3Z',
  'music': 'M9 18V5.5l10.5-2V16M4 18a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0M14.5 16a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0',
  'camera': 'M3.5 7.5H8L9.5 5h5L16 7.5h4.5v12h-17ZM8.5 13.3a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0-7 0',
  'send': 'M21 3L3 10.5l6.5 3L12.5 21ZM21 3L9.5 13.5',
  'dumbbell': 'M8 12h8M8 6.5v11M16 6.5v11M4.5 9v6M19.5 9v6M2.5 12h2M19.5 12h2',
  'compass':
      'M3.5 12a8.5 8.5 0 1 0 17 0a8.5 8.5 0 1 0-17 0M12 7.5l3 4.5-3 4.5-3-4.5Z',
  'trophy': 'M7.5 4h9v6a4.5 4.5 0 0 1-9 0ZM7.5 6H4c0 3 1.5 5 4 5M16.5 6H20c0 3-1.5 5-4 5M12 14.5V18M8 20.5h8',
  'leaf': 'M5 19C4 9 10 4 20 4c0 10-5 16-13 14M5 21c1-6 4-9 9-11',
};

final _paths = <String, Path>{};

/// Ikon garis questline. Kosong atau tidak dikenal berarti ikon peta.
class QuestIcon extends StatelessWidget {
  const QuestIcon(
    this.icon, {
    super.key,
    required this.size,
    required this.color,
    this.stroke,
  });

  final String? icon;
  final double size;
  final Color color;

  /// Tebal garisnya di layar. Kosong berarti mengikuti ukurannya.
  final double? stroke;

  String get name => questIcons.containsKey(icon) ? icon! : 'map';

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(name, color, stroke ?? size * 0.077),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.name, this.color, this.stroke);

  final String name;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas
      ..scale(scale)
      ..drawPath(
        _paths[name] ??= svgPath(questIcons[name]!),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = stroke / scale
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.name != name || old.color != color || old.stroke != stroke;
}

String _iconName(String key, AppLocalizations l10n) => switch (key) {
  'book' => l10n.iconBook,
  'school' => l10n.iconSchool,
  'work' => l10n.iconWork,
  'rocket' => l10n.iconRocket,
  'flag' => l10n.iconFlag,
  'star' => l10n.iconStar,
  'heart' => l10n.iconHeart,
  'home' => l10n.iconHome,
  'code' => l10n.iconCode,
  'brush' => l10n.iconBrush,
  'music' => l10n.iconMusic,
  'camera' => l10n.iconCamera,
  'send' => l10n.iconSend,
  'dumbbell' => l10n.iconDumbbell,
  'compass' => l10n.iconCompass,
  'trophy' => l10n.iconTrophy,
  'leaf' => l10n.iconLeaf,
  _ => l10n.iconMap,
};

/// Ikon questline di segi delapan biru muda, di kartu tugas dan questline.
class QuestBadge extends StatelessWidget {
  const QuestBadge(
    this.icon, {
    super.key,
    this.name,
    this.size = 28,
    this.solid = false,
  });

  /// Berisi penuh, untuk kartu yang terpilih.
  final bool solid;

  final String? icon;

  /// Nama questline-nya, untuk pembaca layar. Kosong kalau namanya sudah
  /// tertulis di sebelahnya.
  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final badge = CustomPaint(
      painter: solid
          ? _OctagonPainter(c.accent, c.gold)
          : _OctagonPainter(c.glow, c.accentSoft),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: QuestIcon(
            icon,
            size: size * 0.62,
            color: solid ? c.panel : c.accent,
          ),
        ),
      ),
    );
    final name = this.name;
    if (name == null) return badge;
    return Semantics(
      label: AppLocalizations.of(context).questlineBadge(name),
      image: true,
      child: badge,
    );
  }
}

class _OctagonPainter extends CustomPainter {
  _OctagonPainter(this.fill, this.line, {this.glow});

  final Color fill;
  final Color line;
  final Color? glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    if (glow case final glow?) {
      canvas.drawPath(octagon(center, r + 3), Paint()..color = glow);
    }
    canvas
      ..drawPath(octagon(center, r), Paint()..color = fill)
      ..drawPath(
        octagon(center, r),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = line,
      );
  }

  @override
  bool shouldRepaint(_OctagonPainter old) =>
      old.fill != fill || old.line != line || old.glow != glow;
}

/// Tombol ikon di sebelah nama questline. Di HP membuka lembar bawah, di
/// komputer membuka kotak kecil tepat di bawahnya.
class QuestIconField extends StatefulWidget {
  const QuestIconField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  State<QuestIconField> createState() => _QuestIconFieldState();
}

class _QuestIconFieldState extends State<QuestIconField> {
  final _menu = MenuController();
  final _popup = FocusNode(debugLabel: 'ikon questline');

  @override
  void dispose() {
    _popup.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_menu.isOpen) return _menu.close();
    _menu.open();
    // Supaya tombol Esc menutup kotaknya.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _menu.isOpen) _popup.requestFocus();
    });
  }

  Widget _button(VoidCallback onTap) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        ExcludeSemantics(
          child: Text(
            l10n.iconLabel,
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          ),
        ),
        const SizedBox(height: 4),
        Semantics(
          button: true,
          label:
              '${l10n.iconLabel}: '
              '${_iconName(widget.value ?? 'map', l10n)}',
          excludeSemantics: true,
          onTap: onTap,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: CustomPaint(
                painter: _OctagonPainter(c.panel, c.accent),
                child: SizedBox.square(
                  dimension: 50,
                  child: Center(
                    child: QuestIcon(widget.value, size: 24, color: c.accent),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    if (!wideLayout(context)) {
      return _button(
        () => showRelicSheet<void>(
          context,
          builder: (_) => _IconSheet(widget.value, widget.onChanged),
        ),
      );
    }
    return MenuAnchor(
      controller: _menu,
      // Panahnya menunjuk ke tengah tombol.
      alignmentOffset: const Offset(25 - _arrowAt - _shadow, 2 - _shadow),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Colors.transparent),
        shadowColor: WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        elevation: WidgetStatePropertyAll(0),
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
      ),
      menuChildren: [
        CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): _menu.close,
          },
          child: Focus(
            focusNode: _popup,
            // Klik di sela isinya tidak boleh menutup panel di belakangnya.
            child: GestureDetector(
              excludeFromSemantics: true,
              onTap: () {},
              child: Padding(
                padding: const EdgeInsets.all(_shadow),
                child: CustomPaint(
                  painter: _PopupPainter(c),
                  child: SizedBox(
                    width: 372,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        22,
                        _arrowHigh + 8,
                        22,
                        14,
                      ),
                      child: _IconChoices(
                        selected: widget.value,
                        wide: true,
                        // Kotaknya tetap terbuka, pilihannya langsung dipakai.
                        onPicked: widget.onChanged,
                        onClose: _menu.close,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      builder: (_, _, _) => _button(_toggle),
    );
  }
}

const _shadow = 20.0;
const _arrowAt = 31.0;
const _arrowHigh = 13.0;

/// Kotak bersudut potong dengan panah ke tombol ikonnya.
class _PopupPainter extends CustomPainter {
  _PopupPainter(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final box = cutCorners(14)
        .getOuterPath(Rect.fromLTRB(0, _arrowHigh, size.width, size.height));
    final arrow = Path()
      ..addPolygon(const [
        Offset(_arrowAt - 12, _arrowHigh + 1),
        Offset(_arrowAt, 0),
        Offset(_arrowAt + 12, _arrowHigh + 1),
      ], true);
    final shape = Path.combine(PathOperation.union, box, arrow);
    canvas
      ..drawPath(
        shape.shift(const Offset(0, 4)),
        Paint()
          ..color = c.barrier.withValues(alpha: 0.2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawPath(shape, Paint()..color = c.panel)
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = c.gold,
      );
  }

  @override
  bool shouldRepaint(_PopupPainter old) => old.colors != colors;
}

/// Di HP pilihannya baru dipakai setelah menekan "Pakai ikon ini".
class _IconSheet extends StatefulWidget {
  const _IconSheet(this.value, this.onChanged);

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  State<_IconSheet> createState() => _IconSheetState();
}

class _IconSheetState extends State<_IconSheet> {
  late var _picked = questIcons.containsKey(widget.value)
      ? widget.value!
      : 'map';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _IconChoices(
        selected: _picked,
        onPicked: (key) => setState(() => _picked = key),
        onClose: () => Navigator.pop(context),
      ),
      const SizedBox(height: 14),
      RelicButton(
        label: AppLocalizations.of(context).useIcon,
        onPressed: () {
          widget.onChanged(_picked);
          Navigator.pop(context);
        },
      ),
    ],
  );
}

class _IconChoices extends StatelessWidget {
  const _IconChoices({
    required this.selected,
    required this.onPicked,
    required this.onClose,
    this.wide = false,
  });

  final String? selected;
  final ValueChanged<String> onPicked;
  final VoidCallback onClose;
  final bool wide;

  static const _perRow = 6;

  Widget _example(AppLocalizations l10n, RelicColors c) => Text(
    l10n.iconExample,
    style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w700),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    final picked = questIcons.containsKey(selected) ? selected! : 'map';
    final keys = questIcons.keys.toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.iconTitle,
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: c.goldTitle,
                    fontSize: wide ? 17 : 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.close,
              color: c.textSecondary,
              icon: const Icon(Icons.close, size: 20),
              onPressed: onClose,
            ),
          ],
        ),
        Text(
          l10n.iconInfo,
          style: TextStyle(color: c.textSecondary, fontSize: 13.5),
        ),
        const SizedBox(height: 10),
        for (var row = 0; row < keys.length; row += _perRow)
          Row(
            children: [
              for (final key in keys.skip(row).take(_perRow))
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: key == picked,
                    label: _iconName(key, l10n),
                    child: InkResponse(
                      radius: 26,
                      onTap: () => onPicked(key),
                      child: SizedBox(
                        height: 50,
                        child: Center(
                          child: CustomPaint(
                            painter: key == picked
                                ? _OctagonPainter(
                                    c.button,
                                    c.gold,
                                    glow: c.glow,
                                  )
                                : _OctagonPainter(c.panel, c.goldPale),
                            child: SizedBox.square(
                              dimension: wide ? 43 : 40,
                              child: Center(
                                child: QuestIcon(
                                  key,
                                  size: 22,
                                  stroke: 1.7,
                                  color: key == picked ? c.onButton : c.accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 10),
        if (wide) ...[
          Divider(height: 1, color: c.divider),
          const SizedBox(height: 6),
          Row(
            children: [
              // Hanya contoh, jadi tidak bisa dicentang.
              ExcludeSemantics(
                child: IgnorePointer(
                  child: RelicCheckbox(
                    value: false,
                    label: l10n.iconExample,
                    dense: true,
                    onChanged: (_) {},
                  ),
                ),
              ),
              Expanded(child: _example(l10n, c)),
              QuestBadge(picked),
            ],
          ),
        ] else
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: cutCorners(10, color: c.goldPale, width: 1.3),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _example(l10n, c),
                        Text(
                          l10n.iconExampleInfo,
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  QuestBadge(picked),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
