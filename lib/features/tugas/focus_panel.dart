import 'dart:math' as math;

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
          ? _Empty(onPick: onPick, height: minHeight)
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
  const _Empty({required this.onPick, required this.height});

  final VoidCallback onPick;

  /// Tinggi panelnya di komputer. 0 di HP, yang isinya tetap di atas.
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
    if (height == 0) {
      return Padding(padding: const EdgeInsets.only(top: 10), child: content);
    }
    // Bingkainya berjarak 19 di atas dan 5 di bawah, dan isinya mulai 18 di
    // bawah garis atas dan selesai 8 di atas garis bawah. Tambahan 10 di bawah
    // membuat ruangnya sama di kedua sisi.
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: math.max(0, height - 60)),
        child: Center(heightFactor: 1, child: content),
      ),
    );
  }
}
