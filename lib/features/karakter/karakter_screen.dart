import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/relic_colors.dart';
import '../akun/auth_repository.dart';

/// Sementara hanya berisi akun dan tombol Keluar. Isi lengkapnya di tahap 9.
class KarakterScreen extends ConsumerWidget {
  const KarakterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final auth = ref.watch(authRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabCharacter)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                auth.characterName ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: c.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                auth.email ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _signOut(context, ref),
                icon: const Icon(Icons.logout),
                label: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ),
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
