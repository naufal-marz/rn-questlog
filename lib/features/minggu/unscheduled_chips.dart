import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../tugas/task.dart';
import '../tugas/task_detail_sheet.dart';

/// "Belum dijadwalkan": tugas tanpa hari. Mengetuknya membuka Detail Tugas.
class UnscheduledChips extends StatelessWidget {
  const UnscheduledChips(this.tasks, {super.key});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).unscheduled,
          style: TextStyle(color: context.relic.textSecondary, fontSize: 13.5),
        ),
        TaskChips(
          tasks,
          onTap: (task) => showTaskDetailSheet(context, task.id),
        ),
      ],
    ),
  );
}

/// Tugas sebagai tombol kecil. Yang banyak dipotong dulu, supaya tidak
/// memenuhi layar.
class TaskChips extends StatefulWidget {
  const TaskChips(this.tasks, {super.key, required this.onTap, this.selected});

  final List<Task> tasks;
  final ValueChanged<Task> onTap;

  /// ID tugas yang sedang dipilih.
  final String? selected;

  static const _short = 6;

  @override
  State<TaskChips> createState() => _TaskChipsState();
}

class _TaskChipsState extends State<TaskChips> {
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hidden = widget.tasks.length - TaskChips._short;
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final task
            in _all ? widget.tasks : widget.tasks.take(TaskChips._short))
          RelicChip(
            key: ValueKey(task.id),
            label: task.title,
            oneLine: true,
            selected: task.id == widget.selected,
            onTap: () => widget.onTap(task),
          ),
        if (hidden > 0)
          TextButton(
            onPressed: () => setState(() => _all = !_all),
            child: Text(_all ? l10n.showLess : l10n.moreCount(hidden)),
          ),
      ],
    );
  }
}
