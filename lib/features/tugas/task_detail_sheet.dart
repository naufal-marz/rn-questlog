import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/inline_text_field.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_date_picker.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import '../kategori/category_repository.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import '../questline/quest_home.dart';
import '../questline/questline_repository.dart';
import 'delete_task.dart';
import 'highlighted_task.dart';
import 'subtask.dart';
import 'subtask_done.dart';
import 'task.dart';
import 'task_labels.dart';
import 'task_repository.dart';

/// Layar 22 Detail Tugas. Setiap perubahan langsung tersimpan.
Future<void> showTaskDetailSheet(BuildContext context, String taskId) async {
  final messenger = ScaffoldMessenger.of(context);
  highlightedTask.value = taskId;
  await showRelicSheet<void>(
    context,
    builder: (_) => _TaskDetail(taskId: taskId, messenger: messenger),
    footer: (_) => _SaveButton(taskId),
    side: true,
  );
  // Kalau panelnya sudah diganti tugas lain, sorotannya milik tugas itu.
  if (highlightedTask.value == taskId) highlightedTask.value = null;
}

/// Menjalankan satu perubahan pada database tugas.
Future<void> _change(
  WidgetRef ref,
  Future<void> Function(TaskRepository repository) action,
) async {
  ChangeTimer.start();
  await action(await ref.read(taskRepositoryProvider.future));
}

class _TaskDetail extends ConsumerStatefulWidget {
  const _TaskDetail({required this.taskId, required this.messenger});

  final String taskId;

  /// Milik layar di belakang lembar, supaya pesan Urungkan tetap tampil
  /// setelah lembarnya ditutup.
  final ScaffoldMessengerState messenger;

  @override
  ConsumerState<_TaskDetail> createState() => _TaskDetailState();
}

class _TaskDetailState extends ConsumerState<_TaskDetail> {
  var _closed = false;

  /// Isi terakhir, tetap ditampilkan selama lembar menutup setelah dihapus.
  Task? _last;

  String get _id => widget.taskId;

  void _close() {
    if (_closed || !mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    _closed = true;
    // Pilihan atau popup di atas lembar ini ikut ditutup.
    Navigator.of(context)
      ..popUntil((r) => r == route)
      ..pop();
  }

  Future<void> _delete(Task task) async {
    final l10n = AppLocalizations.of(context);
    final messenger = widget.messenger;
    final repository = await ref.read(taskRepositoryProvider.future);
    if (!mounted) return;
    _close();
    await deleteTaskWithUndo(
      task,
      repository: repository,
      messenger: messenger,
      l10n: l10n,
    );
  }

  Future<void> _pickPlannedDate(Task task) async {
    final l10n = AppLocalizations.of(context);
    final week = mondayOf(today());
    final inThisWeek = task.plannedDate == null && task.plannedWeek == week;
    final noDay = task.plannedDate == null && task.plannedWeek == null;
    final choice = await showRelicDayOptions(
      context,
      title: l10n.fieldPlannedDate,
      selected: task.plannedDate,
      inThisWeek: inThisWeek,
      noDay: noDay,
      subject: task.title,
    );
    if (choice == null) return;
    if (choice.thisWeek) {
      if (!inThisWeek) {
        await _change(ref, (r) => r.planDays(week, {_id: null}));
      }
      return;
    }
    if (choice.value == task.plannedDate && (choice.value != null || noDay)) {
      return;
    }
    await _change(ref, (r) => r.setPlannedDate(_id, choice.value));
  }

  Future<void> _pickDueDate(Task task) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicDatePicker(
      context,
      title: l10n.pickDueTitle,
      initial: task.dueDate,
      noneLabel: l10n.noDueDate,
      subject: task.title,
    );
    if (choice != null && choice.value != task.dueDate) {
      await _change(ref, (r) => r.setDueDate(_id, choice.value));
    }
  }

