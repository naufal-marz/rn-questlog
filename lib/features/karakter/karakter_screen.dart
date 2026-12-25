import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/relic_colors.dart';
import '../../core/widgets/relic_button.dart';
import '../../core/widgets/relic_page.dart';
import '../../core/widgets/relic_panel.dart';
import '../../core/widgets/sync_status_line.dart';
import '../akun/auth_repository.dart';
import '../cari/task_search.dart';

/// Sementara hanya berisi akun dan tombol Keluar. Isi lengkapnya di tahap 9.
class KarakterScreen extends ConsumerWidget {
  const KarakterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final auth = ref.watch(authRepositoryProvider);
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    // Di web dan saat offline, RelicPage sudah menampilkan statusnya di atas.
    final showStatus = !kIsWeb && !(sync?.offline ?? false);

    return RelicPage(
      tab: 3,
      title: l10n.tabCharacter,
      slivers: [
        SliverToBoxAdapter(
          child: RelicPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RelicSectionTitle(l10n.accountTitle),
                const SizedBox(height: 16),
                Text(
                  auth.characterName ?? '',
                  style: TextStyle(
                    color: c.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  auth.email ?? '',
                  style: TextStyle(color: c.textSecondary),
                ),
                if (showStatus) ...[
                  const SizedBox(height: 16),
                  SyncStatusLine(state: sync),
                ],
                const SizedBox(height: 16),
                RelicButton(
                  label: l10n.categoriesTitle,
                  icon: Icons.label_outline,
                  primary: false,
                  onPressed: () => context.push('/kategori'),
                ),
                const SizedBox(height: 4),
                RelicButton(
                  label: l10n.signOut,
                  icon: Icons.logout,
                  primary: false,
                  onPressed: () => _signOut(context, ref),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Memperingatkan dulu kalau ada perubahan yang akan hilang, lalu menghapus
  /// data akun dari perangkat sebelum keluar.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authRepositoryProvider);
    final sync = await _openService(ref);
    if (sync != null) {
      final pending = await sync.pendingBeforeSignOut();
      if (pending > 0) {
        if (!context.mounted) return;
        final discard = await showDialog<bool>(
          context: context,
          builder: (context) => _PendingDialog(count: pending),
        );
        if (discard != true) return;
      }
      await sync.clear();
    }
    ref.read(recentSearchesProvider.notifier).clear();
    // Urungkan milik akun ini tidak berlaku lagi setelah keluar.
    if (context.mounted) ScaffoldMessenger.of(context).clearSnackBars();
    await auth.signOut();
  }

  /// `null` kalau database gagal dibuka. Pengguna harus tetap bisa keluar.
  Future<SyncService?> _openService(WidgetRef ref) async {
    try {
      return await ref.read(syncServiceProvider.future);
    } on Object {
      return null;
    }
  }
}

class _PendingDialog extends StatelessWidget {
  const _PendingDialog({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.signOutPendingTitle),
      content: Text(l10n.signOutPendingBody(count)),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: context.relic.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.signOutDiscard),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
