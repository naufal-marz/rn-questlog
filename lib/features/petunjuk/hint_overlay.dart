import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import 'hint.dart';
import 'hint_anchor.dart';
import 'hint_picture.dart';

/// Latar redup di belakang petunjuk.
const hintDim = Color(0x941C3444);

/// Menampilkan satu petunjuk. Hasilnya `true` kalau ditutup pengguna, lewat
/// tombol, mengetuk yang redup, Kembali, atau Esc.
Future<bool> showHint(
  BuildContext context,
  Hint hint,
  HintAnchorState anchor,
) async {
  final rect = anchor.rect;
  final part = anchor.part;
  if (rect == null || part == null) return false;
  final ratio = MediaQuery.devicePixelRatioOf(context);
  final picture = anchor.capture(ratio);
  final subject = anchor.widget.subject;
  final detail = anchor.widget.detail;
  var closed = false;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: AppLocalizations.of(context).hintGotIt,
    barrierColor: Colors.transparent,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220),
    transitionBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
    pageBuilder: (context, _, _) => PopScope(
      // Kembali dan Esc dihitung sudah dilihat. Halaman yang pindah sendiri
      // tidak.
      onPopInvokedWithResult: (didPop, _) => closed = true,
      child: _HintView(
        hint: hint,
        // Jendelanya bisa diubah ukurannya selagi petunjuknya terbuka.
        target: () => anchor.rect ?? rect,
        part: part,
        picture: picture,
        ratio: ratio,
        subject: subject,
        detail: detail,
      ),
    ),
  );
  // Gambarnya masih dipakai selama memudar.
  if (picture != null) {
    Future<void>.delayed(const Duration(seconds: 1), picture.dispose);
  }
  return closed;
}

enum _Side { below, above, right, left }

class _HintView extends StatelessWidget {
  const _HintView({
    required this.hint,
    required this.target,
    required this.part,
    required this.picture,
    required this.ratio,
    required this.subject,
    required this.detail,
  });

  final Hint hint;
  final Rect Function() target;
  final Rect part;
  final ui.Image? picture;
  final double ratio;
  final String? subject;
  final String? detail;

  /// Jarak panel dari bagian yang disorot, cukup untuk panahnya.
  static const _gap = 18.0;

  /// Perkiraan tinggi panel pada ukuran teks biasa.
  double get _height => switch (hint) {
    Hint.dailyQuest => 305,
    Hint.swipeDelete => 215,
    Hint.missed => 320,
    Hint.dragDrop => 230,
    Hint.questline => 345,
    Hint.habit => 405,
    Hint.questClass => 340,
  };

  /// Titik yang ditunjuk panah. Pada bagian yang lebar, yang ditunjuk isinya
  /// yang dibicarakan: tulisan Daily Quest di kanan, +20% di kiri.
  double _pointed(Rect plate, bool wide) => switch (hint) {
    Hint.dailyQuest when !wide => plate.left + plate.width * 0.815,
    Hint.questClass when !wide => plate.left + 58,
    // Di Detail tugas yang ditunjuk tombolnya, di daftar saklarnya.
    Hint.missed when !wide && detail == 'tombol' =>
      plate.left + plate.width * 0.67,
    Hint.missed when !wide => plate.right - 44,
    // Di web, saklarnya ada di kiri tiga tombol baris itu.
    Hint.missed when detail != 'tombol' && plate.width > 700 =>
      plate.right - 276,
    _ => plate.center.dx,
  };

