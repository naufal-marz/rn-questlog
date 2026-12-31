import 'package:flutter/material.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/xp.dart';
import '../habit/habit.dart';
import '../habit/habit_buttons.dart';
import '../kategori/category.dart';
import '../kategori/class_badge.dart';
import '../tugas/task.dart';
import 'hint.dart';

/// Gambar kecil di dalam panel petunjuk. Kosong kalau petunjuknya cukup
/// dengan kalimat.
Widget? hintPicture(BuildContext context, Hint hint, {String? subject}) {
  final picture = switch (hint) {
    Hint.dailyQuest => const _DailyQuest(),
    Hint.missed => const _Missed(),
    Hint.questline => const _Shapes(),
    Hint.habit => const _HabitKinds(),
    Hint.questClass => const _ClassBonus(),
    Hint.swipeDelete || Hint.dragDrop => null,
  };
  if (picture == null) return null;
  return MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: picture);
}

/// Kotak bersudut potong berwarna lembut.
class _Box extends StatelessWidget {
  const _Box({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: c.background,
        shape: cutCorners(12, color: c.goldPale, width: 1.3),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Segi delapan kecil berisi angka, centang, atau tombol habit.
class _Octagon extends StatelessWidget {
  const _Octagon({
    required this.size,
    required this.child,
    this.fill,
    this.glow,
  });

  final double size;
  final Widget child;
  final Color? fill;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return CustomPaint(
      painter: _OctagonPainter(fill ?? c.panel, c.gold, glow),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    );
  }
}

class _OctagonPainter extends CustomPainter {
  _OctagonPainter(this.fill, this.line, this.glow);

  final Color fill;
  final Color line;
  final Color? glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 2;
    final shape = octagon(center, radius);
    if (glow case final glow?) {
      canvas.drawPath(
        octagon(center, radius + 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = glow,
      );
    }
    canvas
      ..drawPath(shape, Paint()..color = fill)
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = line,
      );
  }

  @override
  bool shouldRepaint(_OctagonPainter old) =>
      old.fill != fill || old.line != line || old.glow != glow;
}

/// Tiga langkah menuju Api semangat.
class _DailyQuest extends StatelessWidget {
  const _DailyQuest();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    Widget line({bool lit = false}) => Expanded(
      child: Container(height: 3, color: lit ? c.accent : c.goldPale),
    );
    Widget step(int number) => _Octagon(
      size: 34,
      child: Text(
        '$number',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: c.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return _Box(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                _Octagon(
                  size: 36,
                  fill: c.button,
                  glow: c.glow,
                  child: Icon(Icons.check, size: 20, color: c.onButton),
                ),
                line(lit: true),
                line(),
                step(2),
                line(),
                step(3),
                line(),
                line(),
                _Octagon(
                  size: 46,
                  glow: c.flame.withValues(alpha: 0.18),
                  child: Icon(
                    Icons.local_fire_department_outlined,
                    size: 22,
                    color: c.danger,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.hintDailyProgress(1),
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
              Text(
                '+$dailyQuestXp XP',
                style: TextStyle(
                  color: c.goldTitle,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Contoh tugas sebelum dan sesudah ditandai Terlewat.
class _Missed extends StatelessWidget {
  const _Missed();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    Widget task(String info, Color title, Color note) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.hintMissedExample,
          style: TextStyle(
            color: title,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(info, style: TextStyle(color: note, fontSize: 13)),
      ],
    );
    return _Box(
      child: Row(
        children: [
          Expanded(child: task(l10n.hintMissedDue, c.text, c.danger)),
          Icon(Icons.arrow_forward, color: c.gold, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: task(l10n.hintMissedDone, c.textSecondary, c.missedMark),
          ),
          Container(
            width: 42,
            height: 22,
            padding: const EdgeInsets.all(3),
            alignment: Alignment.centerRight,
            decoration: ShapeDecoration(
              color: c.button,
              shape: cutCorners(8, color: c.gold, width: 1.2),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: c.panel,
                shape: cutCorners(5, color: c.gold, width: 1),
              ),
              child: const SizedBox.square(dimension: 16),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dua bentuk questline.
class _Shapes extends StatelessWidget {
  const _Shapes();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    Widget card(Widget drawing, String name, String info) => Expanded(
      child: _Box(
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: SizedBox(height: 62, child: drawing)),
            const SizedBox(height: 10),
            Text(
              name,
              style: TextStyle(
                color: c.text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(info, style: TextStyle(color: c.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );

    Widget step(int number) => _Octagon(
      size: 28,
      fill: number == 1 ? c.button : null,
      child: Text(
        '$number',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: number == 1 ? c.onButton : c.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    Widget join(Color color) => Container(width: 10, height: 3, color: color);
    Widget item(IconData icon, double length) => Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: icon == Icons.check_circle ? c.accent : c.gold,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(width: length, height: 4, color: c.goldPale),
        ),
      ],
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          card(
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  step(1),
                  join(c.accent),
                  step(2),
                  join(c.goldPale),
                  step(3),
                ],
              ),
            ),
            l10n.shapeStaged,
            l10n.hintStagedInfo,
          ),
          const SizedBox(width: 10),
          card(
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                item(Icons.check_circle, 74),
                item(Icons.check_circle, 56),
                item(Icons.radio_button_unchecked, 66),
              ],
            ),
            l10n.shapeList,
            l10n.hintListInfo,
          ),
        ],
      ),
    );
  }
}

/// Tiga jenis habit dan tombolnya.
class _HabitKinds extends StatelessWidget {
  const _HabitKinds();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    // Tombol yang sama dengan di layar Habit, tanpa bisa ditekan.
    Widget button(HabitType type) => IgnorePointer(
      child: HabitPlates(
        habit: Habit(id: '', name: '', icon: '', type: type, start: today()),
        mark: null,
        scale: 0.8,
        onChanged: (_) {},
      ),
    );
    Widget row(String name, String info, Widget end) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: bodyFont,
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  info,
                  style: TextStyle(color: c.textSecondary, fontSize: 13.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ExcludeSemantics(child: SizedBox(width: 48, child: end)),
        ],
      ),
    );
    final line = Divider(height: 1, color: c.divider);
    return Column(
      children: [
        row(
          l10n.habitTraining,
          l10n.hintHabitTraining,
          button(HabitType.training),
        ),
        line,
        row(l10n.habitVow, l10n.hintHabitVow, button(HabitType.vow)),
        line,
        row(
          l10n.habitTemptation,
          l10n.hintHabitTemptation,
          button(HabitType.temptation),
        ),
      ],
    );
  }
}

/// Contoh bonus Scholar pada tugas sulit.
class _ClassBonus extends StatelessWidget {
  const _ClassBonus();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    const scholar = QuestClass.scholar;
    final base = Difficulty.hard.xp;
    final bonus = taskXp(
      Difficulty.hard,
      categoryClass: scholar,
      playerClass: scholar,
    );
    // Di web cukup satu baris, seperti gambarnya.
    final oneRow =
        wideLayout(context) && MediaQuery.textScalerOf(context).scale(1) <= 1.1;
    final before = Text(
      '$base XP',
      style: TextStyle(
        color: c.textSecondary,
        fontSize: 15,
        decoration: TextDecoration.lineThrough,
      ),
    );
    final arrow = Icon(Icons.arrow_forward, color: c.gold, size: 22);
    final after = Text(
      '$bonus XP',
      style: TextStyle(
        fontFamily: titleFont,
        color: c.text,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    );
    return _Box(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              const ExcludeSemantics(child: ClassBadge(scholar)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scholar.label,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.hintClassTask(l10n.categoryStudy),
                      style: TextStyle(color: c.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),
              if (oneRow) ...[
                before,
                const SizedBox(width: 8),
                arrow,
                const SizedBox(width: 8),
                after,
              ],
            ],
          ),
          if (!oneRow) ...[
            Divider(height: 24, color: c.divider),
            Row(
              children: [
                before,
                const SizedBox(width: 12),
                arrow,
                const SizedBox(width: 12),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: after,
                  ),
                ),
                Text(
                  '+${bonus - base} XP',
                  style: TextStyle(
                    color: c.goldTitle,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
