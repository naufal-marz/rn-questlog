import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_shapes.dart';
import '../../core/widgets/relic_sheet.dart';
import 'task.dart';
import 'task_repository.dart';

/// Lembar sederhana berisi nama tugas. Diganti Tambah Cepat (21) dan Detail
/// Tugas (22) di langkah 8.2.
Future<void> showAddTaskSheet(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final repository = await ref.read(taskRepositoryProvider.future);
  if (!context.mounted) return;
  await _showTitleSheet(context, heading: l10n.addTask, onSave: repository.add);
}

Future<void> showRenameTaskSheet(
  BuildContext context,
  WidgetRef ref,
  Task task,
) async {
  final l10n = AppLocalizations.of(context);
  final repository = await ref.read(taskRepositoryProvider.future);
  if (!context.mounted) return;
  await _showTitleSheet(
    context,
    heading: l10n.editTask,
    initial: task.title,
    onSave: (title) async {
      if (title != task.title) await repository.rename(task.id, title);
    },
  );
}

Future<void> _showTitleSheet(
  BuildContext context, {
  required String heading,
  required Future<void> Function(String title) onSave,
  String initial = '',
}) => showRelicSheet<void>(
  context,
  builder: (_) =>
      _TitleSheet(heading: heading, initial: initial, onSave: onSave),
);

class _TitleSheet extends StatefulWidget {
  const _TitleSheet({
    required this.heading,
    required this.initial,
    required this.onSave,
  });

  final String heading;
  final String initial;
  final Future<void> Function(String title) onSave;

  @override
  State<_TitleSheet> createState() => _TitleSheetState();
}

class _TitleSheetState extends State<_TitleSheet> {
  late final _title = TextEditingController(text: widget.initial);
  var _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// Disimpan dulu, baru lembarnya ditutup. Kalau dibalik, penyimpanannya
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
    final c = context.relic;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.heading,
          style: TextStyle(color: c.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.panel,
            shape: cutCorners(12, color: c.accent, width: 1.8),
          ),
          child: TextField(
            controller: _title,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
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
        const SizedBox(height: 12),
        RelicButton(label: l10n.save, onPressed: _save),
      ],
    );
  }
}
