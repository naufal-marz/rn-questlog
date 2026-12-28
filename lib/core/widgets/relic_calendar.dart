import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import '../time/dates.dart';
import 'relic_panel.dart';
import 'relic_shapes.dart';

/// Satu bulan dengan tombol pindah bulan. Isi tiap tanggal dibuat [cell].
class RelicMonth extends StatefulWidget {
  const RelicMonth({
    super.key,
    required this.initial,
    required this.first,
    required this.cell,
    this.last,
    this.cellHeight = 46,
    this.framed = false,
  });

  /// Bulan yang tampil pertama kali.
  final DateTime initial;

  /// Bulan sebelum [first] dan sesudah [last] tidak bisa dibuka.
  final DateTime first;
  final DateTime? last;
  final double cellHeight;
  final Widget Function(DateTime day) cell;

  /// Tombol bulannya berbingkai segi delapan, dan ada garis di bawah nama
  /// harinya. Dipakai pemilih tanggal.
  final bool framed;

  @override
  State<RelicMonth> createState() => _RelicMonthState();
}

class _RelicMonthState extends State<RelicMonth> {
  late var _month = _monthOf(widget.initial);

  static DateTime _monthOf(DateTime day) => DateTime(day.year, day.month);

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final locale = l10n.localeName;
    final monday = mondayOf(_month);
    final lastDay = DateTime(_month.year, _month.month + 1, 0);
    final weeks = (_month.weekday - 1 + lastDay.day + 6) ~/ 7;
    final last = widget.last;
    final framed = widget.framed;
    final arrow = framed
        ? IconButton.styleFrom(
            padding: EdgeInsets.zero,
            fixedSize: const Size.square(34),
            minimumSize: const Size.square(34),
            tapTargetSize: MaterialTapTargetSize.padded,
            shape: cutCorners(10, color: c.gold, width: 1.4),
          )
        : null;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l10n.previousMonth,
                style: arrow,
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
                    fontSize: framed ? 20 : 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.followingMonth,
                style: arrow,
                color: c.accent,
                onPressed: last == null || _month.isBefore(_monthOf(last))
                    ? () => _move(1)
                    : null,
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
          if (framed)
            Divider(height: 12, color: c.divider)
          else
            const SizedBox(height: 4),
          for (var week = 0; week < weeks; week++)
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(child: _slot(addDays(monday, week * 7 + i))),
              ],
            ),
        ],
      ),
    );
  }

  Widget _slot(DateTime day) => SizedBox(
    height: widget.cellHeight,
    child: day.month == _month.month ? widget.cell(day) : null,
  );
}

/// Kalender satu bulan di dalam panel. Tanggal sebelum [first] tidak bisa
/// dipilih.
class RelicCalendar extends StatelessWidget {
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
  Widget build(BuildContext context) => RelicPanel(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
    child: RelicMonth(
      initial: selected ?? first,
      first: first,
      cell: (day) => _cell(context, day),
    ),
  );

  Widget _cell(BuildContext context, DateTime day) {
    final c = context.relic;
    final locale = AppLocalizations.of(context).localeName;
    final picked = day == selected;
    final open = !day.isBefore(first);
    final within = switch ((selected, through)) {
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
        onTap: open ? () => onPicked(day) : null,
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
                fontWeight: picked || day == first
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
