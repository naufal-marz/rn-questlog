import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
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
  showUndoMessage(
    messenger,
    text: l10n.taskDeletedShort,
    undo: l10n.undo,
    onUndo: () => repository.restore(deleted),
  );
}

/// Sedang ada pesan dengan tombol Urungkan. Notifikasi lain di tempat yang sama
/// menyingkir dulu.
final undoMessageShowing = ValueNotifier(false);
var _messages = 0;

/// Pesan bergaya panel dengan tombol Urungkan, tampil 5 detik.
void showUndoMessage(
  ScaffoldMessengerState messenger, {
  required String text,
  required String undo,
  required VoidCallback onUndo,
}) {
  messenger.hideCurrentSnackBar();
  final number = ++_messages;
  final message = messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 5),
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      content: _UndoMessage(
        text: text,
        undo: undo,
        onUndo: () {
          messenger.hideCurrentSnackBar();
          onUndo();
        },
      ),
    ),
  );
  undoMessageShowing.value = true;
  unawaited(
    message.closed.whenComplete(() {
      // Pesan yang lebih baru mungkin sudah menggantikannya.
      if (number == _messages) undoMessageShowing.value = false;
    }),
  );
}

class _UndoMessage extends StatelessWidget {
  const _UndoMessage({
    required this.text,
    required this.undo,
    required this.onUndo,
  });

  final String text;
  final String undo;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: c.glow, shape: cutCorners(11)),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Material(
              color: c.panel,
              shape: cutCorners(10, color: c.gold, width: 1.4),
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      size: 19,
                      color: c.textSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          fontFamily: bodyFont,
                          color: c.text,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onUndo,
                      child: Text(
                        undo,
                        style: TextStyle(
                          color: c.accent,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
