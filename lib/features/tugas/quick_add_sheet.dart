import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_date_picker.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../kategori/category_repository.dart';
import '../questline/quest_home.dart';
import '../questline/questline.dart';
import '../questline/questline_repository.dart';
import 'highlighted_task.dart';
import 'task.dart';
import 'task_labels.dart';
import 'task_repository.dart';

/// Layar 21 Tambah Cepat.
///
/// Harinya terisi "Hari ini". Kalau [week] diisi (hari Senin), tugasnya masuk
/// ke minggu itu dan harinya dibiarkan kosong. Dari sebuah questline, tugasnya
/// masuk ke [sectionId] dan juga belum punya hari.
Future<void> showQuickAddSheet(
  BuildContext context, {
  DateTime? week,
  String? questlineId,
  String? sectionId,
}) async {
  // Di tampilan komputer, tombol simpannya ada di bawah panel.
  final wide = wideLayout(context);
  final save = ValueNotifier<VoidCallback?>(null);
  final added = <String>{};
  await showRelicSheet<void>(
    context,
    side: true,
    builder: (_) => _QuickAdd(
      week: week,
      home: questlineId == null
          ? null
          : (questlineId: questlineId, sectionId: sectionId),
      save: save,
      onAdded: (id) {
        added.add(id);
        if (wide) highlightedTask.value = id;
      },
    ),
    footer: wide ? (_) => _SaveTask(save) : null,
  );
  if (added.contains(highlightedTask.value)) highlightedTask.value = null;
}

class _SaveTask extends StatelessWidget {
  const _SaveTask(this.save);

  final ValueListenable<VoidCallback?> save;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: save,
    builder: (context, onSave, _) => RelicButton(
      label: AppLocalizations.of(context).saveTask,
      onPressed: onSave,
    ),
  );
}

/// Disimpan sebagai pilihan, bukan tanggal, supaya "Hari ini" tetap benar
/// kalau lembarnya masih terbuka saat hari berganti.
enum _Day { today, tomorrow, custom }

