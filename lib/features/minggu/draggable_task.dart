import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_shapes.dart';
import '../petunjuk/hint.dart';
import '../questline/questline_icons.dart';
import '../tugas/task.dart';

/// Tugas yang bisa ditarik dengan mouse ke [TaskDropArea].
class DraggableTask extends StatelessWidget {
  const DraggableTask({super.key, required this.task, required this.child});

  final Task task;
  final Widget child;

  @override
  Widget build(BuildContext context) => Draggable<Task>(
    data: task,
    maxSimultaneousDrags: task.isOpen ? 1 : 0,
    // Sudah pernah menarik, jadi petunjuknya tidak perlu lagi.
    onDragStarted: () => unawaited(
      markHint(
        ProviderScope.containerOf(
          context,
          listen: false,
        ).read(hintRepositoryProvider.future),
        Hint.dragDrop,
      ),
    ),
    dragAnchorStrategy: pointerDragAnchorStrategy,
    feedback: DraggedTask(task.title, colors: context.relic),
    childWhenDragging: Opacity(opacity: 0.35, child: child),
    child: MouseRegion(
      cursor: task.isOpen ? SystemMouseCursors.grab : MouseCursor.defer,
      child: child,
    ),
  );
}

/// Yang mengikuti mouse atau jari. Digambar di luar halaman, jadi warnanya
/// dibawa.
class DraggedTask extends StatelessWidget {
  const DraggedTask(
    this.title, {
    super.key,
    required this.colors,
    this.offset = const Offset(-24, -18),
  });

  final String title;
  final RelicColors colors;

  /// Letaknya dari titik sentuh.
  final Offset offset;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: offset,
    child: Material(
      color: colors.accent,
      shape: cutCorners(8, color: colors.gold, width: 1.3),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colors.panel,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

/// Tempat menaruh tugas. [builder] diberi tahu saat ada tugas di atasnya.
class TaskDropArea extends StatelessWidget {
  const TaskDropArea({
    super.key,
    required this.accepts,
    required this.onDrop,
    required this.builder,
  });

  final bool Function(Task task) accepts;
  final ValueChanged<Task> onDrop;
  final Widget Function(BuildContext context, bool over) builder;

  @override
  Widget build(BuildContext context) => DragTarget<Task>(
    onWillAcceptWithDetails: (details) => accepts(details.data),
    onAcceptWithDetails: (details) => onDrop(details.data),
    builder: (context, candidates, _) =>
        builder(context, candidates.isNotEmpty),
  );
}

/// Tugas tanpa hari sebagai kotak kecil yang bisa ditarik.
class DraggableChips extends StatefulWidget {
  const DraggableChips(
    this.tasks, {
    super.key,
    required this.onTap,
    this.selected,
    this.showQuest = false,
  });

  /// Menampilkan ikon questline-nya.
  final bool showQuest;

  final List<Task> tasks;
  final ValueChanged<Task> onTap;

  /// ID tugas yang sedang dipilih.
  final String? selected;

  @override
  State<DraggableChips> createState() => _DraggableChipsState();
}

class _DraggableChipsState extends State<DraggableChips> {
  static const _short = 12;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hidden = widget.tasks.length - _short;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final task in _all ? widget.tasks : widget.tasks.take(_short))
          DraggableTask(
            key: ValueKey(task.id),
            task: task,
            child: DraggableBox(
              task.title,
              selected: task.id == widget.selected,
              handle: true,
              trailing: widget.showQuest && task.questlineName != null
                  ? QuestBadge(
                      task.questlineIcon,
                      name: task.questlineName,
                      size: 22,
                    )
                  : null,
              onTap: () => widget.onTap(task),
            ),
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

/// Kotak bersudut potong berisi nama tugas.
class DraggableBox extends StatelessWidget {
  const DraggableBox(
    this.title, {
    super.key,
    required this.selected,
    required this.onTap,
    this.handle = false,
    this.trailing,
  });

  /// Di kanan namanya, misalnya ikon questline.
  final Widget? trailing;

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final bool handle;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.accent : c.panel,
        shape: cutCorners(
          8,
          color: selected ? c.gold : c.chipBorder,
          width: 1.3,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (handle) ...[
                  Icon(
                    Icons.drag_handle,
                    size: 17,
                    color: selected ? c.panel : c.gold,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? c.panel : c.text,
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (trailing case final trailing?) ...[
                  const SizedBox(width: 8),
                  trailing,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
