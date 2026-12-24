import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/inline_text_field.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import '../../core/widgets/relic_sheet.dart';
import '../kategori/category_repository.dart';
import 'subtask.dart';
import 'task.dart';
import 'task_labels.dart';
import 'task_repository.dart';

/// Layar 22 Detail Tugas. Setiap perubahan langsung tersimpan.
Future<void> showTaskDetailSheet(BuildContext context, String taskId) {
  final messenger = ScaffoldMessenger.of(context);
  return showRelicSheet<void>(
    context,
    builder: (_) => _TaskDetail(taskId: taskId, messenger: messenger),
    footer: (_) => _DoneButton(taskId: taskId),
  );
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
    ChangeTimer.start();
    final deleted = await repository.delete(task.id);
    if (deleted == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          // Pesan yang punya tombol tidak hilang sendiri kecuali diminta.
          persist: false,
          content: Text(
            l10n.taskDeleted(task.title),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => repository.restore(deleted),
          ),
        ),
      );
  }

  Future<void> _pickPlannedDate(Task task) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicDateOptions(
      context,
      title: l10n.fieldPlannedDate,
      noneLabel: l10n.noDay,
      selected: task.plannedDate,
    );
    if (choice == null || choice.value == task.plannedDate) return;
    await _change(ref, (r) => r.setPlannedDate(_id, choice.value));
  }

  Future<void> _pickDueDate(Task task) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicDateOptions(
      context,
      title: l10n.fieldDueDate,
      noneLabel: l10n.noDueDate,
      selected: task.dueDate,
    );
    if (choice != null) {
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
    );
    if (choice != null) {
      await _change(ref, (r) => r.setCategory(_id, choice.value));
    }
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
    if (task == null) return const SizedBox(height: 240);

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
                  label: task.title,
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
                    color: task.isDone ? c.textSecondary : c.text,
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
          RelicDetailRow(
            label: l10n.fieldNotes,
            value: task.notes ?? l10n.noNotes,
            filled: task.notes != null,
            onTap: () => _editNotes(task),
          ),
        ],
      ),
    );
  }
}

/// Tombol besar di bawah lembar. Menandai selesai sekaligus menutup lembar.
class _DoneButton extends ConsumerWidget {
  const _DoneButton({required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final done = ref.watch(taskProvider(taskId)).value?.isDone ?? false;
    return RelicButton(
      label: done ? l10n.markUndone : l10n.markDone,
      primary: !done,
      onPressed: () async {
        await _change(ref, (r) => r.setDone(taskId, done: !done));
        if (done || !context.mounted) return;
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

  Future<void> _toggle(List<Subtask> steps, Subtask step, bool done) async {
    await _change(ref, (r) => r.setSubtaskDone(step.id, done: done));
    final finished =
        done && steps.every((other) => other.id == step.id || other.isDone);
    if (!finished || widget.task.isDone || !mounted) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => const _AllDoneDialog(),
    );
    if (yes != true) return;
    await _change(ref, (r) => r.setDone(_taskId, done: true));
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
                onDone: (done) => _toggle(steps, step, done),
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

class _AllDoneDialog extends StatelessWidget {
  const _AllDoneDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.allStepsDoneTitle),
      content: Text(l10n.allStepsDoneBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.notYet),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.markDone),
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
