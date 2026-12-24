import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/tugas/task_dialog.dart';
import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';

/// Kerangka yang selalu tampil: isi tab, menu bawah, dan tombol tambah.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;

    final tabs = [
      (Icons.wb_sunny_outlined, l10n.tabToday),
      (Icons.calendar_today_outlined, l10n.tabWeekly),
      (Icons.autorenew, l10n.tabHabit),
      (Icons.person_outline, l10n.tabCharacter),
    ];

    Widget item(int index) => Expanded(
      child: _TabItem(
        icon: tabs[index].$1,
        label: tabs[index].$2,
        selected: shell.currentIndex == index,
        onTap: () =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
      ),
    );

    return Scaffold(
      body: shell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.addButton,
        onPressed: () => shell.currentIndex == 0
            ? showAddTaskDialog(context, ref)
            : (ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.comingSoon)))),
        child: const Icon(Icons.add, size: 30),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: c.panel,
          border: Border(top: BorderSide(color: c.gold)),
        ),
        child: SafeArea(
          top: false,
          // Tinggi mengikuti isi, supaya huruf besar tidak terpotong.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Row(
              children: [
                item(0),
                item(1),
                const SizedBox(width: 72), // tempat tombol tambah
                item(2),
                item(3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final color = selected ? c.accent : c.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Penanda tab aktif: garis menyala.
            Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: selected ? c.accent : Colors.transparent,
                boxShadow: selected
                    ? [BoxShadow(color: c.glow, blurRadius: 4, spreadRadius: 2)]
                    : null,
              ),
            ),
            const SizedBox(height: 8),
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
