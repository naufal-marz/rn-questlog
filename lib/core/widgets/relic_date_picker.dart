import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../device/wide_layout.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../theme/relic_colors.dart';
import '../time/dates.dart';
import 'relic_button.dart';
import 'relic_calendar.dart';
import 'relic_panel.dart';
import 'relic_shapes.dart';
import 'relic_sheet.dart';

/// Layar 21-3 Pemilih tanggal. Di HP berupa lembar bawah, di komputer kotak di
/// tengah layar. Hasilnya `null` kalau dibatalkan, dan `value` kosong kalau
/// yang dipilih "Tanpa tenggat".
///
/// [noneLabel] diisi hanya kalau tanggalnya boleh kosong. [asked] berarti
/// "Besok" dan pilihan kosong sudah ditawarkan sebelum pemilih ini dibuka,
/// jadi tidak diulang di sini. [subject] adalah nama tugas atau questlinenya.
Future<({DateTime? value})?> showRelicDatePicker(
  BuildContext context, {
  required String title,
  DateTime? initial,
  String? noneLabel,
  bool asked = false,
  String? subject,
}) {
  final picker = _PickerState(initial ?? today());
  Widget body(BuildContext context) => _Body(
    picker: picker,
    title: title,
    initial: initial,
    noneLabel: noneLabel,
    asked: asked,
    subject: subject,
  );
  Widget buttons(BuildContext context) => _Buttons(picker);

  if (!wideLayout(context)) {
    return showRelicSheet<({DateTime? value})>(
      context,
      builder: body,
      footer: buttons,
    );
  }
  return showDialog<({DateTime? value})>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 448),
        child: RelicPanel(
          padding: EdgeInsets.zero,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                    child: body(context),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(21, 0, 21, 15),
                  child: buttons(context),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tanggal yang sedang disorot. [jumps] naik saat pilihan cepat ditekan,
/// supaya kalendernya pindah ke bulan itu.
class _PickerState extends ChangeNotifier {
  _PickerState(this.selected);

  DateTime selected;
  int jumps = 0;

  void tap(DateTime day) {
    selected = day;
    notifyListeners();
  }

  void jump(DateTime day) {
    jumps++;
    tap(day);
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.picker,
    required this.title,
    required this.initial,
    required this.noneLabel,
    required this.asked,
    required this.subject,
  });

  final _PickerState picker;
  final String title;
  final DateTime? initial;
  final String? noneLabel;
  final bool asked;
  final String? subject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final now = today();
    final old = initial;
    // Tanggal lama tetap bisa ditampilkan, walau yang baru mulai hari ini.
    final first = old != null && old.isBefore(now) ? old : now;
    final latest = DateTime(now.year + 5, 12, 31);
    final last = old != null && old.isAfter(latest) ? old : latest;
    final chips = [
      if (!asked) (l10n.dayTomorrow, addDays(now, 1)),
      if (wide && now.weekday < DateTime.friday)
        (l10n.thisFriday, addDays(mondayOf(now), 4)),
      (l10n.nextWeek, addDays(mondayOf(now), 7)),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          RelicSectionTitle(title, info: subject)
        else
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: titleFont,
                      color: c.goldTitle,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.close,
                color: c.text,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        const SizedBox(height: 4),
        Wrap(
          alignment: wide ? WrapAlignment.center : WrapAlignment.start,
          spacing: 7,
          children: [
            for (final (label, day) in chips)
              RelicChip(
                label: label,
                selected: false,
                onTap: () => picker.jump(day),
              ),
            if (noneLabel case final label? when !asked)
              RelicChip(
                label: label,
                selected: false,
                onTap: () => Navigator.pop(context, (value: null)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        ListenableBuilder(
          listenable: picker,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RelicMonth(
                key: ValueKey(picker.jumps),
                initial: picker.selected,
                first: first,
                last: last,
                framed: true,
                cellHeight: wide ? 44 : 40,
                cell: (day) => _Day(
                  day: day,
                  selected: day == picker.selected,
                  open: !day.isBefore(now) && !day.isAfter(last),
                  onTap: () => picker.tap(day),
                ),
              ),
              const SizedBox(height: 10),
              _Chosen(picker.selected),
            ],
          ),
        ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.selected,
    required this.open,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final locale = AppLocalizations.of(context).localeName;
    final now = day == today();
    return Semantics(
      button: true,
      enabled: open,
      selected: selected,
      label: DateFormat.yMMMMEEEEd(locale).format(day),
      excludeSemantics: true,
      onTap: open ? onTap : null,
      child: InkResponse(
        radius: 22,
        onTap: open ? onTap : null,
        child: CustomPaint(
          painter: selected || now ? _DayPainter(c, selected: selected) : null,
          child: Center(
            child: Text(
              '${day.day}',
              style: TextStyle(
                color: selected
                    ? c.onButton
                    : now
                    ? c.accent
                    : open
                    ? c.text
                    : c.textSecondary.withValues(alpha: 0.55),
                fontSize: 16,
                fontWeight: selected || now ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segi delapan hari ini (pucat) dan hari terpilih (biru bergaris emas).
class _DayPainter extends CustomPainter {
  _DayPainter(this.colors, {required this.selected});

  final RelicColors colors;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final center = size.center(Offset.zero);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;
    final shape = octagon(center, 18);
    if (selected) {
      canvas
        ..drawPath(octagon(center, 19.5), stroke(c.glow, 4))
        ..drawPath(shape, Paint()..color = c.button)
        ..drawPath(shape, stroke(c.gold, 1.6));
    } else {
      canvas
        ..drawPath(shape, Paint()..color = c.focusFill)
        ..drawPath(shape, stroke(c.accentSoft, 1.4));
    }
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      old.colors != colors || old.selected != selected;
}

/// Kotak biru berisi tanggal lengkap dan jaraknya dari hari ini.
class _Chosen extends StatelessWidget {
  const _Chosen(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final days = daysBetween(today(), day);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: ShapeDecoration(
          color: c.glow,
          shape: cutCorners(12, color: c.accentSoft, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: ShapeDecoration(
                color: c.panel,
                shape: cutCorners(10, color: c.gold, width: 1.4),
              ),
              child: Icon(
                Icons.calendar_today_outlined,
                size: 17,
                color: c.accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.yMMMMEEEEd(l10n.localeName).format(day),
                    style: TextStyle(
                      color: c.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(switch (days) {
                    0 => l10n.dayToday,
                    1 => l10n.dayTomorrow,
                    > 1 => l10n.daysLeft(days),
                    _ => l10n.daysAgo(-days),
                  }, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons(this.picker);

  final _PickerState picker;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: RelicButton(
            label: l10n.cancel,
            primary: false,
            oneLine: true,
            onPressed: () => Navigator.pop(context),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          flex: 4,
          child: RelicButton(
            label: l10n.useThisDate,
            oneLine: true,
            onPressed: () => Navigator.pop(context, (value: picker.selected)),
          ),
        ),
      ],
    );
  }
}
