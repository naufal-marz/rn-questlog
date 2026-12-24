import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';
import '../time/dates.dart';
import 'relic_button.dart';
import 'relic_sheet.dart';

/// Baris rincian: nama di kiri, isinya di kanan, dan panah kecil.
class RelicDetailRow extends StatelessWidget {
  const RelicDetailRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.filled = true,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  /// `false` kalau belum diisi, misalnya "Tanpa tenggat". Ditulis lebih samar.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.divider)),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Flexible(
                  flex: 2,
                  fit: FlexFit.tight,
                  child: Text(
                    label,
                    style: TextStyle(color: c.textSecondary, fontSize: 14),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  flex: 3,
                  fit: FlexFit.tight,
                  child: Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: filled ? c.text : c.textSecondary,
                      fontSize: 14.5,
                      fontWeight: filled ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, size: 20, color: c.gold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lembar kecil untuk memilih satu dari beberapa pilihan. Hasilnya `null`
/// kalau ditutup tanpa memilih, jadi pilihan kosong tetap bisa dibedakan.
Future<({T value})?> showRelicOptions<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T? selected,
}) => showRelicSheet<({T value})>(
  context,
  builder: (context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyle(color: context.relic.textSecondary, fontSize: 14),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final (value, label) in options)
            RelicChip(
              label: label,
              selected: value == selected,
              onTap: () => Navigator.pop(context, (value: value)),
            ),
        ],
      ),
    ],
  ),
);

/// Kalender untuk memilih satu tanggal. Hasilnya `null` kalau dibatalkan.
Future<DateTime?> pickRelicDate(BuildContext context, {DateTime? initial}) {
  final now = today();
  final start = initial ?? now;
  final first = start.isBefore(now) ? start : now;
  return showDatePicker(
    context: context,
    initialDate: start,
    // Tanggal lama tetap bisa ditampilkan, walau yang baru mulai hari ini.
    firstDate: first,
    lastDate: DateTime(now.year + 5, 12, 31),
  );
}

enum _DateChoice { today, tomorrow, pick, none }

/// Memilih tanggal lewat pilihan cepat atau kalender. Seperti
/// [showRelicOptions], hasilnya `null` kalau ditutup tanpa memilih.
Future<({DateTime? value})?> showRelicDateOptions(
  BuildContext context, {
  required String title,
  required String noneLabel,
  required DateTime? selected,
}) async {
  final l10n = AppLocalizations.of(context);
  final now = today();
  final choice = await showRelicOptions<_DateChoice>(
    context,
    title: title,
    options: [
      (_DateChoice.today, l10n.dayToday),
      (_DateChoice.tomorrow, l10n.dayTomorrow),
      (_DateChoice.pick, l10n.pickDate),
      (_DateChoice.none, noneLabel),
    ],
    selected: switch (selected) {
      null => _DateChoice.none,
      _ when selected == now => _DateChoice.today,
      _ when selected == addDays(now, 1) => _DateChoice.tomorrow,
      _ => _DateChoice.pick,
    },
  );
  switch (choice?.value) {
    case null:
      return null;
    case _DateChoice.none:
      return (value: null);
    case _DateChoice.today:
      return (value: today());
    case _DateChoice.tomorrow:
      return (value: addDays(today(), 1));
    case _DateChoice.pick:
      if (!context.mounted) return null;
      final day = await pickRelicDate(context, initial: selected);
      return day == null ? null : (value: day);
  }
}
