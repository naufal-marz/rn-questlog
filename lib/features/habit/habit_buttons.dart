import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../game/habit_history.dart';
import 'habit.dart';
import 'habit_repository.dart';

/// Tombol + dan - yang mencatat hari [day] saat ditekan. Menekan tombol yang
/// sudah menyala membatalkan catatannya.
class HabitButtons extends ConsumerWidget {
  const HabitButtons({
    super.key,
    required this.history,
    required this.day,
    this.scale = 1,
    this.onMarked,
  });

  final HabitHistory history;
  final DateTime day;
  final double scale;

  /// Dipanggil setelah tersimpan, dengan catatan barunya.
  final ValueChanged<HabitMark?>? onMarked;

  @override
  Widget build(BuildContext context, WidgetRef ref) => HabitPlates(
    habit: history.habit,
    mark: history.marks[day],
    scale: scale,
    onChanged: (mark) async {
      final repository = await ref.read(habitRepositoryProvider.future);
      await repository.mark(history.habit.id, day, mark);
      onMarked?.call(mark);
    },
  );
}

/// Bentuk tombolnya, sesuai tipe habitnya. Pada Ikrar keduanya digabung, + di
/// atas dan - di bawah.
class HabitPlates extends StatelessWidget {
  const HabitPlates({
    super.key,
    required this.habit,
    required this.mark,
    required this.onChanged,
    this.scale = 1,
  });

  final Habit habit;

  /// Yang menyala.
  final HabitMark? mark;

  /// Kosong kalau tombol yang menyala ditekan lagi.
  final ValueChanged<HabitMark?> onChanged;

  /// Ukuran gambarnya. Area sentuhnya tidak ikut mengecil sebanyak itu.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget button(HabitMark mark, _Part part) => _PlateButton(
      part: part,
      scale: scale,
      icon: mark == HabitMark.plus ? Icons.add : Icons.remove,
      label: switch (mark) {
        HabitMark.plus => l10n.markPlus(habit.name),
        _ when habit.type == HabitType.vow => l10n.markMinus(habit.name),
        _ => l10n.markSlip(habit.name),
      },
      lit: this.mark == mark,
      onTap: () => onChanged(this.mark == mark ? null : mark),
    );

    return switch (habit.type) {
      HabitType.training => button(HabitMark.plus, _Part.whole),
      HabitType.temptation => button(HabitMark.minus, _Part.whole),
      HabitType.vow => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(HabitMark.plus, _Part.top),
          button(HabitMark.minus, _Part.bottom),
        ],
      ),
    };
  }
}

enum _Part { whole, top, bottom }

/// Lempeng segi delapan, utuh atau separuh. Area sentuhnya lebih besar
/// daripada gambarnya, supaya tidak salah tekan.
class _PlateButton extends StatelessWidget {
  const _PlateButton({
    required this.part,
    required this.scale,
    required this.icon,
    required this.label,
    required this.lit,
    required this.onTap,
  });

  final _Part part;
  final double scale;
  final IconData icon;
  final String label;

  /// Sudah ditekan di hari itu.
  final bool lit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      button: true,
      toggled: lit,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: lit ? 1 : 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeInOut,
              builder: (_, t, _) => CustomPaint(
                painter: _PlatePainter(c, part, t, scale),
                child: SizedBox(
                  width: math.max(48, 60 * scale),
                  height: part == _Part.whole
                      ? math.max(48, 58 * scale)
                      : math.max(36, 46 * scale),
                  child: Align(
                    alignment: switch (part) {
                      _Part.whole => Alignment.center,
                      // Tengah separuh lempengnya, bukan area sentuhnya.
                      _Part.top => const Alignment(0, 0.45),
                      _Part.bottom => const Alignment(0, -0.45),
                    },
                    child: Icon(
                      icon,
                      size: 21 * math.max(scale, 0.8),
                      color: Color.lerp(c.accent, c.panel, t),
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

class _PlatePainter extends CustomPainter {
  _PlatePainter(this.colors, this.part, this.t, this.scale);

  final RelicColors colors;
  final _Part part;

  /// 0 belum ditekan, 1 menyala.
  final double t;
  final double scale;

  static Path _plate(Rect r, double cut, _Part part) {
    final top = part == _Part.bottom ? 0.0 : cut;
    final bottom = part == _Part.top ? 0.0 : cut;
    return Path()..addPolygon([
      Offset(r.left + top, r.top),
      Offset(r.right - top, r.top),
      Offset(r.right, r.top + top),
      Offset(r.right, r.bottom - bottom),
      Offset(r.right - bottom, r.bottom),
      Offset(r.left + bottom, r.bottom),
      Offset(r.left, r.bottom - bottom),
      Offset(r.left, r.top + top),
    ], true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    canvas.scale(scale);
    final Size(width: w, height: h) = size / scale;
    final box = switch (part) {
      _Part.whole => Rect.fromCenter(
        center: Offset(w / 2, h / 2),
        width: 46,
        height: 46,
      ),
      _Part.top => Rect.fromLTRB(w / 2 - 23, h - 34, w / 2 + 23, h),
      _Part.bottom => Rect.fromLTRB(w / 2 - 23, 0, w / 2 + 23, 34),
    };
    // Sinar dan garis dalamnya tidak melewati sambungan kedua lempeng.
    Rect grow(double by) => Rect.fromLTRB(
      box.left - by,
      box.top - (part == _Part.bottom && by > 0 ? 0 : by),
      box.right + by,
      box.bottom + (part == _Part.top && by > 0 ? 0 : by),
    );
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;

    final plate = _plate(box, 13, part);
    canvas
      ..drawPath(_plate(grow(3), 14, part), Paint()..color = c.glow)
      ..drawPath(plate, Paint()..color = Color.lerp(c.panel, c.accent, t)!)
      ..drawPath(plate, line(c.gold, 1.4))
      ..drawPath(
        _plate(grow(-4), 11, part),
        line(Color.lerp(c.goldPale, c.accentSoft, t)!, 0.9),
      );
    if (part != _Part.bottom) return;
    // Permata kecil di kedua ujung sambungan.
    for (final x in [box.left, box.right]) {
      final gem = Path()
        ..addPolygon([
          Offset(x - 4, 0),
          Offset(x, -4),
          Offset(x + 4, 0),
          Offset(x, 4),
        ], true);
      canvas
        ..drawPath(gem, Paint()..color = c.panel)
        ..drawPath(gem, line(c.gold, 1.2));
    }
  }

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.t != t ||
      old.part != part ||
      old.scale != scale ||
      old.colors != colors;
}
