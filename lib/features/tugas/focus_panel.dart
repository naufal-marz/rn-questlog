import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_frame.dart';
import 'task_row.dart';
import 'today_board.dart';

/// Panel paling menonjol di Hari Ini, dengan hitungan yang sudah selesai.
class FocusPanel extends StatelessWidget {
  const FocusPanel({
    super.key,
    required this.rows,
    required this.onPick,
    this.minHeight = 0,
  });

  final List<BoardRow> rows;
  final VoidCallback onPick;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final done = rows.where((row) => !row.leaving && row.task.isDone).length;

    return RelicFrame(
      minHeight: minHeight,
      title: l10n.focusTitle,
      count: rows.staying == 0 ? null : '$done / ${rows.staying}',
      child: rows.isEmpty
          ? _Empty(onPick: onPick)
          : Column(
              children: [
                for (var i = 0; i < rows.length; i++)
                  BoardRowTile(rows, i, look: TaskLook.focus),
              ],
            ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.focusEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.textSecondary, fontSize: 15),
          ),
          TextButton(onPressed: onPick, child: Text(l10n.pickFocus)),
        ],
      ),
    );
  }
}
