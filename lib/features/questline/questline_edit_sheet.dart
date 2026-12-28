import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_date_picker.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_sheet.dart';
import '../../core/widgets/relic_text_box.dart';
import '../kategori/category_repository.dart';
import 'questline.dart';
import 'questline_actions.dart';
import 'questline_icons.dart';

/// Mengubah nama, hasil akhir, kategori, dan tenggat. Bentuknya tidak bisa
/// diubah lagi. Baru tersimpan saat menekan Simpan.
Future<void> showQuestlineEditSheet(
  BuildContext context,
  Questline questline,
) => showRelicSheet<void>(
  context,
  side: true,
  builder: (_) => _EditSheet(questline),
);

class _EditSheet extends ConsumerStatefulWidget {
  const _EditSheet(this.questline);

  final Questline questline;

  @override
  ConsumerState<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends ConsumerState<_EditSheet> {
  late final _name = TextEditingController(text: widget.questline.name);
  late final _goal = TextEditingController(text: widget.questline.goal);
  late var _categoryId = widget.questline.categoryId;
  late var _icon = widget.questline.icon;
  late var _dueDate = widget.questline.dueDate;

  @override
  void dispose() {
    _name.dispose();
    _goal.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicDatePicker(
      context,
      title: l10n.pickDueTitle,
      initial: _dueDate,
      noneLabel: l10n.noDueDate,
      subject: widget.questline.name,
    );
    if (choice != null && mounted) setState(() => _dueDate = choice.value);
  }

  Future<void> _save() async {
    await changeQuestline(
      ref,
      (r) => r.edit(
        widget.questline.id,
        name: _name.text,
        goal: _goal.text,
        categoryId: _categoryId,
        dueDate: _dueDate,
        icon: _icon,
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            QuestIconField(
              value: _icon,
              onChanged: (icon) => setState(() => _icon = icon),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RelicTextBox(controller: _name, label: l10n.questlineName),
            ),
          ],
        ),
        const SizedBox(height: 12),
        RelicTextBox(
          controller: _goal,
          label: l10n.goalLabel,
          hint: l10n.goalHint,
        ),
        const SizedBox(height: 10),
        Text(
          l10n.fieldCategory,
          style: TextStyle(color: context.relic.textSecondary, fontSize: 14),
        ),
        Wrap(
          spacing: 7,
          children: [
            for (final category in categories)
              RelicChip(
                label: category.label(l10n),
                selected: _categoryId == category.id,
                onTap: () => setState(
                  () => _categoryId = _categoryId == category.id
                      ? null
                      : category.id,
                ),
              ),
          ],
        ),
        RelicDetailRow(
          label: l10n.fieldDueDate,
          value: switch (_dueDate) {
            final day? => shortDate(day, l10n.localeName),
            null => l10n.noDueDate,
          },
          filled: _dueDate != null,
          onTap: _pickDueDate,
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: _name,
          builder: (_, _) => RelicButton(
            label: l10n.savedChanges,
            onPressed: _name.text.trim().isEmpty ? null : _save,
          ),
        ),
      ],
    );
  }
}