  Future<void> _pickPriority(Task task) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicOptions<Priority?>(
      context,
      title: l10n.fieldPriority,
      options: [
        for (final priority in Priority.values.reversed)
          (priority, priority.label(l10n)),
        (null, l10n.noPriority),
      ],
      selected: task.priority,
    );
    if (choice != null) {
      await _change(ref, (r) => r.setPriority(_id, choice.value));
    }
  }

  Future<void> _pickDifficulty(Task task) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicOptions<Difficulty>(
      context,
      title: l10n.fieldDifficulty,
      options: [
        for (final difficulty in Difficulty.values)
          (difficulty, difficulty.label(l10n)),
      ],
      selected: task.difficulty,
    );
    if (choice != null) {
      await _change(ref, (r) => r.setDifficulty(_id, choice.value));
    }
  }

  Future<void> _pickCategory(Task task) async {
    final l10n = AppLocalizations.of(context);
    final categories = ref.read(categoriesProvider).value ?? const [];
    final choice = await showRelicOptions<String?>(
      context,
      title: l10n.fieldCategory,
      options: [
        for (final category in categories) (category.id, category.label(l10n)),
        (null, l10n.noCategory),
      ],
      selected: task.categoryId,
      action: (
        label: l10n.manageCategories,
        onTap: () => context.push('/kategori'),
      ),
    );
    if (choice != null) {
      await _change(ref, (r) => r.setCategory(_id, choice.value));
    }
  }

  Future<void> _pickQuestline(Task task) async {
    final selected = task.home;
    final choice = await pickQuestHome(context, ref, selected: selected);
    if (choice == null || choice.value == selected) return;
    await _change(
      ref,
      (r) => r.setQuestline(
        _id,
        questlineId: choice.value?.questlineId,
        sectionId: choice.value?.sectionId,
      ),
    );
  }

  Future<void> _editNotes(Task task) => showRelicSheet<void>(
    context,
    builder: (_) => _NotesEditor(
      initial: task.notes ?? '',
      onSave: (text) => _change(ref, (r) => r.setNotes(_id, text)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    // Tugasnya dihapus dari perangkat lain.
    ref.listen(taskProvider(_id), (_, next) {
      if (next case AsyncData(value: null)) _close();
    });
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final task = _last = ref.watch(taskProvider(_id)).value ?? _last;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final questlines = ref.watch(questlinesProvider).value ?? const [];
    if (task == null) return const SizedBox(height: 240);
    final quest = questHomeLabel(questlines, task.home);

    final category = categories
        .where((category) => category.id == task.categoryId)
        .firstOrNull;
    String date(DateTime day) => shortDate(day, l10n.localeName);

    return PopScope(
      // Ketikan yang belum selesai ikut tersimpan saat lembar ditutup.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(width: 12), // ukiran sudut
              Expanded(
                child: Text(
                  l10n.taskDetail,
                  style: TextStyle(color: c.textSecondary, fontSize: 13),
                ),
              ),
              IconButton(
                tooltip: l10n.deleteTask,
                color: c.text,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(task),
              ),
              IconButton(
                tooltip: l10n.close,
                color: c.text,
                icon: const Icon(Icons.close),
                onPressed: _close,
              ),
            ],
          ),
          Row(
            children: [
              Transform.translate(
                offset: const Offset(-10, 0),
                child: RelicCheckbox(
                  value: task.isDone,
                  missed: task.isMissed,
                  label: task.title,
                  ring: task.ring(c),
                  onChanged: (done) =>
                      _change(ref, (r) => r.setDone(_id, done: done)),
                ),
              ),
              Expanded(
                child: InlineTextField(
                  value: task.title,
                  label: l10n.taskTitleLabel,
                  onChanged: (title) =>
                      _change(ref, (r) => r.rename(_id, title)),
                  style: TextStyle(
                    color: task.isOpen ? c.text : c.textSecondary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Subtasks(task: task),
          const SizedBox(height: 16),
          RelicSectionTitle(l10n.detailsTitle),
          const SizedBox(height: 4),
          RelicDetailRow(
            label: l10n.fieldPlannedDate,
            value: switch (task) {
              Task(plannedDate: final day?) => date(day),
              Task(:final plannedWeek?) when plannedWeek == mondayOf(today()) =>
                l10n.thisWeek,
              Task(:final plannedWeek?)
                  when plannedWeek == addDays(mondayOf(today()), 7) =>
                l10n.nextWeek,
              _ => l10n.noDay,
            },
            filled: task.plannedDate != null || task.plannedWeek != null,
            onTap: () => _pickPlannedDate(task),
          ),
          RelicDetailRow(
            label: l10n.fieldDueDate,
            value: switch (task.dueDate) {
              final day? => date(day),
              null => l10n.noDueDate,
            },
            filled: task.dueDate != null,
            onTap: () => _pickDueDate(task),
          ),
          RelicDetailRow(
            label: l10n.fieldPriority,
            value: task.priority?.label(l10n) ?? l10n.noPriority,
            filled: task.priority != null,
            onTap: () => _pickPriority(task),
          ),
          RelicDetailRow(
            label: l10n.fieldDifficulty,
            value: task.difficulty.label(l10n),
            onTap: () => _pickDifficulty(task),
          ),
          RelicDetailRow(
            label: l10n.fieldCategory,
            value: category?.label(l10n) ?? l10n.noCategory,
            filled: category != null,
            onTap: () => _pickCategory(task),
          ),
          if (questlines.isNotEmpty)
            RelicDetailRow(
              label: l10n.tabQuestline,
              value: quest ?? l10n.noQuestline,
              filled: quest != null,
              onTap: () => _pickQuestline(task),
            ),
          RelicDetailRow(
            label: l10n.fieldNotes,
            value: task.notes ?? l10n.noNotes,
            filled: task.notes != null,
            onTap: () => _editNotes(task),
          ),
          if (task.isMissed || task.canBeMissed(ref.watch(currentDayProvider)))
            HintAnchor(
              Hint.missed,
              enabled: !task.isMissed,
              // Penanda untuk panah petunjuk: di sini tombolnya, bukan saklar.
              detail: 'tombol',
              child: _MissedBox(
                missed: task.isMissed,
                onPressed: () => _change(
                  ref,
                  (r) => r.setMissed(_id, missed: !task.isMissed),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kotak di bawah rincian: menandai tugas yang lewat tenggat sebagai
/// Terlewat, atau membukanya lagi.
class _MissedBox extends StatelessWidget {
  const _MissedBox({required this.missed, required this.onPressed});

  final bool missed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
      decoration: ShapeDecoration(
        shape: cutCorners(
          12,
          color: missed ? c.missedLine : c.chipBorder,
          width: 1.3,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              missed ? l10n.markedMissed : l10n.missedQuestion,
              style: TextStyle(
                color: missed ? c.missedText : c.text,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: c.accent,
                side: BorderSide(color: c.gold, width: 1.3),
                shape: cutCorners(9),
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              child: Text(
                missed ? l10n.reopen : l10n.markMissed,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol besar di bawah lembar. Perubahannya sudah tersimpan satu per satu,
/// jadi tombol ini hanya menutup lembar. Ketikan terakhir ikut tersimpan.
///
/// Setelah tugasnya selesai, tulisannya menjadi "Selesai" dan warnanya tidak
/// mencolok lagi.
class _SaveButton extends ConsumerWidget {
  const _SaveButton(this.taskId);

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final done = ref.watch(taskProvider(taskId)).value?.isDone ?? false;
    return RelicButton(
      label: done ? l10n.done : l10n.save,
      primary: !done,
      onPressed: () {
        if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context);
      },
    );
  }
}

class _Subtasks extends ConsumerStatefulWidget {
  const _Subtasks({required this.task});

  final Task task;

  @override
  ConsumerState<_Subtasks> createState() => _SubtasksState();
}

class _SubtasksState extends ConsumerState<_Subtasks> {
  /// Urutan setelah digeser, dipakai sampai database mengabarkan yang baru.
  /// Tanpa ini, barisnya sempat kembali ke tempat lama.
  List<Subtask>? _moved;

  /// Isi terakhir, tetap ditampilkan selama lembar menutup.
  var _last = const <Subtask>[];

  String get _taskId => widget.task.id;

  Future<void> _reorder(List<Subtask> steps, int from, int to) async {
    final moved = [...steps];
    moved.insert(to, moved.removeAt(from));
    setState(() => _moved = moved);
    await _change(
      ref,
      (r) => r.reorderSubtasks([for (final step in moved) step.id]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    ref.listen(subtasksProvider(_taskId), (_, next) {
      if (_moved != null) setState(() => _moved = null);
    });
    final latest = ref.watch(subtasksProvider(_taskId)).value;
    final closing = !(ModalRoute.of(context)?.isActive ?? true);
    if (!closing) _last = _moved ?? latest ?? const [];
    final steps = _last;
    final done = steps.where((step) => step.isDone).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RelicSectionTitle(
          l10n.subtasksTitle,
          info: steps.isEmpty ? null : l10n.tasksDone(done, steps.length),
        ),
        if (steps.isNotEmpty) ...[
          const SizedBox(height: 8),
          RelicProgressLine(value: done / steps.length),
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: steps.length,
            onReorderItem: (from, to) => _reorder(steps, from, to),
            proxyDecorator: (child, _, _) =>
                Material(color: c.glow, child: child),
            itemBuilder: (_, index) {
              final step = steps[index];
              return _SubtaskRow(
                key: ValueKey(step.id),
                step: step,
                index: index,
                onDone: (done) => changeSubtaskDone(
                  context,
                  ref,
                  task: widget.task,
                  steps: steps,
                  step: step,
                  done: done,
                ),
              );
            },
          ),
        ],
        _NewSubtask(
          onAdd: (title) => _change(ref, (r) => r.addSubtask(_taskId, title)),
        ),
      ],
    );
  }
}

class _SubtaskRow extends ConsumerStatefulWidget {
  const _SubtaskRow({
    super.key,
    required this.step,
    required this.index,
    required this.onDone,
  });

  final Subtask step;
  final int index;
  final ValueChanged<bool> onDone;

  @override
  ConsumerState<_SubtaskRow> createState() => _SubtaskRowState();
}

class _SubtaskRowState extends ConsumerState<_SubtaskRow> {
  var _editing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final step = widget.step;
    // Tombol hapus dianggap bagian dari isian, supaya menekannya di web tidak
    // lebih dulu menutup isian dan menghilangkan tombolnya.
    return TextFieldTapRegion(
      child: Row(
        children: [
          Transform.translate(
            offset: const Offset(-10, 0),
            child: RelicCheckbox(
              value: step.isDone,
              label: step.title,
              onChanged: widget.onDone,
            ),
          ),
          Expanded(
            child: InlineTextField(
              value: step.title,
              label: l10n.subtasksTitle,
              onFocusChanged: (focused) => setState(() => _editing = focused),
              onChanged: (title) =>
                  _change(ref, (r) => r.renameSubtask(step.id, title)),
              style: TextStyle(
                color: step.isDone ? c.textSecondary : c.text,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                decoration: step.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          if (_editing)
            IconButton(
              tooltip: l10n.deleteSubtask,
              color: c.danger,
              icon: const Icon(Icons.delete_outline, size: 22),
              onPressed: () => _change(ref, (r) => r.deleteSubtask(step.id)),
            )
          else
            ReorderableDragStartListener(
              index: widget.index,
              child: Tooltip(
                message: l10n.moveSubtask,
                triggerMode: TooltipTriggerMode.manual,
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(Icons.drag_handle, color: c.gold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Baris "+ Tambah sub-tugas". Tetap aktif setelah satu langkah ditambah.
class _NewSubtask extends StatefulWidget {
  const _NewSubtask({required this.onAdd});

  final Future<void> Function(String title) onAdd;

  @override
  State<_NewSubtask> createState() => _NewSubtaskState();
}

class _NewSubtaskState extends State<_NewSubtask> {
  final _text = TextEditingController();
  late final FocusNode _focus = FocusNode()
    ..addListener(() {
      if (!_focus.hasFocus) _add();
    });

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final title = _text.text.trim();
    if (title.isEmpty) return;
    _text.clear();
    unawaited(widget.onAdd(title));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Row(
      children: [
        SizedBox.square(dimension: 28, child: Icon(Icons.add, color: c.accent)),
        const SizedBox(width: 20),
        Expanded(
          child: TextField(
            controller: _text,
            focusNode: _focus,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onEditingComplete: _add,
            style: TextStyle(
              color: c.text,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).addSubtask,
              hintStyle: TextStyle(color: c.accent),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}

/// Lembar catatan. Isinya tersimpan dengan cara apa pun lembarnya ditutup.
class _NotesEditor extends StatefulWidget {
  const _NotesEditor({required this.initial, required this.onSave});

  final String initial;
  final Future<void> Function(String text) onSave;

  @override
  State<_NotesEditor> createState() => _NotesEditorState();
}

class _NotesEditorState extends State<_NotesEditor> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && _text.text.trim() != widget.initial) {
          unawaited(widget.onSave(_text.text));
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.fieldNotes,
            style: TextStyle(color: c.textSecondary, fontSize: 14),
          ),
          TextField(
            controller: _text,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.notesHint,
              border: InputBorder.none,
            ),
          ),
          const SizedBox(height: 12),
          RelicButton(
            label: l10n.done,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
