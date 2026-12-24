import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _duration = Duration(milliseconds: 250);

Duration _durationOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : _duration;

/// Halaman yang memudar masuk di atas halaman lama, pelan di awal dan akhir.
/// Saat kembali, halaman ini yang memudar keluar.
Page<void> fadePage(BuildContext context, GoRouterState state, Widget child) =>
    CustomTransitionPage(
      key: state.pageKey,
      transitionDuration: _durationOf(context),
      reverseTransitionDuration: _durationOf(context),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
        child: child,
      ),
      child: child,
    );

/// Menampilkan satu tab, dan memudarkannya saat berpindah. Tab lain tetap
/// tersimpan, jadi posisi gulirnya tidak hilang.
class FadingTabs extends StatefulWidget {
  const FadingTabs({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<FadingTabs> createState() => _FadingTabsState();
}

class _FadingTabsState extends State<FadingTabs>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this, value: 1)
    ..addStatusListener((status) {
      if (status.isCompleted) setState(() {});
    });
  late final _opacity = _fade.drive(CurveTween(curve: Curves.easeInOut));
  late int _previous = widget.index;

  @override
  void didUpdateWidget(FadingTabs old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    _previous = old.index;
    final duration = _durationOf(context);
    if (duration == Duration.zero) {
      _fade.value = 1;
    } else {
      _fade
        ..duration = duration
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fading = !_fade.isCompleted;
    // Tab yang baru digambar terakhir, supaya memudar di atas tab lama.
    final order = [
      for (var i = 0; i < widget.children.length; i++)
        if (i != widget.index) i,
      widget.index,
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final i in order)
          Offstage(
            key: ValueKey(i),
            offstage: i != widget.index && !(fading && i == _previous),
            child: TickerMode(
              enabled: i == widget.index,
              child: ExcludeSemantics(
                excluding: i != widget.index,
                child: IgnorePointer(
                  ignoring: i != widget.index,
                  child: FadeTransition(
                    opacity: i == widget.index
                        ? _opacity
                        : kAlwaysCompleteAnimation,
                    child: widget.children[i],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
