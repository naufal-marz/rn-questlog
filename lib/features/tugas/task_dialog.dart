import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import 'task.dart';
import 'task_repository.dart';

Future<void> showAddTaskDialog(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final repository = await ref.read(taskRepositoryProvider.future);
  if (!context.mounted) return;
  await _showTitleDialog(
    context,
    heading: l10n.addTask,
    onSave: repository.add,
  );
}

Future<void> showRenameTaskDialog(
  BuildContext context,
  WidgetRef ref,
  Task task,
) async {
  final l10n = AppLocalizations.of(context);
  final repository = await ref.read(taskRepositoryProvider.future);
  if (!context.mounted) return;
  await _showTitleDialog(
    context,
    heading: l10n.editTask,
    initial: task.title,
    onSave: (title) async {
      if (title != task.title) await repository.rename(task.id, title);
    },
  );
}

Future<void> _showTitleDialog(
  BuildContext context, {
  required String heading,
  required Future<void> Function(String title) onSave,
  String initial = '',
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _TitleDialog(heading: heading, initial: initial, onSave: onSave),
);

class _TitleDialog extends StatefulWidget {
  const _TitleDialog({
    required this.heading,
    required this.initial,
    required this.onSave,
  });

  final String heading;
  final String initial;
  final Future<void> Function(String title) onSave;

  @override
  State<_TitleDialog> createState() => _TitleDialogState();
}

class _TitleDialogState extends State<_TitleDialog> {
  late final _title = TextEditingController(text: widget.initial);
  var _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// Disimpan dulu, baru dialognya ditutup. Kalau dibalik, penyimpanannya
  /// berebut dengan animasi menutup sehingga daftar terasa terlambat berubah.
  /// Nama kosong tidak bisa disimpan.
  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty || _saving) return;
    _saving = true;
    ChangeTimer.start();
    try {
      await widget.onSave(title);
      if (mounted) Navigator.pop(context);
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.heading),
      content: TextField(
        controller: _title,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(labelText: l10n.taskTitleLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
