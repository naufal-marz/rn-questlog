import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import 'task.dart';
import 'task_repository.dart';

/// Menghapus [task] dan menawarkan Urungkan selama 5 detik.
Future<void> deleteTaskWithUndo(
  Task task, {
  required TaskRepository repository,
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
}) async {
  ChangeTimer.start();
  final deleted = await repository.delete(task.id);
  if (deleted == null || !messenger.mounted) return;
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
