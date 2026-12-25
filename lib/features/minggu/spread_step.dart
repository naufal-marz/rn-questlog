import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/dashed_box.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../tugas/task.dart';
import 'draggable_task.dart';
import 'unscheduled_chips.dart';

/// Langkah ketiga Rencanakan Minggu: pilih satu tugas, lalu ketuk harinya.
class SpreadStep extends StatefulWidget {
  const SpreadStep({
    super.key,
    required this.tasks,
    required this.dayOf,
    required this.monday,
    required this.today,
    required this.title,
    required this.onPlace,
  });

  /// Yang bisa disebar: tugas minggu itu dan yang belum punya hari.
  final List<Task> tasks;

  /// Hari yang sedang dipilih untuk sebuah tugas, belum tentu tersimpan.
  final DateTime? Function(Task task) dayOf;
  final DateTime monday;
  final DateTime today;

  /// "Minggu ini" atau "Minggu depan".
  final String title;

  /// Tanpa hari berarti kembali ke Belum dijadwalkan.
  final void Function(Task task, DateTime? day) onPlace;

  @override
  State<SpreadStep> createState() => _SpreadStepState();
}

class _SpreadStepState extends State<SpreadStep> {
  String? _picked;

  void _pick(Task task) =>
      setState(() => _picked = _picked == task.id ? null : task.id);

  void _place(Task task, DateTime? day) {
    widget.onPlace(task, day);
    setState(() => _picked = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final unscheduled = [
      for (final task in widget.tasks)
        if (widget.dayOf(task) == null) task,
    ];
    final picked = widget.tasks.where((task) => task.id == _picked).firstOrNull;
    final pickedDay = picked == null ? null : widget.dayOf(picked);
    if (wideLayout(context)) return _wide(unscheduled, picked);

    return Column(
      children: [
        RelicPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              RelicSectionTitle(
                l10n.unscheduled,
                info: '${unscheduled.length}',
              ),
              const SizedBox(height: 4),
              if (unscheduled.isEmpty && pickedDay == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    l10n.allScheduled,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.textSecondary, fontSize: 14),
                  ),
                )
              else
                TaskChips(unscheduled, selected: _picked, onTap: _pick),
              if (picked != null && pickedDay != null)
                _PutHere(onTap: () => _place(picked, null)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        RelicPanel(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: RelicSectionTitle(
                  widget.title,
                  info: weekRange(widget.monday, l10n.localeName),
                ),
              ),
              for (var i = 0; i < 7; i++) ...[
                if (i > 0)
                  Divider(height: 1, indent: 6, endIndent: 6, color: c.divider),
                _day(addDays(widget.monday, i), picked, pickedDay),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Tujuh kolom. Tugas ditarik ke harinya, atau diketuk lalu harinya.
  Widget _wide(List<Task> unscheduled, Task? picked) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final pickedDay = picked == null ? null : widget.dayOf(picked);

    Widget area(
      DateTime? day,
      Widget Function({required bool target, required bool over}) child,
    ) {
      final past = day != null && day.isBefore(widget.today);
      final target = picked != null && !past && pickedDay != day;
      return TaskDropArea(
        accepts: (task) => !past && widget.dayOf(task) != day,
        onDrop: (task) => _place(task, day),
        builder: (_, over) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: target ? () => _place(picked, day) : null,
          child: child(target: target, over: over),
        ),
      );
    }

    Widget column(DateTime day) => area(day, ({
      required target,
      required over,
    }) {
      final tasks = [
        for (final task in widget.tasks)
          if (widget.dayOf(task) == day) task,
      ];
      final dim = day.isBefore(widget.today) || tasks.isEmpty && !target;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minHeight: 300),
        padding: const EdgeInsets.fromLTRB(7, 12, 7, 12),
        decoration: ShapeDecoration(
          color: over ? c.glow : c.glow.withValues(alpha: 0),
          shape: cutCorners(9, color: over ? c.accentSoft : null, width: 1.4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              DateFormat.E(l10n.localeName).format(day),
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
            Text(
              '${day.day}',
              textAlign: TextAlign.center,
              semanticsLabel: DateFormat.MMMMEEEEd(l10n.localeName).format(day),
              style: TextStyle(
                fontFamily: titleFont,
                color: dim ? c.textSecondary : c.text,
                fontSize: 21,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            for (final task in tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: DraggableTask(
                  key: ValueKey(task.id),
                  task: task,
                  child: DraggableBox(
                    task.title,
                    selected: task.id == _picked,
                    onTap: () => _pick(task),
                  ),
                ),
              ),
            if (target || over)
              _PutHere(
                onTap: () {
                  if (picked != null) _place(picked, day);
                },
              )
            else if (tasks.isEmpty)
              Text(
                l10n.noTasksYet,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary, fontSize: 13),
              ),
          ],
        ),
      );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        area(
          null,
          ({required target, required over}) => DecoratedBox(
            decoration: ShapeDecoration(
              color: over ? c.glow : c.glow.withValues(alpha: 0),
              shape: cutCorners(9),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Text(
                    l10n.unscheduled,
                    style: TextStyle(
                      color: c.text,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        if (unscheduled.isEmpty && !target)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              l10n.allScheduled,
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        DraggableChips(
                          unscheduled,
                          selected: _picked,
                          onTap: _pick,
                        ),
                        if (target && picked != null)
                          SizedBox(
                            width: 130,
                            child: _PutHere(onTap: () => _place(picked, null)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    weekRange(widget.monday, l10n.localeName),
                    style: TextStyle(
                      color: c.goldTitle,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: c.panel,
            shape: cutCorners(12, color: c.goldPale, width: 1.3),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) VerticalDivider(width: 1, color: c.divider),
                  Expanded(child: column(addDays(widget.monday, i))),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _day(DateTime day, Task? picked, DateTime? pickedDay) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final tasks = [
      for (final task in widget.tasks)
        if (widget.dayOf(task) == day) task,
    ];
    final past = day.isBefore(widget.today);
    final target = picked != null && !past && pickedDay != day;
    final dim = past || tasks.isEmpty && !target;

    return Semantics(
      button: target,
      child: InkWell(
        onTap: target ? () => _place(picked, day) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: DateFormat.E(l10n.localeName).format(day),
                          style: TextStyle(
                            color: dim ? c.textSecondary : c.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: '  ${day.day}',
                          style: TextStyle(color: c.textSecondary),
                        ),
                      ],
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final task in tasks)
                      _TaskBox(
                        task,
                        selected: task.id == _picked,
                        onTap: () => _pick(task),
                      ),
                    if (target) _PutHere(onTap: () => _place(picked, day)),
                    if (tasks.isEmpty && !target) const SizedBox(height: 30),
                  ],
                ),
              ),
              SizedBox(
                width: 28,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    tasks.isEmpty ? '' : '${tasks.length}',
                    textAlign: TextAlign.end,
                    style: TextStyle(color: c.text, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskBox extends StatelessWidget {
  const _TaskBox(this.task, {required this.selected, required this.onTap});

  final Task task;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? c.accent : c.panel,
          shape: cutCorners(
            7,
            color: selected ? c.gold : c.chipBorder,
            width: 1.1,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? c.panel : c.text,
                  fontSize: 14.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kotak putus-putus "Taruh di sini".
class _PutHere extends StatelessWidget {
  const _PutHere({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: DashedBox(
        color: c.accent,
        fill: c.glow,
        cut: 7,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            AppLocalizations.of(context).putHere,
            style: TextStyle(
              color: c.accent,
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
