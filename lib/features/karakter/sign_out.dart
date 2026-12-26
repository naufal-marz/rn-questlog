import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_service.dart';
import '../../core/widgets/relic_confirm.dart';
import '../akun/auth_repository.dart';
import '../cari/task_search.dart';

/// Memperingatkan dulu kalau ada perubahan yang akan hilang (layar 20-3), lalu
/// menghapus data akun dari perangkat sebelum keluar.
Future<void> signOut(BuildContext context, WidgetRef ref) async {
  final auth = ref.read(authRepositoryProvider);
  final searches = ref.read(recentSearchesProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);
  final sync = await _openService(ref);
  if (sync != null) {
    final pending = await sync.pendingBeforeSignOut();
    if (pending > 0) {
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context);
      final discard = await showRelicConfirm(
        context,
        icon: Icons.cloud_off,
        title: l10n.unsentTitle(pending),
        note: l10n.unsentBody,
        confirmLabel: l10n.signOutDiscard,
      );
      if (!discard) return;
    }
    await sync.clear();
  }
  searches.clear();
  // Urungkan milik akun ini tidak berlaku lagi setelah keluar.
  messenger.clearSnackBars();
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
