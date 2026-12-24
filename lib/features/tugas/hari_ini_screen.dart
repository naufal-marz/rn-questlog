import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/change_timer.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/relic_colors.dart';
import 'task.dart';
import 'task_dialog.dart';
import 'task_repository.dart';

/// Layar sederhana untuk menguji sinkronisasi: menampilkan semua tugas akun.
/// Tampilan lengkapnya (wireframe 04) dibuat di tahap 8.
class HariIniScreen extends ConsumerStatefulWidget {
  const HariIniScreen({super.key});

  @override
  ConsumerState<HariIniScreen> createState() => _HariIniScreenState();
}

class _HariIniScreenState extends ConsumerState<HariIniScreen> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    var ok = false;
    try {
      final sync = await ref.read(syncServiceProvider.future);
      ok = await sync.refresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
    if (ok || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).refreshOffline)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(tasksProvider);
    ref.listen(tasksProvider, (_, next) {
      if (next is AsyncData) ChangeTimer.stopAfterFrame();
    });
    // Hanya nilai yang sudah pasti milik sesi ini, bukan sisa sesi sebelumnya.
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final loaded = sync?.loaded ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabToday),
        actions: [
          // Di web tidak ada gerakan tarik ke bawah.
          if (kIsWeb)
            IconButton(
              tooltip: l10n.refresh,
              onPressed: _refreshing ? null : _refresh,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: Column(
        children: [
          _SyncStatusLine(state: sync, refreshing: _refreshing),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: switch (tasks) {
                AsyncData(:final value) when value.isNotEmpty => _TaskList(
                  value,
                ),
                AsyncData() => _Message(
                  loaded ? l10n.noTasks : l10n.loadingTasks,
                ),
                AsyncError() => _Message(l10n.loadFailed),
                _ => _Message(l10n.loadingTasks),
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris kecil: "Semua tersimpan", "Menyinkronkan...", atau "Offline, ...".
class _SyncStatusLine extends StatelessWidget {
  const _SyncStatusLine({required this.state, required this.refreshing});

  final SyncState? state;
  final bool refreshing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final state = this.state;

    final (icon, text) = switch (state) {
      _ when refreshing => (Icons.sync, l10n.syncing),
      null => (Icons.sync, l10n.syncing),
      SyncState(online: false, pending: 0) => (Icons.cloud_off, l10n.offline),
      SyncState(online: false, :final pending) => (
        Icons.cloud_off,
        l10n.offlinePending(pending),
      ),
      SyncState(pending: 0) => (Icons.cloud_done_outlined, l10n.syncSaved),
      _ => (Icons.sync, l10n.syncing),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pesan di tengah layar. Tetap bisa ditarik untuk memuat ulang.
class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.relic.textSecondary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList(this.tasks);

  final List<Task> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;

    Future<void> change(
      Future<void> Function(TaskRepository repository) action,
    ) async {
      ChangeTimer.start();
      await action(await ref.read(taskRepositoryProvider.future));
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      // Ruang kosong supaya tugas terakhir tidak tertutup tombol tambah.
      padding: const EdgeInsets.only(bottom: 48),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return ListTile(
          key: ValueKey(task.id),
          leading: Checkbox(
            value: task.isDone,
            semanticLabel: task.title,
            onChanged: (done) => change((r) => r.setDone(task.id, done: done!)),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              color: task.isDone ? c.textSecondary : c.text,
              decoration: task.isDone ? TextDecoration.lineThrough : null,
            ),
          ),
          onTap: () => showRenameTaskDialog(context, ref, task),
          trailing: IconButton(
            tooltip: l10n.deleteTask,
            color: c.textSecondary,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => change((r) => r.delete(task.id)),
          ),
        );
      },
    );
  }
}
