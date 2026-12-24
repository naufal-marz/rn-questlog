import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/strike_text.dart';
import '../kategori/category_repository.dart';
import 'delete_task.dart';
import 'task.dart';
import 'task_detail_sheet.dart';
import 'task_labels.dart';
import 'task_repository.dart';
import 'today_plan.dart';

/// Satu tugas di daftar: kotak centang, nama, keterangan, dan tombol hapus.
/// Mengetuk namanya membuka Detail Tugas.
class TaskRow extends ConsumerWidget {
  const TaskRow(this.task, {super.key, this.large = false});

  final Task task;

  /// Tulisan dan kotak centang yang lebih besar, untuk panel Fokus.
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.relic;
    final day = ref.watch(currentDayProvider);
    final l10n = AppLocalizations.of(context);
    final info = taskInfo(
      task,
      today: day,
      categories: ref.watch(categoriesProvider).value ?? const [],
      l10n: l10n,
    );
    final late = task.lateSince(day) != null;

    return Row(
      children: [
        Transform.translate(
          offset: Offset(large ? 6 : -10, 0),
          child: RelicCheckbox(
            value: task.isDone,
            label: task.title,
            large: large,
            onChanged: (done) async {
              ChangeTimer.start();
              final repository = await ref.read(taskRepositoryProvider.future);
              await repository.setDone(task.id, done: done);
            },
          ),
        ),
        SizedBox(width: large ? 12 : 0),
        Expanded(
          child: InkWell(
            onTap: () => showTaskDetailSheet(context, task.id),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: large ? 5 : 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StrikeText(
                    task.title,
                    struck: task.isDone,
                    struckColor: c.textSecondary,
                    maxLines: 3,
                    style: TextStyle(
                      color: c.text,
                      fontSize: large ? 17.5 : 15.5,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    info,
                    style: TextStyle(
                      color: late ? c.danger : c.textSecondary,
                      fontSize: large ? 13.5 : 13,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _DeleteButton(
          label: l10n.deleteTask,
          title: task.title,
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await deleteTaskWithUndo(
              task,
              repository: await ref.read(taskRepositoryProvider.future),
              messenger: messenger,
              l10n: l10n,
            );
          },
        ),
      ],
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
