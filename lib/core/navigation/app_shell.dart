import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/easter_egg/egg_anchor.dart';
import '../../features/petunjuk/hint.dart';
import '../../features/petunjuk/hint_anchor.dart';
import '../device/wide_layout.dart';
import '../l10n/app_localizations.dart';
import '../sync/sync_service.dart';
import '../theme/relic_colors.dart';
import '../widgets/loading/loading_gate.dart';
import '../widgets/loading/loading_screen.dart';
import '../widgets/loading/page_progress.dart'
    if (dart.library.js_interop) '../widgets/loading/page_progress_web.dart';
import 'add_button.dart';
import 'side_menu.dart';

/// Kerangka yang selalu tampil: isi tab, menu bawah, dan tombol tambah.
///
/// Tertutup loading layar penuh sampai data akunnya siap: databasenya sudah
/// terbuka, dan di perangkat baru, unduhan pertamanya selesai.
/// Kalau terlalu lama, penutupnya hilang dan setiap tab menampilkan panel
/// gagalnya sendiri, sehingga Karakter dan tombol Keluar tetap bisa dibuka.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.relic;

    final tabs = appTabs(l10n);
    final wide = wideLayout(context); // Menunya ada di RelicPage.

    Widget item(int index) => Expanded(
      child: _TabItem(
        icon: tabs[index].icon,
        label: tabs[index].label,
        selected: shell.currentIndex == index,
        onTap: () =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
      ),
    );

    final state = ref.watch(syncStateProvider);
    final sync = switch (state) {
      AsyncData(:final value) => value,
      _ => null,
    };

    final page = Scaffold(
      body: shell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: wide
          ? null
          : HintAnchor(
              Hint.habit,
              enabled: shell.currentIndex == 2,
              child: _AddButton(
                tooltip: shell.currentIndex == 2
                    ? l10n.addHabit
                    : l10n.addButton,
                onPressed: () => openAdd(context, ref, tab: shell.currentIndex),
              ),
            ),
      bottomNavigationBar: wide
          ? null
          : EggAnchor(
              EggSpot.menuTop,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.panel,
                  border: Border(top: BorderSide(color: c.gold, width: 1.2)),
                ),
                child: Container(
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: c.goldPale, width: 0.8),
                    ),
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
            ),
    );

    // Di web, melanjutkan loading dari web/index.html.
    final continued = kIsWeb && (ref.read(sessionProvider)?.restored ?? false);

    return LoadingGate(
      // Kalau databasenya gagal dibuka, halamannya yang menampilkan panel gagal.
      ready: (sync?.loaded ?? false) || state is AsyncError,
      immediately: continued,
      progress: sync?.progress,
      builder: (context, phase, _) {
        final covered =
            phase == LoadingPhase.waiting || phase == LoadingPhase.loading;
        return Stack(
          children: [
            ExcludeSemantics(
              excluding: covered,
              child: LoadingCovered(covered: covered, child: page),
            ),
            Positioned.fill(
              child: LoadingCover(
                visible: covered,
                showLogo: phase == LoadingPhase.loading,
                progress: sync?.progress,
                start: continued ? pageLoadingProgress : 0,
              ),
            ),
          ],
        );
      },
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
