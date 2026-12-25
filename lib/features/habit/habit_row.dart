import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../game/habit_history.dart';
import 'habit.dart';
import 'habit_buttons.dart';
import 'habit_detail.dart';
import 'habit_labels.dart';

/// Habit yang sedang dibuka di panel kanan. Barisnya diberi bingkai biru.
final ValueNotifier<String?> openedHabit = ValueNotifier(null);

/// Satu habit di tab Habit: ikon, nama, tanda tujuh hari, streak, dan
/// tombolnya. Baris ditekan untuk membuka detailnya.
class HabitRow extends StatelessWidget {
  const HabitRow(this.history, {super.key});

  final HabitHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final habit = history.habit;
    final today = history.today;
    void open() => openHabitDetail(context, habit.id);

    final dueToday = history.isDue(today) || history.marks.containsKey(today);
    final forgot =
        habit.type == HabitType.vow &&
        history.on(history.yesterday) == HabitDay.pending;
    final small = TextStyle(
      color: c.textSecondary,
      fontSize: 12.5,
      height: 1.3,
    );
    final name = Text(
      habit.name,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: c.text,
        fontSize: 15.5,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
    );
    final note = forgot
        ? Text(
            l10n.fillYesterday,
            style: small.copyWith(
              color: c.accent,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: c.accent,
            ),
          )
        : Text(
            dueToday ? history.bestLabel(l10n) : history.nextLabel(l10n),
            style: small,
          );

    final row = LayoutBuilder(
      builder: (context, box) {
        final roomy = box.maxWidth >= 470;
        return Row(
          children: [
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: open,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 76),
                      child: Row(
                        children: [
                          RelicMedallion(
                            icon: habitIcon(habit.icon),
                            size: 44,
                            color: c.accent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                name,
                                if (!roomy)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 3,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: HabitDots(history),
                                    ),
                                  ),
                                note,
                              ],
                            ),
                          ),
                          if (roomy) ...[
                            const SizedBox(width: 12),
                            HabitDots(history, letters: true),
                            const SizedBox(width: 14),
                          ],
                          _Streak(history),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 60,
              child: dueToday
                  ? HabitButtons(
                      history: history,
                      day: today,
                      onMarked: (mark) =>
                          encourageAfter(context, history, mark),
                    )
                  : null,
            ),
          ],
        );
      },
    );

    return OpenedHabitFrame(
      id: habit.id,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: row,
      ),
    );
  }
}

/// Bingkai biru di sekeliling habit yang sedang dibuka di panel kanan.
class OpenedHabitFrame extends StatelessWidget {
  const OpenedHabitFrame({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final accent = context.relic.accent;
    return ValueListenableBuilder(
      valueListenable: openedHabit,
      builder: (_, opened, child) => DecoratedBox(
        decoration: ShapeDecoration(
          shape: cutCorners(
            10,
            color: opened == id ? accent : accent.withValues(alpha: 0),
            width: 1.6,
          ),
        ),
        child: child,
      ),
      child: child,
    );
  }
}

/// Pesan yang menyemangati setelah tombol - memutus streak.
void encourageAfter(
  BuildContext context,
  HabitHistory history,
  HabitMark? mark,
) {
  if (mark != HabitMark.minus || history.best == 0 || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('${l10n.streakLostTitle}. ${l10n.streakLostBody}'),
      ),
    );
}

class _Streak extends StatelessWidget {
  const _Streak(this.history);

  final HabitHistory history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final alive = history.streak > 0;
    return SizedBox(
      width: 66,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreakFlame(size: 18, lit: alive),
                const SizedBox(width: 4),
                Text(
                  '${history.streak}',
                  style: TextStyle(
                    fontFamily: titleFont,
                    color: alive ? c.text : c.textSecondary,
                    fontSize: 22,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              history.habit.type == HabitType.temptation
                  ? l10n.cleanDays
                  : l10n.streakWord,
              style: TextStyle(color: c.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lambang streak. Abu-abu kalau streaknya 0.
class StreakFlame extends StatelessWidget {
  const StreakFlame({super.key, required this.size, required this.lit});

  final double size;
  final bool lit;

  @override
  Widget build(BuildContext context) => Icon(
    Icons.local_fire_department_outlined,
    size: size,
    color: lit ? context.relic.danger : context.relic.textSecondary,
  );
}

/// Tanda tujuh hari terakhir, yang paling kanan hari ini.
class HabitDots extends StatelessWidget {
  const HabitDots(this.history, {super.key, this.letters = false});

  final HabitHistory history;

  /// Dengan huruf depan harinya di bawah tiap tanda.
  final bool letters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var ago = 6; ago >= 0; ago--)
          Builder(
            builder: (_) {
              final day = addDays(history.today, -ago);
              final now = ago == 0;
              return Semantics(
                label: letters ? habitDayLabel(history, day, l10n) : null,
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomPaint(
                      size: Size(letters ? 20 : 15.5, 15),
                      painter: _DotPainter(
                        c,
                        history.on(day),
                        now: now,
                        quiet: history.habit.type == HabitType.training,
                      ),
                    ),
                    if (letters)
                      Text(
                        weekdayName(day.weekday, l10n.localeName)[0],
                        style: TextStyle(
                          color: now ? c.accent : c.textSecondary,
                          fontSize: 11,
                          height: 1.4,
                          fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter(
    this.colors,
    this.state, {
    required this.now,
    required this.quiet,
  });

  final RelicColors colors;
  final HabitDay state;
  final bool now;

  /// Latihan yang terlewat tidak ditandai merah.
  final bool quiet;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    const r = 5.3;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    if (now) canvas.drawCircle(center, r + 1.9, Paint()..color = c.glow);
    switch (state) {
      case HabitDay.kept:
        canvas.drawCircle(center, r, Paint()..color = c.accent);
      case HabitDay.open:
        canvas
          ..drawCircle(center, r, Paint()..color = c.panel)
          ..drawCircle(center, r, line(c.accent, 1.5));
      case HabitDay.missed when !quiet:
        canvas
          ..drawCircle(center, r, Paint()..color = c.panel)
          ..drawCircle(center, r, line(c.danger, 1.4))
          ..drawLine(
            center - const Offset(2.2, 0),
            center + const Offset(2.2, 0),
            line(c.danger, 1.4),
          );
      case HabitDay.pending when !quiet:
        for (var i = 0; i < 7; i++) {
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: r),
            i * 0.8976,
            0.5,
            false,
            line(c.gold, 1.4),
          );
        }
      case HabitDay.off:
        canvas.drawCircle(center, 1.6, Paint()..color = c.chipBorder);
      case _:
        canvas.drawCircle(center, r, line(c.goldPale, 1.4));
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.state != state ||
      old.now != now ||
      old.quiet != quiet ||
      old.colors != colors;
}
