import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';
import '../time/dates.dart';
import 'relic_button.dart';
import 'relic_date_picker.dart';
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

enum _DayChoice { today, tomorrow, week, pick, none }

/// Memilih hari rencana lewat pilihan cepat atau kalender. Seperti
/// [showRelicOptions], hasilnya `null` kalau ditutup tanpa memilih.
/// `thisWeek` berarti masuk minggu ini tanpa hari.
Future<({DateTime? value, bool thisWeek})?> showRelicDayOptions(
  BuildContext context, {
  required String title,
  required DateTime? selected,
  required bool inThisWeek,
  required bool noDay,
  String? subject,
}) async {
  final l10n = AppLocalizations.of(context);
  final now = today();
  final choice = await showRelicOptions<_DayChoice>(
    context,
    title: title,
    options: [
      (_DayChoice.today, l10n.dayToday),
      (_DayChoice.tomorrow, l10n.dayTomorrow),
      (_DayChoice.week, l10n.thisWeek),
      (_DayChoice.pick, l10n.pickDate),
      (_DayChoice.none, l10n.noDay),
    ],
    selected: switch (selected) {
      null when inThisWeek => _DayChoice.week,
      null when noDay => _DayChoice.none,
      null => null,
      _ when selected == now => _DayChoice.today,
      _ when selected == addDays(now, 1) => _DayChoice.tomorrow,
      _ => _DayChoice.pick,
    },
  );
  switch (choice?.value) {
    case null:
      return null;
    case _DayChoice.none:
      return (value: null, thisWeek: false);
    case _DayChoice.week:
      return (value: null, thisWeek: true);
    case _DayChoice.today:
      return (value: today(), thisWeek: false);
    case _DayChoice.tomorrow:
      return (value: addDays(today(), 1), thisWeek: false);
    case _DayChoice.pick:
      if (!context.mounted) return null;
      final picked = await showRelicDatePicker(
        context,
        title: l10n.pickDayTitle,
        initial: selected,
        asked: true,
        subject: subject,
      );
      return switch (picked?.value) {
        final day? => (value: day, thisWeek: false),
        null => null,
      };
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
