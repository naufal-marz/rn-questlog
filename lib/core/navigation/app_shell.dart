import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/tugas/quick_add_sheet.dart';
import '../l10n/app_localizations.dart';
import '../theme/relic_colors.dart';
import '../time/dates.dart';

/// Kerangka yang selalu tampil: isi tab, menu bawah, dan tombol tambah.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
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
      floatingActionButton: _AddButton(
        tooltip: l10n.addButton,
        onPressed: () => switch (shell.currentIndex) {
          1 => showQuickAddSheet(context, week: mondayOf(today())),
          // Tambah Habit dibuat di tahap 9.
          2 =>
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.comingSoon))),
          _ => showQuickAddSheet(context),
        },
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: c.panel,
          border: Border(top: BorderSide(color: c.gold, width: 1.2)),
        ),
        child: Container(
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.goldPale, width: 0.8)),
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
      ),
    );
  }
}

/// Tombol tambah di tengah menu bawah: lingkaran aksen dengan cincin emas dan
/// sinar di sekelilingnya.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.glow, shape: BoxShape.circle),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FloatingActionButton(
          tooltip: tooltip,
          onPressed: onPressed,
          elevation: 0,
          focusElevation: 0,
          hoverElevation: 0,
          highlightElevation: 0,
          backgroundColor: c.panel,
          foregroundColor: c.panel,
          shape: CircleBorder(side: BorderSide(color: c.gold, width: 1.4)),
          child: Container(
            width: 47,
            height: 47,
            decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
            child: const Icon(Icons.add, size: 30),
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
            AnimatedOpacity(
              opacity: selected ? 1 : 0,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: CustomPaint(
                size: const Size(56, 8),
                painter: _ActiveMark(c),
              ),
            ),
            const SizedBox(height: 6),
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

/// Penanda tab aktif: garis menyala dengan titik di tengah, tepat di tepi atas
/// menu bawah.
class _ActiveMark extends CustomPainter {
  _ActiveMark(this.colors);

  final RelicColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    const y = -4.0;
    final start = const Offset(2, y);
    final end = Offset(size.width - 2, y);
    Paint line(Color color, double width) => Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    final center = Offset(size.width / 2, y);
    canvas
      ..drawLine(start, end, line(c.glow, 7))
      ..drawLine(start, end, line(c.accent, 2.6))
      ..drawCircle(center, 7, Paint()..color = c.glow)
      ..drawCircle(center, 4.6, Paint()..color = c.accent);
  }

  @override
  bool shouldRepaint(_ActiveMark old) => old.colors != colors;
}
