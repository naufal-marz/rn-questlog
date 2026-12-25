import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../sync/sync_service.dart';
import '../theme/relic_colors.dart';

/// Baris kecil: "Semua tersimpan", "Menyinkronkan...", atau "Offline, ...".
class SyncStatusLine extends StatelessWidget {
  const SyncStatusLine({
    super.key,
    required this.state,
    this.refreshing = false,
    this.onRefresh,
  });

  final SyncState? state;
  final bool refreshing;

  /// Kalau diisi, ada tombol muat ulang di sebelah kanan.
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final (icon, text) = switch (state) {
      _ when refreshing => (Icons.sync, l10n.syncing),
      null => (Icons.sync, l10n.syncing),
      SyncState(offline: true, pending: 0) => (Icons.cloud_off, l10n.offline),
      SyncState(offline: true, :final pending) => (
        Icons.cloud_off,
        l10n.offlinePending(pending),
      ),
      SyncState(online: true, pending: 0) => (
        Icons.cloud_done_outlined,
        l10n.syncSaved,
      ),
      _ => (Icons.sync, l10n.syncing),
    };

    return Row(
      children: [
        Icon(icon, size: 16, color: c.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: c.textSecondary, fontSize: 13),
          ),
        ),
        if (onRefresh != null)
          IconButton(
            tooltip: l10n.refresh,
            onPressed: refreshing ? null : onRefresh,
            icon: const Icon(Icons.refresh),
          ),
      ],
    );
  }
}
