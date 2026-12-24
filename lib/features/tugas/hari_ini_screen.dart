import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_checkbox.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/relic_progress_line.dart';
import 'task.dart';
import 'task_repository.dart';
import 'task_sheet.dart';

/// Untuk sementara menampilkan semua tugas akun dalam satu panel. Susunan
/// lengkapnya (layar 04) dibuat di langkah 8.3.
class HariIniScreen extends ConsumerWidget {
  const HariIniScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(tasksProvider);
    ref.listen(tasksProvider, (_, next) {
      if (next is AsyncData) ChangeTimer.stopAfterFrame();
    });
    final loaded = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value.loaded,
      _ => false,
    };

    return RelicPage(
      title: l10n.tabToday,
      subtitle: DateFormat(
        'EEEE, d MMMM',
        l10n.localeName,
      ).format(DateTime.now()),
      slivers: switch (tasks) {
        AsyncData(:final value) when value.isNotEmpty => [_TaskList(value)],
        AsyncData() => [_Message(loaded ? l10n.noTasks : l10n.loadingTasks)],
        AsyncError() => [_Message(l10n.loadFailed)],
        _ => [_Message(l10n.loadingTasks)],
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: RelicPanel(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.relic.textSecondary, fontSize: 16),
        ),
      ),
    );
  }
}

/// Satu panel berisi semua tugas. Hanya baris yang terlihat yang dibuat, jadi
/// daftar panjang tetap ringan.
class _TaskList extends ConsumerWidget {
  const _TaskList(this.tasks);

  final List<Task> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final done = tasks.where((task) => task.isDone).length;

    Future<void> change(
      Future<void> Function(TaskRepository repository) action,
    ) async {
      ChangeTimer.start();
      await action(await ref.read(taskRepositoryProvider.future));
    }

    return RelicPanelSliver(
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  RelicSectionTitle(
                    l10n.tasksTitle,
                    info: l10n.tasksDone(done, tasks.length),
                  ),
                  const SizedBox(height: 8),
                  RelicProgressLine(value: done / tasks.length),
                ],
              ),
            ),
          ),
          SliverList.separated(
            itemCount: tasks.length,
            separatorBuilder: (_, _) =>
                Divider(height: 1, indent: 42, color: c.divider),
            itemBuilder: (context, index) {
              final task = tasks[index];
              return Row(
                key: ValueKey(task.id),
                children: [
                  Transform.translate(
                    offset: const Offset(-10, 0),
                    child: RelicCheckbox(
                      value: task.isDone,
                      label: task.title,
                      onChanged: (done) =>
                          change((r) => r.setDone(task.id, done: done)),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => showRenameTaskSheet(context, ref, task),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          task.title,
                          style: TextStyle(
                            color: task.isDone ? c.textSecondary : c.text,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            decoration: task.isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.deleteTask,
                    color: c.textSecondary,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => change((r) => r.delete(task.id)),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
