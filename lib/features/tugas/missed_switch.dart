import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';

/// Sakelar "Terlewat" di kanan atas kartu tugas, di Rencanakan Hari Ini dan
/// Review Minggu.
class MissedSwitch extends StatelessWidget {
  const MissedSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.task,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  /// Nama tugasnya, untuk pembaca layar.
  final String task;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final time = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    return Semantics(
      container: true,
      toggled: value,
      label: '${l10n.missed}, $task',
      excludeSemantics: true,
      onTap: () => onChanged(!value),
      child: InkWell(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.missed,
                style: TextStyle(
                  color: value ? c.missedText : c.textSecondary,
                  fontSize: 13.5,
                  fontWeight: value ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: time,
                width: 42,
                height: 22,
                padding: const EdgeInsets.all(3),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: ShapeDecoration(
                  color: value ? c.button : c.divider,
                  shape: cutCorners(8, color: c.gold, width: 1.2),
                ),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: c.panel,
                    shape: cutCorners(5, color: c.gold, width: 1),
                  ),
                  child: const SizedBox.square(dimension: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
