import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/phone_design.dart';
import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/strike_text.dart';
import '../../core/widgets/swipe_to_delete.dart';
import '../karakter/xp_repository.dart';
import '../kategori/category_repository.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import '../questline/questline_icons.dart';
import 'delete_task.dart';
import 'highlighted_task.dart';
import 'subtask.dart';
import 'subtask_done.dart';
import 'task.dart';
import 'task_detail_sheet.dart';
import 'task_labels.dart';
import 'task_repository.dart';
import 'today_plan.dart';

enum TaskLook {
  normal,

  /// Kotak centang segi delapan yang lebih besar, di panel Fokus.
  focus,

  /// Lebih redup, di bingkai abu-abu bagian Selesai.
  done,
}

/// Satu tugas di daftar, selebar panelnya. Mengetuk namanya membuka Detail
/// Tugas. Di HP dihapus dengan digeser ke kiri, di web lewat tempat sampah.
class TaskRow extends ConsumerStatefulWidget {
  const TaskRow(
    this.task, {
    super.key,
    this.look = TaskLook.normal,
    this.leaving = false,
    this.swipeHint = false,
  });

  final Task task;
  final TaskLook look;

  /// Sedang melipat pergi dari daftarnya.
  final bool leaving;

  /// Boleh disorot petunjuk geser untuk hapus.
  final bool swipeHint;

  @override
  ConsumerState<TaskRow> createState() => _TaskRowState();
}

