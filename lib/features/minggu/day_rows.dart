import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/fold.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_shapes.dart';
import '../tugas/task.dart';
import '../tugas/task_row.dart';
import 'week_plan.dart';

/// Panel berisi tujuh hari. Mengetuk hari ini membuka Hari Ini, dan mengetuk
/// hari lain membuka daftar tugasnya di tempat.
class DayRows extends StatefulWidget {
  const DayRows({super.key, required this.plan, required this.today});

  final WeekPlan plan;
  final DateTime today;

  @override
  State<DayRows> createState() => _DayRowsState();
}

class _DayRowsState extends State<DayRows> {
  DateTime? _open;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final days = widget.plan.days;
    return RelicPanel(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (final (i, plan) in days.indexed) ...[
            // Hari ini sudah punya kotak sendiri, jadi tanpa garis pemisah.
            if (i > 0 &&
                plan.day != widget.today &&
                days[i - 1].day != widget.today)
              Divider(height: 1, indent: 10, endIndent: 10, color: c.divider),
            _DayRow(
              plan,
              today: widget.today,
              open: _open == plan.day,
              onTap: () => plan.day == widget.today
                  ? context.go('/hari-ini')
                  : setState(() => _open = _open == plan.day ? null : plan.day),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow(
    this.plan, {
    required this.today,
    required this.open,
    required this.onTap,
  });

  final DayPlan plan;
  final DateTime today;
  final bool open;
  final VoidCallback onTap;

  /// Keterangan satu baris, dan angka di kanan. Tanpa angka berarti semua
  /// tugasnya sudah selesai.
  static (String, int?) _summary(
    DayPlan plan,
    AppLocalizations l10n, {
    required bool past,
  }) {
    final DayPlan(:open, :done) = plan;
    if (open.isEmpty && done.isEmpty) {
      return (past ? l10n.noTasksThatDay : l10n.noTasksYet, 0);
    }
    if (open.isEmpty) return (l10n.countDone(done.length), null);
    if (past) {
      return (
        [
          if (done.isNotEmpty) l10n.countDone(done.length),
          l10n.countOpen(open.length),
        ].join(', '),
        open.length,
      );
    }
    return (
      open.length <= 2
          ? open.map((Task task) => task.title).join(', ')
          : l10n.andOthers(open.first.title, open.length - 1),
      open.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final now = plan.day == today;
    final past = plan.day.isBefore(today);
    final (text, count) = _summary(plan, l10n, past: past);
    final dim = past || count == 0;
    final empty = count == 0;

    final row = Material(
      color: now ? c.glow : c.glow.withValues(alpha: 0),
      shape: cutCorners(7, color: now ? c.accentSoft : null, width: 1.1),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: empty && !now ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 18, 4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 28),
            child: Row(
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.5,
                  child: SizedBox(
                    width: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.5)
                        .scale(60),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: DateFormat.E(l10n.localeName)
                                .format(plan.day),
                            style: TextStyle(
                              color: dim ? c.textSecondary : c.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: '  ${plan.day.day}',
                            style: TextStyle(color: c.textSecondary),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      semanticsLabel: DateFormat.MMMMEEEEd(l10n.localeName)
                          .format(plan.day),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: dim ? c.textSecondary : c.text,
                      fontSize: 14,
                      fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (count == null)
                  Icon(Icons.check, size: 17, color: c.accent)
                else if (count > 0)
                  Text(
                    '$count',
                    style: TextStyle(
                      color: now
                          ? c.accent
                          : past
                          ? c.textSecondary
                          : c.text,
                      fontSize: 14,
                      fontWeight: now ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            button: !empty || now,
            expanded: now || empty ? null : open,
            child: row,
          ),
        ),
        Fold(
          visible: open && !empty,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                for (final task in plan.all)
                  TaskRow(task, key: ValueKey(task.id)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
