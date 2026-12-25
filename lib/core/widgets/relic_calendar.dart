import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import '../time/dates.dart';
import 'relic_panel.dart';
import 'relic_shapes.dart';

/// Kalender satu bulan di dalam panel. Tanggal sebelum [first] tidak bisa
/// dipilih.
class RelicCalendar extends StatefulWidget {
  const RelicCalendar({
    super.key,
    required this.selected,
    required this.first,
    required this.onPicked,
    this.through,
  });

  final DateTime? selected;
  final DateTime first;

  /// Hari terakhir rentangnya. Hari sesudah [selected] sampai hari ini diberi
  /// warna muda.
  final DateTime? through;
  final ValueChanged<DateTime> onPicked;

  @override
  State<RelicCalendar> createState() => _RelicCalendarState();
}

class _RelicCalendarState extends State<RelicCalendar> {
  late var _month = _monthOf(widget.selected ?? widget.first);

  static DateTime _monthOf(DateTime day) => DateTime(day.year, day.month);

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final locale = l10n.localeName;
    final monday = mondayOf(_month);
    final last = DateTime(_month.year, _month.month + 1, 0);
    final weeks = (_month.weekday - 1 + last.day + 6) ~/ 7;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: RelicPanel(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l10n.previousMonth,
                  color: c.accent,
                  onPressed: _month.isAfter(_monthOf(widget.first))
                      ? () => _move(-1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(locale).format(_month),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: c.goldTitle,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.followingMonth,
                  color: c.accent,
                  onPressed: () => _move(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        DateFormat.E(locale).format(addDays(monday, i)),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: c.textSecondary, fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            for (var week = 0; week < weeks; week++)
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(child: _cell(addDays(monday, week * 7 + i))),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(DateTime day) {
    if (day.month != _month.month) return const SizedBox(height: 46);
    final c = context.relic;
    final locale = AppLocalizations.of(context).localeName;
    final picked = day == widget.selected;
    final open = !day.isBefore(widget.first);
    final within = switch ((widget.selected, widget.through)) {
      (final from?, final to?) => day.isAfter(from) && !day.isAfter(to),
      _ => false,
    };
    return Semantics(
      button: true,
      enabled: open,
      selected: picked,
      label: DateFormat.yMMMMEEEEd(locale).format(day),
      excludeSemantics: true,
      child: InkResponse(
        radius: 24,
        onTap: open ? () => widget.onPicked(day) : null,
        child: SizedBox(
          height: 46,
          child: Center(
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: picked
                  ? ShapeDecoration(
                      color: c.accent,
                      shape: cutCorners(11, color: c.gold, width: 1.4),
                    )
                  : within
                  ? ShapeDecoration(color: c.glow, shape: cutCorners(11))
                  : null,
              child: Text(
                '${day.day}',
                style: TextStyle(
                  color: picked
                      ? c.panel
                      : open
                      ? c.text
                      : c.textSecondary.withValues(alpha: 0.5),
                  fontSize: 16,
                  fontWeight: picked || day == widget.first
                      ? FontWeight.w700
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
