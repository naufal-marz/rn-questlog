import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/time/dates.dart';
import '../../core/widgets/dashed_box.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../tugas/task.dart';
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
