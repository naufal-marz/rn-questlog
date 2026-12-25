import 'dart:async';

import 'package:flutter/material.dart';

import '../device/wide_layout.dart';
import '../theme/relic_colors.dart';
import 'relic_header.dart';
import 'relic_panel.dart';
import 'relic_shapes.dart';

/// Membuka lembar bawah. Bisa ditutup dengan digeser turun atau mengetuk
/// bagian yang redup. Isinya naik sendiri saat keyboard terbuka.
///
/// [footer] tetap terlihat di bawah walau isinya digulir. Saat keyboard
/// terbuka, [footer] disembunyikan supaya isinya tidak terlalu sempit.
///
/// Di tampilan komputer, lembarnya menjadi kotak di tengah layar. Kalau [side],
/// menjadi panel di kanan, dan halaman di sebelahnya tetap bisa dipakai. Kalau
/// [covers], panelnya menunggu kolom kanan halaman itu memudar dulu.
Future<T?> showRelicSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  WidgetBuilder? footer,
  bool side = false,
  bool covers = false,
}) {
  final body = Builder(builder: builder);
  final bottom = footer == null ? null : Builder(builder: footer);
  if (!wideLayout(context)) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 560),
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => _RelicSheet(footer: bottom, child: body),
    );
  }
  final box = _RelicBox(footer: bottom, child: body);
  if (side) return _openSidePanel(context, box, covers: covers);
  return showDialog<T>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: box,
      ),
    ),
  );
}

/// Ada panel di kanan, jadi isi halamannya menyempit.
final ValueNotifier<bool> sidePanelOpen = ValueNotifier(false);

_SidePanelRoute<Object?>? _sidePanel;

/// Menutup panel kanan yang sedang terbuka, kalau ada.
void closeSidePanel() {
  final panel = _sidePanel;
  if (panel == null || !panel.isActive) return;
  final navigator = panel.navigator!;
  // Ditutup seperti biasa, supaya ketikan terakhirnya ikut tersimpan.
  if (panel.isCurrent) return navigator.pop();
  navigator.removeRoute(panel);
}

/// Klik di area kosong halaman menutup panel kanan, sama seperti Esc. Pilihan
/// atau popup di atas panel menutup dirinya sendiri dulu.
void closeSidePanelFromOutside() {
  final panel = _sidePanel;
  if (panel != null && panel.isCurrent) panel.navigator!.pop();
}

/// Membungkus seluruh aplikasi. Yang bisa ditekan di dalamnya lebih dulu
/// menangkap kliknya, jadi yang sampai ke sini hanya klik di area kosong.
class SidePanelDismisser extends StatelessWidget {
  const SidePanelDismisser({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: closeSidePanelFromOutside,
    child: child,
  );
}

Future<T?> _openSidePanel<T>(
  BuildContext context,
  Widget child, {
  required bool covers,
}) {
  closeSidePanel();
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator.push(
    _SidePanelRoute<T>(
      covers: covers,
      child: InheritedTheme.captureAll(context, child, to: navigator.context),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
    ),
  );
}

/// Panel yang tidak menutupi halaman di belakangnya.
class _SidePanelRoute<T> extends ModalRoute<T> {
  _SidePanelRoute({
    required this.child,
    required this.duration,
    required this.covers,
  });

  final Widget child;
  final bool covers;
  final Duration duration;

  @override
  Duration get transitionDuration => duration;

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  /// Menekan Esc menutup panelnya.
  @override
  bool get barrierDismissible => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildModalBarrier() => const IgnorePointer(child: SizedBox.expand());

  @override
  void install() {
    super.install();
    _sidePanel = this;
    sidePanelOpen.value = true;
  }

  void _gone() {
    if (_sidePanel != this) return;
    _sidePanel = null;
    sidePanelOpen.value = false;
  }

  @override
  bool didPop(T? result) {
    _gone();
    return super.didPop(result);
  }

  @override
  void dispose() {
    // Halamannya sendiri yang pergi, misalnya setelah Keluar.
    if (_sidePanel == this) scheduleMicrotask(_gone);
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    // Jendelanya dikecilkan: di tampilan HP tidak ada tempat untuk panel.
    if (!wideLayout(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_sidePanel == this) closeSidePanel();
      });
    }
    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          0,
          RelicHeader.heightOf(context) + 6,
          26,
          22,
        ),
        // Area kosong di dalam panel tidak menutupnya.
        child: GestureDetector(
          excludeFromSemantics: true,
          onTap: () {},
          child: SizedBox(width: sidePanelWidth - 32, child: child),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: covers
          ? const Interval(0.4, 1, curve: Curves.easeInOut)
          : Curves.easeInOut,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.03, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}

/// Isi lembar di tampilan komputer: panel bergaris emas di keempat sisinya.
class _RelicBox extends StatelessWidget {
  const _RelicBox({required this.child, this.footer});

  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => RelicPanel(
    padding: EdgeInsets.zero,
    child: Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: child,
            ),
          ),
          if (footer case final footer?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: footer,
            ),
        ],
      ),
    ),
  );
}

class _RelicSheet extends StatelessWidget {
  const _RelicSheet({required this.child, this.footer});

  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.relic;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return CustomPaint(
      painter: _SheetPainter(c.panel, c.gold, c.goldPale),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Isi yang digulir tidak boleh menimpa garis di tepi atas.
                const SizedBox(height: 24),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                    child: child,
                  ),
                ),
                if (footer case final footer? when keyboard == 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(21, 4, 21, 16),
                    child: footer,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  _SheetPainter(this.fill, this.gold, this.pale);

  final Color fill;
  final Color gold;
  final Color pale;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color;

    final edge = Path()
      ..moveTo(0, h)
      ..lineTo(0, 14)
      ..lineTo(14, 0)
      ..lineTo(w - 14, 0)
      ..lineTo(w, 14)
      ..lineTo(w, h);
    canvas
      ..drawPath(edge, Paint()..color = fill)
      ..drawPath(edge, line(gold, 1.6))
      ..drawPath(
        Path()
          ..moveTo(4, 17)
          ..lineTo(16, 5)
          ..lineTo(w - 16, 5)
          ..lineTo(w - 4, 17),
        line(pale, 1),
      )
      // Pegangan untuk menggeser.
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w / 2 - 20, 12, 40, 4),
          const Radius.circular(2),
        ),
        Paint()..color = pale,
      );
    paintScroll(canvas, const Offset(9, 9), gold);
    paintScroll(canvas, Offset(w - 9, 9), gold, flipX: true);
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.fill != fill || old.gold != gold || old.pale != pale;
}