class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd({
    this.week,
    this.home,
    required this.save,
    required this.onAdded,
  });

  final DateTime? week;
  final QuestHome? home;

  /// Diisi selama tugasnya bisa disimpan, untuk tombol di bawah panel.
  final ValueNotifier<VoidCallback?> save;
  final ValueChanged<String> onAdded;

  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  final _title = TextEditingController();
  final _focus = FocusNode();
  late _Day? _day = widget.week == null && widget.home == null
      ? _Day.today
      : null;
  late QuestHome? _home = widget.home;
  DateTime? _customDay;
  DateTime? _dueDate;
  String? _categoryId;
  Priority? _priority;
  var _difficulty = Difficulty.easy;
  var _saving = false;
  String? _lastAdded;

  @override
  void initState() {
    super.initState();
    _title.addListener(_offerSave);
  }

  void _offerSave() =>
      widget.save.value = _saving || _title.text.trim().isEmpty ? null : _save;

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty || _saving) return;
    setState(() => _saving = true);
    _offerSave();
    ChangeTimer.start();
    try {
      final repository = await ref.read(taskRepositoryProvider.future);
      final home = _home;
      final id = await repository.add(
        title,
        plannedDate: switch (_day) {
          _Day.today => today(),
          _Day.tomorrow => addDays(today(), 1),
          _Day.custom => _customDay,
          null => null,
        },
        plannedWeek: widget.week,
        dueDate: _dueDate,
        categoryId: _categoryId ?? _questline?.categoryId,
        priority: _priority,
        difficulty: _difficulty,
        questlineId: home?.questlineId,
        sectionId: home?.sectionId,
      );
      if (!mounted) return;
      widget.onAdded(id);
      // Pilihannya dipertahankan, supaya tugas sejenis cepat dicatat.
      _title.clear();
      _lastAdded = title;
      _focus.requestFocus();
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        _offerSave();
      }
    }
  }

  /// Mengetuk pilihan yang sedang aktif mengosongkannya.
  Future<void> _tapDay(_Day day) async {
    if (_day == day) return setState(() => _day = null);
    if (day == _Day.custom) {
      final choice = await showRelicDatePicker(
        context,
        title: AppLocalizations.of(context).pickDayTitle,
        initial: _customDay,
        asked: true,
        subject: _subject,
      );
      final picked = choice?.value;
      if (picked == null || !mounted) return;
      _customDay = picked;
    }
    setState(() => _day = day);
  }

  Questline? get _questline => ref
      .read(questlinesProvider)
      .value
      ?.where((questline) => questline.id == _home?.questlineId)
      .firstOrNull;

  Future<void> _pickQuestline() async {
    final choice = await pickQuestHome(context, ref, selected: _home);
    if (choice != null && mounted) setState(() => _home = choice.value);
  }

  Future<void> _pickDueDate() async {
    if (_dueDate != null) return setState(() => _dueDate = null);
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicDatePicker(
      context,
      title: l10n.pickDueTitle,
      noneLabel: l10n.noDueDate,
      subject: _subject,
    );
    if (choice != null && mounted) setState(() => _dueDate = choice.value);
  }

  String? get _subject {
    final title = _title.text.trim();
    return title.isEmpty ? null : title;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final questlines = ref.watch(questlinesProvider).value ?? const [];
    final locale = l10n.localeName;
    final wide = wideLayout(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          Row(
            children: [
              const SizedBox(width: 12), // ukiran sudut
              Expanded(
                child: Text(
                  l10n.addTask,
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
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
        Row(
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: c.panel,
                  shape: cutCorners(12, color: c.accent, width: 1.8),
                ),
                child: TextField(
                  controller: _title,
                  focusNode: _focus,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  // Keyboard tetap terbuka untuk tugas berikutnya.
                  onEditingComplete: _save,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.taskTitleLabel,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),
            if (!wide) const SizedBox(width: 8),
            if (!wide)
              ListenableBuilder(
                listenable: _title,
                builder: (_, _) => RelicSquareButton(
                  icon: Icons.arrow_upward,
                  tooltip: l10n.addTask,
                  onPressed: _saving || _title.text.trim().isEmpty
                      ? null
                      : _save,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        _ChoiceRow(
          label: l10n.fieldDay,
          chips: [
            for (final (day, label) in [
              (_Day.today, l10n.dayToday),
              (_Day.tomorrow, l10n.dayTomorrow),
              (
                _Day.custom,
                _day == _Day.custom
                    ? shortDate(_customDay!, locale)
                    : l10n.pickDate,
              ),
            ])
              RelicChip(
                label: label,
                selected: _day == day,
                onTap: () => _tapDay(day),
              ),
          ],
        ),
        _ChoiceRow(
          label: l10n.fieldDueDate,
          chips: [
            RelicChip(
              label: l10n.noDueDate,
              selected: _dueDate == null,
              onTap: () => setState(() => _dueDate = null),
            ),
            RelicChip(
              label: switch (_dueDate) {
                final day? => shortDate(day, locale),
                null => l10n.pickDate,
              },
              selected: _dueDate != null,
              onTap: _pickDueDate,
            ),
          ],
        ),
        _ChoiceRow(
          label: l10n.fieldPriority,
          chips: [
            for (final priority in [null, ...Priority.values])
              RelicChip(
                label: priority?.label(l10n) ?? l10n.priorityNone,
                selected: _priority == priority,
                onTap: () => setState(() => _priority = priority),
              ),
          ],
        ),
        if (categories.isNotEmpty)
          _ChoiceRow(
            label: l10n.fieldCategory,
            chips: [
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
        _ChoiceRow(
          label: l10n.fieldDifficulty,
          chips: [
            for (final difficulty in Difficulty.values)
              RelicChip(
                label: difficulty.label(l10n),
                selected: _difficulty == difficulty,
                onTap: () => setState(() => _difficulty = difficulty),
              ),
          ],
        ),
        if (questlines.any((q) => !q.isDone) || _home != null)
          _ChoiceRow(
            label: l10n.tabQuestline,
            chips: [
              RelicChip(
                label: l10n.noQuestline,
                selected: _home == null,
                onTap: () => setState(() => _home = null),
              ),
              RelicChip(
                label: _home == null
                    ? l10n.questlineChoose
                    : questHomeLabel(questlines, _home) ?? l10n.questlineChoose,
                oneLine: true,
                selected: _home != null,
                onTap: _pickQuestline,
              ),
            ],
          ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            switch (_lastAdded) {
              final title? => l10n.taskAdded(title),
              null => l10n.quickAddHint,
            },
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _lastAdded == null ? c.textSecondary : c.accent,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

/// Nama isian di kiri dan pilihannya di kanan. Dengan huruf besar, namanya
/// pindah ke atas supaya pilihannya tidak terjepit.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.label, required this.chips});

  final String label;
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: TextStyle(color: context.relic.textSecondary, fontSize: 14),
    );
    final options = Wrap(spacing: 7, children: chips);
    // Di panel komputer namanya di atas pilihannya.
    if (wideLayout(context) ||
        MediaQuery.textScalerOf(context).scale(14) > 18) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [const SizedBox(height: 8), text, options],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          height: 48,
          child: Align(alignment: Alignment.centerLeft, child: text),
        ),
        Expanded(child: options),
      ],
    );
  }
}