  /// Bingkai terang di sekitar bagian yang disorot.
  Rect _plate(Rect rect, Size screen, bool wide) {
    if (hint == Hint.habit && !wide) {
      return Rect.fromCircle(
        center: rect.center,
        radius: rect.longestSide / 2 + 9,
      );
    }
    var plate = rect.inflate(switch (hint) {
      Hint.dailyQuest || Hint.missed => 10.0,
      Hint.questline => 9.0,
      _ => 6.0,
    });
    // Baris tugas yang digambar tergeser punya ruang untuk jarinya.
    if (hint == Hint.dragDrop && !wide) {
      plate = Rect.fromLTRB(
        plate.left,
        plate.top,
        plate.right,
        plate.bottom + 48,
      );
    }
    return Rect.fromLTRB(
      math.max(plate.left, 8),
      plate.top,
      math.min(plate.right, screen.width - 8),
      plate.bottom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screen = media.size;
    final wide = wideLayout(context);
    final rect = target();
    final plate = _plate(rect, screen, wide);
    final scale = media.textScaler.scale(1).clamp(1.0, 2.0);
    final width = math.min(wide ? 390.0 : 358.0, screen.width - 32);
    final top = media.padding.top + 8;
    final bottom = screen.height - media.padding.bottom - 8;
    final need = _height * scale;

    final below = bottom - plate.bottom - _gap;
    final above = plate.top - top - _gap;
    var side = below >= need || below >= above ? _Side.below : _Side.above;
    if (below < need && above >= need) side = _Side.above;
    if (wide) {
      if (hint == Hint.missed || hint == Hint.habit) {
        if (screen.width - plate.right - _gap - 16 >= width) side = _Side.right;
      }
      // Di panel Detail Tugas, yang lega ada di sebelah kirinya.
      if ((hint == Hint.questClass ||
              hint == Hint.missed && side != _Side.right) &&
          plate.left - _gap - 16 >= width) {
        side = _Side.left;
      }
    }
    final beside = side == _Side.right || side == _Side.left;
    final room = switch (side) {
      _Side.below => below,
      _Side.above => above,
      _ => bottom - top,
    };
    // Kalau tidak ada sisi yang cukup, panelnya menutupi sebagian sorotan dan
    // isinya bisa digulir.
    final cramped = !beside && room < math.min(need, bottom - top) * 0.85;

    final left = switch (side) {
      _Side.right => plate.right + _gap,
      _Side.left => plate.left - _gap - width,
      _ when !wide => (screen.width - width) / 2,
      _ =>
        (plate.center.dx - width / 2)
            .clamp(16.0, math.max(16.0, screen.width - width - 16))
            .toDouble(),
    };
    final sideTop =
        (hint == Hint.questClass
                ? plate.center.dy - need / 2 - 30
                : plate.top - 12)
            .clamp(top, math.max(top, bottom - need))
            .toDouble();

    final panel = _Panel(
      hint: hint,
      subject: subject,
      detail: detail,
      maxHeight: cramped
          ? bottom - top
          : beside
          // Di samping, panel mulai dari sideTop. Jangan sampai lewat layar.
          ? bottom - sideTop
          : room,
      arrow: cramped ? null : side,
      // Letak ujung panah dari sisi kiri atau atas panel.
      arrowAt: beside
          ? (plate.center.dy - sideTop).clamp(34.0, math.max(34.0, need - 40))
          : (_pointed(plate, wide) - left).clamp(34.0, width - 34),
    );

    return Stack(
      children: [
        // Halamannya redup dan tidak bisa dipakai. Mengetuknya menutup.
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () => Navigator.of(context).maybePop(),
            child: const ColoredBox(color: hintDim),
          ),
        ),
        Positioned.fromRect(
          rect: plate,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: _SpotPainter(
                  hint: hint,
                  colors: context.relic,
                  wide: wide,
                  // Letak bagian aslinya di dalam bingkai terang.
                  content: rect.shift(-plate.topLeft),
                  part: part,
                  picture: picture,
                  ratio: ratio,
                  subject: subject,
                  detail: detail,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: left,
          width: width,
          top: cramped
              ? null
              : switch (side) {
                  _Side.below => plate.bottom + _gap,
                  _Side.above => null,
                  _ => sideTop,
                },
          bottom: cramped
              ? screen.height - bottom
              : side == _Side.above
              ? screen.height - plate.top + _gap
              : null,
          child: panel,
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.hint,
    required this.subject,
    required this.detail,
    required this.maxHeight,
    required this.arrow,
    required this.arrowAt,
  });

  final Hint hint;
  final String? subject;
  final String? detail;
  final double maxHeight;
  final _Side? arrow;
  final double arrowAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final body = TextStyle(
      color: c.text,
      fontSize: wide ? 15.5 : 14.5,
      height: 1.3,
    );
    final title = switch (hint) {
      Hint.dailyQuest => l10n.dailyQuest,
      Hint.swipeDelete => l10n.hintSwipeTitle,
      Hint.questline => l10n.tabQuestline,
      Hint.habit => l10n.hintHabitTitle,
      Hint.questClass => 'Class',
      Hint.dragDrop => l10n.hintMoveTitle,
      Hint.missed => l10n.hintMissedTitle,
    };
    final text = switch (hint) {
      Hint.dailyQuest => l10n.hintDailyText,
      Hint.swipeDelete => l10n.hintSwipeText,
      Hint.questline => l10n.hintQuestlineText,
      Hint.habit => l10n.hintHabitText,
      Hint.questClass => l10n.hintClassText,
      Hint.dragDrop => wide ? l10n.hintMoveWide : l10n.hintMovePhone,
      Hint.missed => l10n.hintMissedText,
    };
    final picture = hintPicture(context, hint, subject: subject);

    final panel = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Material(
        type: MaterialType.transparency,
        child: RelicPanel(
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: math.max(200, maxHeight)),
            // Tombolnya tetap terlihat walau isinya harus digulir.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            CustomPaint(
                              painter: _BulbBox(c),
                              child: SizedBox.square(
                                dimension: 36,
                                child: Icon(
                                  Icons.lightbulb_outline,
                                  size: 20,
                                  color: c.accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontFamily: titleFont,
                                  color: c.goldTitle,
                                  fontSize: wide ? 20 : 19.5,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (hint == Hint.swipeDelete)
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '$text\n${l10n.hintSwipeBefore}',
                                ),
                                TextSpan(
                                  text: l10n.undo,
                                  style: TextStyle(
                                    color: c.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: l10n.hintSwipeAfter),
                              ],
                            ),
                            style: body,
                          )
                        else
                          Text(text, style: body),
                        if (picture != null) ...[
                          const SizedBox(height: 14),
                          picture,
                        ],
                        if (hint == Hint.missed) ...[
                          const SizedBox(height: 12),
                          Text(
                            l10n.hintMissedFooter,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
                  child: RelicButton(
                    label: l10n.hintGotIt,
                    oneLine: true,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final side = arrow;
    if (side == null) return panel;
    return CustomPaint(
      foregroundPainter: _ArrowPainter(c, side, arrowAt),
      child: panel,
    );
  }
}

/// Segi delapan di sekitar lampu petunjuk.
class _BulbBox extends CustomPainter {
  _BulbBox(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas
      ..drawPath(
        octagon(center, 19),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = colors.glow,
      )
      ..drawPath(octagon(center, 17), Paint()..color = colors.panel)
      ..drawPath(
        octagon(center, 17),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = colors.gold,
      );
  }

  @override
  bool shouldRepaint(_BulbBox old) => old.colors != colors;
}

/// Segitiga di tepi panel yang menunjuk ke bagian yang disorot.
class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.colors, this.side, this.at);

  final RelicColors colors;
  final _Side side;
  final double at;

  @override
  void paint(Canvas canvas, Size size) {
    const half = 16.0;
    const long = 16.0;
    // Panel di bawah sorotan punya panah di tepi atasnya, dan seterusnya.
    final (from, tip, to) = switch (side) {
      _Side.below => (
        Offset(at - half, 1),
        Offset(at, 1 - long),
        Offset(at + half, 1),
      ),
      _Side.above => (
        Offset(at - half, size.height - 1),
        Offset(at, size.height - 1 + long),
        Offset(at + half, size.height - 1),
      ),
      _Side.right => (
        Offset(1, at - half),
        Offset(1 - long, at),
        Offset(1, at + half),
      ),
      _Side.left => (
        Offset(size.width - 1, at - half),
        Offset(size.width - 1 + long, at),
        Offset(size.width - 1, at + half),
      ),
    };
    final edge = Path()
      ..moveTo(from.dx, from.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(to.dx, to.dy);
    canvas
      ..drawPath(Path.from(edge)..close(), Paint()..color = colors.panel)
      ..drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = colors.gold,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.colors != colors || old.side != side || old.at != at;
}

/// Bingkai terang berisi bagian yang dijelaskan, digambar dari tampilan
/// aslinya.
class _SpotPainter extends CustomPainter {
  _SpotPainter({
    required this.hint,
    required this.colors,
    required this.wide,
    required this.content,
    required this.part,
    required this.picture,
    required this.ratio,
    required this.subject,
    required this.detail,
  });

  final Hint hint;
  final RelicColors colors;
  final bool wide;
  final Rect content;
  final Rect part;
  final ui.Image? picture;
  final double ratio;
  final String? subject;
  final String? detail;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final box = Offset.zero & size;
    final round = hint == Hint.habit && !wide;
    final shape = round
        ? (Path()..addOval(box))
        : cutCorners(12).getOuterPath(box);
    canvas.drawPath(
      shape,
      Paint()..color = hint == Hint.dailyQuest ? c.background : c.panel,
    );
    canvas
      ..save()
      ..clipPath(shape);
    switch (hint) {
      case Hint.swipeDelete:
        _swiped(canvas, size);
      case Hint.dragDrop:
        _dragged(canvas, size);
      default:
        _original(canvas, content);
    }
    canvas
      ..restore()
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = c.gold,
      );
  }

  void _original(Canvas canvas, Rect to) {
    final image = picture;
    if (image == null) return;
    canvas.drawImageRect(
      image,
      Rect.fromLTRB(
        part.left * ratio,
        part.top * ratio,
        part.right * ratio,
        part.bottom * ratio,
      ),
      to,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  /// Barisnya sudah tergeser ke kiri, dengan jejak jari.
  void _swiped(Canvas canvas, Size size) {
    const stop = 72.0;
    _original(canvas, content.shift(const Offset(-stop, 0)));
    final red = Rect.fromLTRB(
      size.width - stop - 8,
      8,
      size.width - 8,
      size.height - 8,
    );
    canvas.drawRect(red, Paint()..color = const Color(0xFFC46C60));
    _icon(
      canvas,
      Icons.delete_outline,
      red.center,
      26,
      const Color(0xFF8C241A),
    );
    final finger = Offset(red.left - 100, size.height / 2);
    canvas.drawLine(
      finger,
      finger + const Offset(56, 0),
      Paint()
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = colors.accent.withValues(alpha: 0.3),
    );
    _touch(canvas, finger);
  }

  /// Satu tugas sedang dibawa ke hari sebelahnya.
  void _dragged(Canvas canvas, Size size) {
    final c = colors;
    _original(canvas, content);
    // Barisnya memudar, karena sedang dibawa.
    if (!wide) {
      canvas.drawRect(
        Rect.fromLTRB(
          content.left + 8,
          content.bottom - 56,
          content.right - 8,
          content.bottom - 6,
        ),
        Paint()..color = c.panel.withValues(alpha: 0.6),
      );
    }
    var finger = Offset(size.width * 0.8, size.height - 30);
    var trail = const Offset(0, -46);
    // Papan lebar mengirim batas kolom tujuan, daftar HP mengirim nama hari.
    final column = detail?.startsWith('kolom:') ?? false
        ? detail!.substring(6).split(',').map(double.parse).toList()
        : null;
    if (wide) {
      final left = column?[0] ?? 0.5;
      final right = column?[1] ?? 1.0;
      final target = Rect.fromLTRB(
        content.left + content.width * left + 4,
        content.top + 4,
        content.left + content.width * right - 4,
        content.bottom - 4,
      );
      final shape = cutCorners(10).getOuterPath(target);
      canvas
        ..drawPath(shape, Paint()..color = c.accent.withValues(alpha: 0.1))
        ..drawPath(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = c.accent,
        );
      finger = Offset(target.center.dx + 16, content.bottom - 40);
      // Jejaknya mendatar, datang dari kolom asal.
      final source = left == 0 ? (right + 1) / 2 : left / 2;
      trail = Offset(
        content.left + content.width * source - (finger.dx - 6),
        0,
      );
    } else {
      // Hari sebelahnya, tempat tugasnya akan ditaruh.
      final next = Rect.fromLTRB(
        10,
        size.height - 46,
        size.width - 10,
        size.height - 6,
      );
      final shape = cutCorners(9).getOuterPath(next);
      canvas
        ..drawPath(shape, Paint()..color = c.glow)
        ..drawPath(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = c.accent,
        );
      final day = column == null ? detail : null;
      if (day != null) {
        _write(
          canvas,
          day,
          Offset(next.left + 14, next.center.dy),
          c.text,
          14,
          FontWeight.w700,
        );
      }
      finger = Offset(size.width - 68, next.center.dy);
    }
    final end = finger - const Offset(6, 8);
    canvas.drawLine(
      end + (wide ? trail : const Offset(0, -38)),
      end,
      Paint()
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..color = c.accent.withValues(alpha: 0.3),
    );
    _touch(canvas, finger);
    final title = subject;
    if (title == null) return;
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
      text: TextSpan(
        text: title,
        style: TextStyle(
          fontFamily: bodyFont,
          color: c.panel,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    )..layout(maxWidth: math.min(160, size.width - 48));
    final chip = Rect.fromLTWH(
      math.max(8, finger.dx - text.width - 12),
      finger.dy - 34,
      text.width + 28,
      34,
    );
    final shape = cutCorners(8).getOuterPath(chip);
    canvas
      ..drawPath(shape, Paint()..color = c.accent)
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = c.gold,
      );
    text.paint(
      canvas,
      Offset(chip.left + 14, chip.center.dy - text.height / 2),
    );
    text.dispose();
    if (wide) {
      _icon(
        canvas,
        Icons.near_me,
        finger + const Offset(6, 8),
        20,
        c.text,
        mirrored: true,
      );
    }
  }

  void _touch(Canvas canvas, Offset center) => canvas
    ..drawCircle(
      center,
      17,
      Paint()..color = colors.accent.withValues(alpha: 0.28),
    )
    ..drawCircle(
      center,
      17,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = colors.accent,
    );

  void _icon(
    Canvas canvas,
    IconData icon,
    Offset center,
    double size,
    Color color, {
    bool mirrored = false,
  }) {
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          fontSize: size,
          color: color,
        ),
      ),
    )..layout();
    canvas
      ..save()
      ..translate(center.dx, center.dy);
    if (mirrored) canvas.scale(-1, 1);
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    canvas.restore();
    text.dispose();
  }

  void _write(
    Canvas canvas,
    String value,
    Offset left,
    Color color,
    double size,
    FontWeight weight,
  ) {
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: bodyFont,
          color: color,
          fontSize: size,
          fontWeight: weight,
        ),
      ),
    )..layout();
    text.paint(canvas, Offset(left.dx, left.dy - text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(_SpotPainter old) =>
      old.colors != colors || old.content != content || old.picture != picture;
}
