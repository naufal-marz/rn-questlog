import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../../core/widgets/relic_text_box.dart';
import '../../game/habit_history.dart';
import '../kategori/category.dart';
import '../kategori/category_repository.dart';
import 'habit.dart';
import 'habit_labels.dart';
import 'habit_repository.dart';

/// Layar 15 Tambah Habit, atau Ubah Habit kalau [editing] diisi. [example]
/// mengisi formulirnya lebih dulu.
Future<void> showHabitSheet(
  BuildContext context, {
  HabitDraft? example,
  HabitHistory? editing,
}) {
  final save = ValueNotifier<VoidCallback?>(null);
  return showRelicSheet<void>(
    context,
    side: true,
    covers: true,
    builder: (_) => _HabitForm(
      draft: editing == null
          ? example ?? HabitDraft()
          : HabitDraft.of(editing.habit),
      editing: editing,
      autofocus: editing == null && example == null,
      save: save,
    ),
    footer: (context) => ValueListenableBuilder(
      valueListenable: save,
      builder: (context, onSave, _) => RelicButton(
        label: AppLocalizations.of(context).saveHabit,
        onPressed: onSave,
      ),
    ),
  );
}

class _HabitForm extends ConsumerStatefulWidget {
  const _HabitForm({
    required this.draft,
    required this.editing,
    required this.autofocus,
    required this.save,
  });

  final HabitDraft draft;
  final HabitHistory? editing;
  final bool autofocus;

  /// Diisi selama habitnya bisa disimpan, untuk tombol di bawah lembar.
  final ValueNotifier<VoidCallback?> save;

  @override
  ConsumerState<_HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends ConsumerState<_HabitForm> {
  late final _name = TextEditingController(text: widget.draft.name)
    ..addListener(_changed);
  late var _certainDays = widget.draft.days.length < 7;
  var _saving = false;

  HabitDraft get _draft => widget.draft;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerSave());
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _changed() {
    _draft.name = _name.text;
    _offerSave();
  }

  void _offerSave() {
    if (!mounted) return;
    widget.save.value = _saving || !_draft.isValid ? null : _save;
  }

  void _set(VoidCallback change) {
    setState(change);
    _offerSave();
  }

  Future<void> _save() async {
    if (_saving || !_draft.isValid) return;
    _saving = true;
    _offerSave();
    try {
      final repository = await ref.read(habitRepositoryProvider.future);
      switch (widget.editing) {
        case final old?:
          await repository.edit(old.habit.id, _draft);
        case null:
          await repository.add(_draft);
      }
      if (mounted) Navigator.pop(context);
    } finally {
      _saving = false;
      _offerSave();
    }
  }

  Future<void> _pickIcon() async {
    final icon = await showRelicSheet<String>(
      context,
      builder: (_) => _IconChoices(selected: _draft.icon),
    );
    if (icon != null && mounted) _set(() => _draft.icon = icon);
  }

  void _toggleDay(int day) => _set(() {
    _draft.days = _draft.days.contains(day)
        ? _draft.days.difference({day})
        : {..._draft.days, day};
  });

