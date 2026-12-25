import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';
import '../time/dates.dart';
import 'relic_button.dart';
import 'relic_sheet.dart';
import 'relic_text_box.dart';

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
/// [action] adalah tautan di bawah pilihannya, yang menutup lembarnya dulu.
Future<({T value})?> showRelicOptions<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  required T? selected,
  ({String label, VoidCallback onTap})? action,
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
      if (action case (:final label, :final onTap)?)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              Navigator.pop(context);
              onTap();
            },
            child: Text(label),
          ),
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

/// Lembar kecil berisi daftar tindakan. Hasilnya `null` kalau ditutup.
Future<T?> showRelicMenu<T>(
  BuildContext context, {
  required String title,
  required List<({T value, IconData icon, String label, bool danger})> items,
}) => showRelicSheet<T>(
  context,
  builder: (context) {
    final c = context.relic;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: c.textSecondary, fontSize: 14),
          ),
        ),
        const SizedBox(height: 6),
        for (final item in items)
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => Navigator.pop(context, item.value),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      size: 21,
                      color: item.danger ? c.danger : c.accent,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          color: item.danger ? c.danger : c.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  },
);

/// Lembar kecil berisi satu isian. Hasilnya tulisan yang disimpan, atau `null`
/// kalau ditutup atau dikosongkan.
Future<String?> showRelicTextSheet(
  BuildContext context, {
  required String label,
  String initial = '',
}) => showRelicSheet<String>(
  context,
  builder: (_) => _TextSheet(label: label, initial: initial),
);

class _TextSheet extends StatefulWidget {
  const _TextSheet({required this.label, required this.initial});

  final String label;
  final String initial;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final text = _text.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RelicTextBox(
        controller: _text,
        label: widget.label,
        autofocus: true,
        onSubmitted: _save,
      ),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: _text,
        builder: (context, _) => RelicButton(
          label: AppLocalizations.of(context).save,
          onPressed: _text.text.trim().isEmpty ? null : _save,
        ),
      ),
    ],
  );
}