class _TaskRowState extends ConsumerState<TaskRow>
    with AutomaticKeepAliveClientMixin {
  /// Daftar sub-tugasnya sedang terbuka.
  var _open = false;

  /// Di web: mouse di atas barisnya, atau dipilih lewat keyboard.
  var _hover = false;
  var _focused = false;

  /// Isi terakhir, tetap ditampilkan selama daftarnya melipat.
  var _steps = const <Subtask>[];

  @override
  bool get wantKeepAlive => _open;

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await deleteTaskWithUndo(
      widget.task,
      repository: await ref.read(taskRepositoryProvider.future),
      messenger: messenger,
      l10n: l10n,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = context.relic;
    final task = widget.task;
    final look = widget.look;
    final focus = look == TaskLook.focus;
    final muted = look == TaskLook.done;
    final day = ref.watch(currentDayProvider);
    final l10n = AppLocalizations.of(context);
    final info = taskInfo(
      task,
      today: day,
      categories: ref.watch(categoriesProvider).value ?? const [],
      playerClass: ref.watch(playerClassProvider),
      l10n: l10n,
    );
    final late = task.lateSince(day) != null;
    final hasSteps = task.subtasksTotal > 0;
    final wide = wideLayout(context);
    if (_open) _steps = ref.watch(subtasksProvider(task.id)).value ?? _steps;

    final line = Row(
      children: [
        const SizedBox(width: 6),
        Opacity(
          opacity: muted ? 0.62 : 1,
          child: RelicCheckbox(
            value: task.isDone,
            missed: task.isMissed,
            label: task.title,
            large: focus,
            ring: task.ring(c),
            onChanged: (done) async {
              ChangeTimer.start();
              final repository = await ref.read(taskRepositoryProvider.future);
              await repository.setDone(task.id, done: done);
            },
          ),
        ),
        Expanded(
          child: InkWell(
            onTap: () => showTaskDetailSheet(context, task.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StrikeText(
                    task.title,
                    struck: task.isDone,
                    struckColor: c.textSecondary,
                    maxLines: 3,
                    style: TextStyle(
                      color: task.isMissed ? c.textSecondary : c.text,
                      fontSize: 15.5,
                      height: 1.2,
                      fontWeight: muted ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    info,
                    style: TextStyle(
                      color: task.isMissed
                          ? c.missedText
                          : late
                          ? c.danger
                          : c.textSecondary,
                      fontSize: 13,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (task.questlineName case final quest? when !task.isDone)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: QuestBadge(task.questlineIcon, name: quest),
          ),
        // Di komputer tempat sampahnya baru terlihat saat mouse di barisnya.
        // Di layar sempit (browser HP) tidak ada mouse, jadi selalu ada.
        if (!phoneDesign)
          Opacity(
            opacity: !wide || _hover || _focused ? 1 : 0,
            alwaysIncludeSemantics: true,
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onFocusChange: (value) => setState(() => _focused = value),
              child: _DeleteButton(
                label: l10n.deleteTask,
                title: task.title,
                onPressed: _delete,
              ),
            ),
          ),
        if (hasSteps)
          _StepsButton(
            open: _open,
            onPressed: () {
              setState(() => _open = !_open);
              updateKeepAlive();
            },
          ),
        SizedBox(width: phoneDesign && !hasSteps ? 14 : 6),
      ],
    );

    final body = Column(
      children: [
        line,
        Fold(
          visible: _open && hasSteps && _steps.isNotEmpty,
          child: Padding(
            padding: const EdgeInsets.only(left: 50, right: 14, bottom: 6),
            child: Column(
              children: [
                for (final step in _steps)
                  _StepRow(
                    step,
                    onChanged: (done) => changeSubtaskDone(
                      context,
                      ref,
                      task: task,
                      steps: _steps,
                      step: step,
                      done: done,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
    if (phoneDesign) {
      final swipe = SwipeToDelete(
        label: l10n.deleteTask,
        onDelete: () {
          // Sudah pernah menggeser, jadi petunjuknya tidak perlu lagi.
          unawaited(
            markHint(ref.read(hintRepositoryProvider.future), Hint.swipeDelete),
          );
          return _delete();
        },
        background: muted ? c.mutedPanel : c.panel,
        leaving: widget.leaving,
        inset: focus ? 4 : 1.5,
        child: body,
      );
      return HintAnchor(
        Hint.swipeDelete,
        enabled: widget.swipeHint && !widget.leaving,
        child: swipe,
      );
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: ValueListenableBuilder(
        valueListenable: highlightedTask,
        builder: (_, highlighted, child) {
          final marked = wide && highlighted == task.id;
          return DecoratedBox(
            decoration: ShapeDecoration(
              color: marked || wide && _hover
                  ? c.glow
                  : c.glow.withValues(alpha: 0),
              shape: cutCorners(9, color: marked ? c.accent : null, width: 1.6),
            ),
            child: child,
          );
        },
        child: body,
      ),
    );
  }
}

/// Kotak kecil berpanah yang membuka daftar sub-tugas.
class _StepsButton extends StatelessWidget {
  const _StepsButton({required this.open, required this.onPressed});

  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : foldTime;
    return Semantics(
      button: true,
      expanded: open,
      label: open ? l10n.hideSubtasks : l10n.showSubtasks,
      child: InkResponse(
        radius: 24,
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: time,
              width: 24,
              height: 24,
              decoration: ShapeDecoration(
                color: open ? c.glow : c.glow.withValues(alpha: 0),
                shape: cutCorners(7, color: open ? c.accentSoft : c.goldPale),
              ),
              child: AnimatedRotation(
                turns: open ? 0.5 : 0,
                duration: time,
                curve: Curves.easeInOut,
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                  color: open ? c.accent : c.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Satu sub-tugas di bawah tugasnya. Seluruh barisnya bisa diketuk.
class _StepRow extends StatelessWidget {
  const _StepRow(this.step, {required this.onChanged});

  final Subtask step;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    void toggle() => onChanged(!step.isDone);
    return MergeSemantics(
      child: InkWell(
        onTap: toggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                height: 30,
                child: OverflowBox(
                  maxWidth: 40,
                  maxHeight: 40,
                  child: RelicCheckbox(
                    value: step.isDone,
                    label: '',
                    dense: true,
                    onChanged: (_) => toggle(),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: StrikeText(
                  step.title,
                  struck: step.isDone,
                  struckColor: c.textSecondary,
                  maxLines: 2,
                  style: TextStyle(color: c.text, fontSize: 14, height: 1.25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tempat sampah yang samar, supaya tidak bersaing dengan nama tugasnya.
/// Menjadi jelas saat mouse di atasnya atau dipilih lewat keyboard.
class _DeleteButton extends StatelessWidget {
  const _DeleteButton({
    required this.label,
    required this.title,
    required this.onPressed,
  });

  final String label;

  /// Nama tugasnya, untuk pembaca layar.
  final String title;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(44, 48)),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.pressed)
              ? c.danger
              : c.textSecondary.withValues(alpha: 0.5),
        ),
      ),
      icon: Icon(Icons.delete_outline, size: 20, semanticLabel: title),
    );
  }
}
