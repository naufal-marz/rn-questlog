import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import 'subtask.dart';
import 'task.dart';
import 'task_repository.dart';

/// Mencentang satu sub-tugas. Kalau itu yang terakhir, aplikasi menawarkan
/// menandai tugasnya selesai juga.
Future<void> changeSubtaskDone(
  BuildContext context,
  WidgetRef ref, {
  required Task task,
  required List<Subtask> steps,
  required Subtask step,
  required bool done,
}) async {
  ChangeTimer.start();
  final repository = await ref.read(taskRepositoryProvider.future);
  await repository.setSubtaskDone(step.id, done: done);
  final finished =
      done && steps.every((other) => other.id == step.id || other.isDone);
  if (!finished || !task.isOpen || !context.mounted) return;
  final yes = await showDialog<bool>(
    context: context,
    builder: (_) => const _AllDoneDialog(),
  );
  if (yes == true) await repository.setDone(task.id, done: true);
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
