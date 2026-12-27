import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/sync/sync_service.dart';
import '../../core/widgets/relic_confirm.dart';
import '../akun/auth_repository.dart';
import '../cari/task_search.dart';

/// Selalu bertanya dulu, dengan peringatan kalau ada perubahan yang akan hilang
/// (layar 20-3). Data akun dihapus dari perangkat sebelum keluar.
Future<void> signOut(BuildContext context, WidgetRef ref) async {
  final auth = ref.read(authRepositoryProvider);
  final searches = ref.read(recentSearchesProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);
  final sync = await _openService(ref);
  final pending = await sync?.pendingBeforeSignOut() ?? 0;
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final sure = pending > 0
      ? await showRelicConfirm(
          context,
          icon: Icons.cloud_off,
          title: l10n.unsentTitle(pending),
          note: l10n.unsentBody,
          confirmLabel: l10n.signOutDiscard,
        )
      : await showRelicConfirm(
          context,
          icon: Icons.logout,
          title: l10n.signOutTitle,
          note: l10n.signOutBody,
          confirmLabel: l10n.signOut,
        );
  if (!sure) return;
  await sync?.clear();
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
