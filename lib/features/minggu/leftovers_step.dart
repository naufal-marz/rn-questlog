import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/task_and_choices.dart';
import '../kategori/category_repository.dart';
import '../tugas/delete_task.dart';
import '../tugas/task.dart';
import '../tugas/task_labels.dart';
import '../tugas/task_repository.dart';

/// Nasib satu tugas yang belum selesai.
enum Fate { bring, later, delete }

/// Panel "Belum selesai": dipakai oleh langkah pertama Rencanakan Minggu dan
/// langkah kedua Review Minggu. Mengetuk pilihan yang aktif melepasnya, dan
/// tugas yang belum diputuskan tidak berubah.
class LeftoversPanel extends ConsumerWidget {
  const LeftoversPanel({
    super.key,
    required this.tasks,
    required this.today,
    required this.bringLabel,
    required this.fates,
    required this.onChanged,
  });

  final List<Task> tasks;
  final DateTime today;

  /// "Minggu ini" atau "Minggu depan".
  final String bringLabel;
  final Map<String, Fate> fates;
  final void Function(Task task, Fate? fate) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final categories = ref.watch(categoriesProvider).value ?? const [];

    String info(Task task) => [
      ?categories
          .where((category) => category.id == task.categoryId)
          .firstOrNull
          ?.label(l10n),
      if (task.dueDate case final due?)
        l10n.dueDay(relativeDay(due, today, l10n)),
      if (task.moves > 0) l10n.movedTimes(task.moves),
      if (task.dueDate == null && task.moves == 0) l10n.noDueDateInline,
    ].join(' · ').capitalized;

    return Column(
      children: [
        RelicPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              RelicSectionTitle(l10n.unfinished, info: '${tasks.length}'),
              for (final (i, task) in tasks.indexed) ...[
                if (i > 0) Divider(height: 1, color: c.divider),
                const SizedBox(height: 14),
                TaskAndChoices(
                  about: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 15.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        info(task),
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                  choices: Wrap(
                    spacing: 8,
                    children: [
                      for (final (fate, label) in [
                        (Fate.bring, bringLabel),
                        (Fate.later, l10n.keepForLater),
                        (Fate.delete, l10n.deleteChoice),
                      ])
                        RelicChip(
                          label: label,
                          selected: fates[task.id] == fate,
                          onTap: () => onChanged(
                            task,
                            fates[task.id] == fate ? null : fate,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.keepForLaterNote,
          textAlign: TextAlign.center,
          style: TextStyle(color: c.textSecondary, fontSize: 13.5),
        ),
      ],
    );
  }
}

/// Menjalankan keputusan di [LeftoversPanel]. Yang dihapus bisa diurungkan.
Future<void> applyFates(
  BuildContext context,
  WidgetRef ref, {
  required DateTime toWeek,
  required Map<String, Fate> fates,
}) async {
  if (fates.isEmpty) return;
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  List<String> of(Fate fate) => [
    for (final MapEntry(:key, :value) in fates.entries)
      if (value == fate) key,
  ];
  ChangeTimer.start();
  final repository = await ref.read(taskRepositoryProvider.future);
  final deleted = await repository.settle(
    toWeek,
    toWeek: of(Fate.bring),
    toLater: of(Fate.later),
    remove: of(Fate.delete),
  );
  if (deleted.isEmpty || !messenger.mounted) return;
  showUndoMessage(
    messenger,
    text: l10n.tasksDeletedCount(deleted.length),
    undo: l10n.undo,
    onUndo: () => repository.restoreAll(deleted),
  );
}
