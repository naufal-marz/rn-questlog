import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/relic_date_picker.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_options.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/task_and_choices.dart';
import '../../core/widgets/two_columns.dart';
import '../../game/habit_history.dart';
import '../habit/habit.dart';
import '../habit/habit_today.dart';
import '../karakter/xp_repository.dart';
import '../kategori/category_repository.dart';
import '../petunjuk/hint.dart';
import '../petunjuk/hint_anchor.dart';
import '../tugas/missed_switch.dart';
import '../tugas/task.dart';
import '../tugas/task_labels.dart';

/// Keputusan untuk satu sisa kemarin: dihapus, atau dikerjakan di hari [day].
/// Tanpa hari berarti kembali ke Belum dijadwalkan.
class Verdict {
  const Verdict.move(this.day) : delete = false;
  const Verdict.remove() : day = null, delete = true;

  final DateTime? day;
  final bool delete;
}

enum _Move { tomorrow, pick, none }

/// Langkah pertama Rencanakan Hari Ini. Yang belum diputuskan tidak berubah.
class YesterdayStep extends ConsumerWidget {
  const YesterdayStep({
    super.key,
    required this.tasks,
    required this.verdicts,
    required this.onChanged,
    required this.vows,
    required this.marks,
    required this.onMarked,
    required this.missed,
    required this.onMissed,
  });

  /// Yang sakelar Terlewatnya menyala. Baru disimpan saat menekan Lanjut.
  final Set<String> missed;
  final void Function(Task task, bool missed) onMissed;

  final List<Task> tasks;
  final Map<String, Verdict> verdicts;
  final void Function(Task task, Verdict? verdict) onChanged;

  /// Ikrar kemarin yang belum diisi, dan pilihan sementaranya.
  final List<HabitHistory> vows;
  final Map<String, HabitMark> marks;
  final void Function(String id, HabitMark? mark) onMarked;

  Future<void> _move(BuildContext context, Task task, DateTime today) async {
    final l10n = AppLocalizations.of(context);
    final choice = await showRelicOptions<_Move>(
      context,
      title: l10n.moveDayTitle,
      options: [
        (_Move.tomorrow, l10n.dayTomorrow),
        (_Move.pick, l10n.pickDate),
        (_Move.none, l10n.noDay),
      ],
      selected: null,
    );
    switch (choice?.value) {
      case null:
        return;
      case _Move.tomorrow:
        onChanged(task, Verdict.move(addDays(today, 1)));
      case _Move.none:
        onChanged(task, const Verdict.move(null));
      case _Move.pick:
        if (!context.mounted) return;
        final picked = await showRelicDatePicker(
          context,
          title: l10n.pickDayTitle,
          initial: addDays(today, 1),
          asked: true,
          subject: task.title,
        );
        final day = picked?.value;
        if (day != null) onChanged(task, Verdict.move(day));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final today = ref.watch(currentDayProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    final note = TextStyle(color: c.textSecondary, fontSize: 13.5);
    final work = tasks.isEmpty
        ? null
        : RelicPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                RelicSectionTitle(
                  l10n.unfinishedTasks,
                  info: '${tasks.length}',
                ),
                for (final (i, task) in tasks.indexed) ...[
                  if (i > 0) Divider(height: 1, color: c.divider),
                  const SizedBox(height: 14),
                  HintAnchor(
                    Hint.missed,
                    enabled: task.canBeMissed(today),
                    child: TaskAndChoices(
                      about: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: TextStyle(
                                    color: missed.contains(task.id)
                                        ? c.textSecondary
                                        : c.text,
                                    fontSize: 15.5,
                                    height: 1.25,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  taskInfo(
                                    task,
                                    today: today,
                                    categories: categories,
                                    playerClass: ref.watch(playerClassProvider),
                                    l10n: l10n,
                                    missed: missed.contains(task.id),
                                  ),
                                  style: TextStyle(
                                    color: missed.contains(task.id)
                                        ? c.missedMark
                                        : c.textSecondary,
                                    fontSize: 13,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (task.canBeMissed(today)) ...[
                            const SizedBox(width: 10),
                            MissedSwitch(
                              value: missed.contains(task.id),
                              task: task.title,
                              onChanged: (value) => onMissed(task, value),
                            ),
                          ],
                        ],
                      ),
                      choices: _choices(context, task, today),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          );
    final habits = vows.isEmpty
        ? null
        : UnfilledVows(vows: vows, marks: marks, onChanged: onMarked);

    return Column(
      children: [
        if ((work, habits) case (final work?, final habits?))
          TwoColumns(left: work, right: habits)
        else
          ?(work ?? habits),
        const SizedBox(height: 14),
        if (work != null)
          Text(l10n.undecidedNote, textAlign: TextAlign.center, style: note),
        if (habits != null)
          Text(l10n.vowsNote, textAlign: TextAlign.center, style: note),
      ],
    );
  }

  Widget _choices(BuildContext context, Task task, DateTime today) {
    final l10n = AppLocalizations.of(context);
    final verdict = verdicts[task.id];
    final delete = verdict?.delete ?? false;
    final now = verdict != null && !delete && verdict.day == today;
    final moved = verdict != null && !delete && !now;
    // Yang terlewat tidak dijadwalkan lagi, tetapi masih bisa dihapus.
    final off = missed.contains(task.id);
    Widget dimmed(Widget chip) => Opacity(opacity: off ? 0.4 : 1, child: chip);
    return Wrap(
      spacing: 8,
      children: [
        dimmed(
          RelicChip(
            label: l10n.dayToday,
            selected: now,
            onTap: off
                ? null
                : () => onChanged(task, now ? null : Verdict.move(today)),
          ),
        ),
        dimmed(
          RelicChip(
            label: !moved
                ? l10n.moveDay
                : switch (verdict.day) {
                    null => l10n.noDay,
                    final day when day == addDays(today, 1) => l10n.dayTomorrow,
                    final day => shortDate(day, l10n.localeName),
                  },
            selected: moved,
            onTap: off
                ? null
                : () => moved
                      ? onChanged(task, null)
                      : _move(context, task, today),
          ),
        ),
        RelicChip(
          label: l10n.deleteChoice,
          selected: delete,
          onTap: () => onChanged(task, delete ? null : const Verdict.remove()),
        ),
      ],
    );
  }
}
