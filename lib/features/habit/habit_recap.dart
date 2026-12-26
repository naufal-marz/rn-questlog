import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/device/wide_layout.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_medallion.dart';
import '../../core/widgets/relic_panel.dart';
import '../../game/habit_history.dart';
import 'habit.dart';
import 'habit_labels.dart';

/// Rekap habit di langkah terakhir Review Minggu, menurut tipenya. Satu
/// bingkai di HP, berdampingan di komputer.
class HabitRecap extends StatelessWidget {
  const HabitRecap(this.habits, {super.key, required this.monday});

  final List<HabitHistory> habits;
  final DateTime monday;

  /// Ada habit yang sudah dibuat di minggu [monday].
  static bool hasAny(List<HabitHistory> habits, DateTime monday) =>
      habits.any((history) => history.recap(monday) != null);

  @override
  Widget build(BuildContext context) {
    final wide = wideLayout(context);
    final types = [
      for (final type in HabitType.values)
        if ([
              for (final history in habits)
                if (history.habit.type == type && history.recap(monday) != null)
                  history,
            ]
            case final own when own.isNotEmpty)
          _Type(type: type, habits: own, monday: monday),
    ];
    if (!wide) {
      return RelicPanel(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
        child: Column(children: types),
      );
    }
    // Bingkainya setinggi tipe yang habitnya paling banyak.
    final most = types.map((type) => type.habits.length).reduce(math.max);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, type) in types.indexed) ...[
          if (i > 0) const SizedBox(width: 20),
          Expanded(
            child: RelicPanel(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: 34 + most * 53),
                child: type,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Type extends StatelessWidget {
  const _Type({required this.type, required this.habits, required this.monday});

  final HabitType type;
  final List<HabitHistory> habits;
  final DateTime monday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final wide = wideLayout(context);

    String result(HabitHistory history) {
      final (:count, :due) = history.recap(monday)!;
      return type == HabitType.vow
          ? l10n.keptOfDays(count, due)
          : l10n.timesCount(count);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        RelicSectionTitle(type.label(l10n)),
        const SizedBox(height: 4),
        for (final (i, history) in habits.indexed) ...[
          if (i > 0)
            Divider(height: 1, indent: wide ? 48 : 20, color: c.divider),
          MergeSemantics(
            child: Padding(
              padding: EdgeInsets.fromLTRB(wide ? 0 : 20, 8, 0, 8),
              child: Row(
                children: [
                  if (wide) ...[
                    RelicMedallion(
                      icon: habitIcon(history.habit.icon),
                      size: 36,
                      color: c.accent,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      history.habit.name,
                      style: TextStyle(color: c.text, fontSize: 15),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    result(history),
                    style: TextStyle(
                      color: c.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