  /// Streaknya setelah jadwalnya diganti, kalau jadi lebih pendek.
  int? get _shorterStreak {
    final old = widget.editing;
    if (old == null || _draft.type != HabitType.vow || _draft.days.isEmpty) {
      return null;
    }
    final streak = HabitHistory(
      habit: old.habit.scheduled(_draft.days),
      marks: old.marks,
      opened: old.opened,
      today: old.today,
    ).streak;
    return streak < old.streak ? streak : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    // Kategorinya wajib. Yang paling umum untuk habit dipilihkan dulu.
    if (_draft.categoryId == null && categories.isNotEmpty) {
      _draft.categoryId =
          (categories
                      .where((category) => category.defaultKey == 'health')
                      .firstOrNull ??
                  categories.first)
              .id;
      WidgetsBinding.instance.addPostFrameCallback((_) => _offerSave());
    }
    final category = categories
        .where((category) => category.id == _draft.categoryId)
        .firstOrNull;
    final editing = widget.editing;
    final title = editing == null ? l10n.addHabit : l10n.editHabit;
    final note = TextStyle(color: c.textSecondary, fontSize: 13);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(title),
        if (!wide) _Label(l10n.iconAndName),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _IconButton(icon: _draft.icon, onTap: _pickIcon),
            const SizedBox(width: 8),
            Expanded(
              child: RelicTextBox(
                controller: _name,
                hint: l10n.habitName,
                autofocus: widget.autofocus,
                onSubmitted: wide ? _save : null,
              ),
            ),
          ],
        ),
        _Label(l10n.fieldType),
        for (final type in HabitType.values)
          if (editing == null || type == _draft.type)
            _TypeCard(
              type: type,
              selected: type == _draft.type,
              onTap: editing == null
                  ? () => _set(() => _draft.type = type)
                  : null,
            ),
        if (editing != null) Text(l10n.typeLocked, style: note),
        _Label(l10n.fieldCategory),
        Wrap(
          spacing: 7,
          children: [
            for (final category in categories)
              RelicChip(
                label: category.label(l10n),
                selected: category.id == _draft.categoryId,
                onTap: () => _set(() => _draft.categoryId = category.id),
              ),
          ],
        ),
        if (category case Category(:final questClass?))
          Text(
            l10n.inClass(category.label(l10n), questClass.label),
            style: note,
          ),
        if (_draft.type == HabitType.vow) ...[
          _Label(l10n.fieldSchedule),
          Wrap(
            spacing: 7,
            children: [
              RelicChip(
                label: l10n.everyDay,
                selected: !_certainDays,
                onTap: () => _set(() {
                  _certainDays = false;
                  _draft.days = everyDay;
                }),
              ),
              RelicChip(
                label: l10n.certainDays,
                selected: _certainDays,
                onTap: () => _set(() => _certainDays = true),
              ),
            ],
          ),
          if (_certainDays) _DayChips(days: _draft.days, onTap: _toggleDay),
          const SizedBox(height: 4),
          Text(l10n.scheduleNote, style: note),
          if (_shorterStreak case final streak?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.scheduleStreakDrop(editing!.streak, streak),
                  style: TextStyle(
                    color: c.danger,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Judul lembar dengan tombol tutup. Di panel komputer tulisannya kecil,
/// karena yang ditonjolkan isinya.
class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final wide = wideLayout(context);
    return Row(
      children: [
        if (wide) const SizedBox(width: 12), // ukiran sudut
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: wide
                  ? TextStyle(color: c.textSecondary, fontSize: 13)
                  : TextStyle(
                      fontFamily: titleFont,
                      color: c.goldTitle,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
            ),
          ),
        ),
        IconButton(
          tooltip: AppLocalizations.of(context).close,
          color: c.text,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2, top: 12, bottom: 5),
    child: Text(
      text,
      style: TextStyle(color: context.relic.textSecondary, fontSize: 14),
    ),
  );
}

/// Senin sampai Minggu dalam satu baris. Dengan huruf besar boleh lebih dari
/// satu baris, supaya tetap terbaca.
class _DayChips extends StatelessWidget {
  const _DayChips({required this.days, required this.onTap});

  final Set<int> days;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    final chips = [
      for (var day = 1; day <= 7; day++)
        RelicChip(
          label: weekdayName(day, locale),
          selected: days.contains(day),
          onTap: () => onTap(day),
        ),
    ];
    if (MediaQuery.textScalerOf(context).scale(1) > 1.2) {
      return Wrap(spacing: 5, children: chips);
    }
    return Row(
      children: [
        for (final chip in chips)
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: chip,
              ),
            ),
          ),
      ],
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.onTap});

  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Tooltip(
      message: AppLocalizations.of(context).pickIcon,
      child: Material(
        color: c.glow,
        shape: cutCorners(12, color: c.gold, width: 1.4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 50,
            child: Icon(habitIcon(icon), size: 22, color: c.accent),
          ),
        ),
      ),
    );
  }
}

class _IconChoices extends StatelessWidget {
  const _IconChoices({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetTitle(AppLocalizations.of(context).pickIcon),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final MapEntry(:key, value: icon) in habitIcons.entries)
              Semantics(
                button: true,
                selected: key == selected,
                label: key,
                child: Material(
                  color: key == selected ? c.accent : c.panel,
                  shape: cutCorners(11, color: c.chipBorder, width: 1.3),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.pop(context, key),
                    child: SizedBox.square(
                      dimension: 48,
                      child: Icon(
                        icon,
                        size: 22,
                        color: key == selected ? c.panel : c.accent,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Pilihan tipe dengan penjelasan dan tombolnya.
class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final HabitType type;
  final bool selected;

  /// Kosong kalau tipenya tidak bisa diganti.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Semantics(
        container: true,
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: Material(
          color: selected ? c.glow : c.panel,
          shape: cutCorners(
            11,
            color: selected ? c.accent : c.chipBorder,
            width: selected ? 1.7 : 1.3,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 12, 9),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: ShapeDecoration(
                      color: selected ? c.accent : c.panel,
                      shape: cutCorners(7, color: c.gold, width: 1.3),
                    ),
                    child: selected
                        ? Icon(Icons.check, size: 15, color: c.panel)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type.label(l10n),
                          style: TextStyle(
                            color: c.text,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          type.info(l10n),
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (type.hasPlus) Icon(Icons.add, color: c.accent, size: 21),
                  if (type.hasPlus && type.hasMinus) const SizedBox(width: 6),
                  if (type.hasMinus)
                    Icon(Icons.remove, color: c.accent, size: 21),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
