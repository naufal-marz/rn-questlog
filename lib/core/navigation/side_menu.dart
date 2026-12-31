import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/akun/auth_repository.dart';
import '../../features/easter_egg/egg_anchor.dart';
import '../../features/karakter/xp_repository.dart';
import '../../features/kategori/class_badge.dart';
import '../../features/petunjuk/hint.dart';
import '../../features/petunjuk/hint_anchor.dart';
import '../device/wide_layout.dart';
import '../l10n/app_localizations.dart';
import '../sync/sync_service.dart';
import '../theme/relic_colors.dart';
import '../widgets/relic_badge.dart';
import '../widgets/relic_button.dart';
import '../widgets/relic_sheet.dart';
import '../widgets/relic_shapes.dart';
import 'add_button.dart';

/// Nama dan alamat keempat tab, dipakai menu bawah dan menu samping.
List<({IconData icon, String label, String path})> appTabs(
  AppLocalizations l10n,
) => [
  (icon: Icons.wb_sunny_outlined, label: l10n.tabToday, path: '/hari-ini'),
  (icon: Icons.calendar_today_outlined, label: l10n.tabWeekly, path: '/weekly'),
  (icon: Icons.autorenew, label: l10n.tabHabit, path: '/habit'),
  (icon: Icons.person_outline, label: l10n.tabCharacter, path: '/karakter'),
];

/// Menu kiri di tampilan komputer. Bisa diperkecil menjadi ikon saja.
class SideMenu extends ConsumerWidget {
  const SideMenu({
    super.key,
    required this.tab,
    required this.refreshing,
    required this.onRefresh,
  });

  /// Tab yang menyala.
  final int tab;
  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final small = ref.watch(sideMenuSmallProvider);
    void add() => openAdd(context, ref, tab: tab);
    final addLabel = tab == 2 ? l10n.addHabit : l10n.addTask;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Stack(
        children: [
          Positioned.fill(
            // Tombol di tepinya menonjol keluar.
            right: 13,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.panel,
                border: Border(right: BorderSide(color: c.gold, width: 1.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 56, 0, 14),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: small ? 12 : 14,
                      ),
                      child: HintAnchor(
                        Hint.habit,
                        enabled: tab == 2,
                        child: small
                            ? RelicSquareButton(
                                icon: Icons.add,
                                tooltip: addLabel,
                                onPressed: add,
                              )
                            : RelicButton(
                                label: addLabel,
                                icon: Icons.add,
                                onPressed: add,
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          for (final (i, item) in appTabs(l10n).indexed)
                            _Item(
                              icon: item.icon,
                              label: item.label,
                              selected: i == tab,
                              small: small,
                              onTap: () {
                                closeSidePanel();
                                context.go(item.path);
                              },
                            ),
                        ],
                      ),
                    ),
                    if (small)
                      _Account(
                        small: small,
                        refreshing: refreshing,
                        onRefresh: onRefresh,
                      )
                    else
                      EggAnchor(
                        EggSpot.account,
                        child: _Account(
                          small: small,
                          refreshing: refreshing,
                          onRefresh: onRefresh,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 22,
            right: 0,
            child: _Toggle(
              small: small,
              onTap: ref.read(sideMenuSmallProvider.notifier).toggle,
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.selected,
    required this.small,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool small;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final color = selected
        ? Color.lerp(c.accent, c.text, 0.25)!
        : c.textSecondary;
    final item = Padding(
      padding: const EdgeInsets.fromLTRB(14, 3, 14, 3),
      child: Material(
        color: selected ? c.glow : c.panel,
        shape: cutCorners(9, color: selected ? c.accentSoft : null, width: 1.2),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              mainAxisAlignment: small
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (!small) const SizedBox(width: 14),
                Icon(icon, size: 21, color: color, semanticLabel: label),
                if (!small) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontSize: 15,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: small ? Tooltip(message: label, child: item) : item,
    );
  }
}

/// Nama karakter, status sinkron, dan tombol muat ulang di kiri bawah.
class _Account extends ConsumerWidget {
  const _Account({
    required this.small,
    required this.refreshing,
    required this.onRefresh,
  });

  final bool small;
  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;
    final sync = switch (ref.watch(syncStateProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final (icon, status) = switch (sync) {
      _ when refreshing => (Icons.sync, l10n.syncing),
      SyncState(offline: true, pending: 0) => (Icons.cloud_off, l10n.offline),
      SyncState(offline: true, :final pending) => (
        Icons.cloud_off,
        l10n.offlinePending(pending),
      ),
      SyncState(online: true, pending: 0) => (Icons.check, l10n.syncSaved),
      _ => (Icons.sync, l10n.syncing),
    };
    final refresh = IconButton(
      tooltip: small ? '${l10n.refresh} ($status)' : l10n.refresh,
      onPressed: refreshing ? null : onRefresh,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(34),
        fixedSize: const Size.square(34),
        padding: EdgeInsets.zero,
        foregroundColor: c.accent,
        shape: cutCorners(9),
        side: BorderSide(color: c.gold, width: 1.1),
      ),
      icon: Icon(small ? icon : Icons.refresh, size: 18),
    );
    if (small) return refresh;

    final profile = ref.watch(profileProvider).value;
    final name = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : ref.watch(authRepositoryProvider).characterName ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: c.background,
          shape: cutCorners(11, color: c.gold, width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 7, 10),
          child: Row(
            children: [
              RelicBadge.symbol(ClassSymbol(profile?.questClass, size: 16)),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty)
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(icon, size: 13, color: c.accent),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            status,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 11.5,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              refresh,
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol segi delapan di tepi menu.
class _Toggle extends StatelessWidget {
  const _Toggle({required this.small, required this.onTap});

  final bool small;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final l10n = AppLocalizations.of(context);
    return Tooltip(
      message: small ? l10n.expandMenu : l10n.collapseMenu,
      child: Material(
        color: c.panel,
        shape: cutCorners(8, color: c.gold, width: 1.3),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 26,
            child: Icon(
              small ? Icons.chevron_right : Icons.chevron_left,
              size: 18,
              color: c.accent,
            ),
          ),
        ),
      ),
    );
  }
}
