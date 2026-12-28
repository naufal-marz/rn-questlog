import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const _duration = Duration(milliseconds: 300);

/// Lama menunggu isi sebuah alamat sebelum dianggap tidak ada, supaya data
/// yang baru tersinkron sempat terbaca.
const unknownPageWait = Duration(seconds: 4);

/// Jarak geser dalam dp, sama dengan animasi perkenalan.
const _distance = 36.0;

Duration _durationOf(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : _duration;

/// Dari mana sebuah halaman masuk.
enum PageEntrance {
  right(Offset(_distance, 0)),
  bottom(Offset(0, _distance));

  const PageEntrance(this.offset);

  final Offset offset;
}

/// Halaman yang memudar masuk sambil bergeser, pelan di awal dan akhir. Saat
/// kembali, geraknya dibalik.
Page<void> motionPage(
  BuildContext context,
  GoRouterState state,
  Widget child, {
  required PageEntrance entrance,
}) => _MotionPage(
  key: state.pageKey,
  name: state.name ?? state.path,
  duration: _durationOf(context),
  entrance: entrance,
  child: child,
);

class _MotionPage extends Page<void> {
  const _MotionPage({
    required super.key,
    required super.name,
    required this.duration,
    required this.entrance,
    required this.child,
  });

  final Duration duration;
  final PageEntrance entrance;
  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => _MotionRoute(this);
}

class _MotionRoute extends PageRoute<void> {
  _MotionRoute(_MotionPage page) : super(settings: page);

  _MotionPage get _page => settings as _MotionPage;

  /// Halaman lama bergeser ke arah yang sama dengan halaman baru di atasnya.
  var _pushedBy = Offset.zero;

  @override
  void didChangeNext(Route<dynamic>? nextRoute) {
    if (nextRoute is _MotionRoute) {
      _pushedBy = -nextRoute._page.entrance.offset;
    }
    super.didChangeNext(nextRoute);
  }

  @override
  Duration get transitionDuration => _page.duration;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _page.child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => AnimatedBuilder(
    animation: Listenable.merge([animation, secondaryAnimation]),
    builder: (_, child) {
      final shown = Curves.easeInOut.transform(animation.value);
      final covered = Curves.easeInOut.transform(secondaryAnimation.value);
      return Opacity(
        opacity: shown,
        child: PageMotion(
          offset: _page.entrance.offset * (1 - shown) + _pushedBy * covered,
          child: child!,
        ),
      );
    },
    child: child,
  );
}

/// Seberapa jauh isi halaman sedang bergeser. Dibaca oleh [MovingPart].
class PageMotion extends InheritedWidget {
  const PageMotion({super.key, required this.offset, required super.child});

  final Offset offset;

  static Offset of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PageMotion>()?.offset ??
      Offset.zero;

  @override
  bool updateShouldNotify(PageMotion old) => old.offset != offset;
}

/// Bagian halaman yang ikut bergeser saat berpindah. Latar dan gambar header
/// tidak dibungkus ini, supaya tidak ada celah di tepi layar.
class MovingPart extends StatelessWidget {
  const MovingPart({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: _TabMotion.of(context) + PageMotion.of(context),
    child: child,
  );
}

/// Geseran tab. Terpisah dari [PageMotion], karena tab berada di dalam halaman
/// dan keduanya bisa bergerak bersamaan.
class _TabMotion extends InheritedWidget {
  const _TabMotion({required this.offset, required super.child});

  final Offset offset;

  static Offset of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TabMotion>()?.offset ??
      Offset.zero;

  @override
  bool updateShouldNotify(_TabMotion old) => old.offset != offset;
}

/// Menampilkan satu tab. Saat berpindah, isi lama dan baru bergeser searah
/// letak tabnya sambil memudar. Tab lain tetap tersimpan, jadi posisi gulirnya
/// tidak hilang.
class SlidingTabs extends StatefulWidget {
  const SlidingTabs({super.key, required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  State<SlidingTabs> createState() => _SlidingTabsState();
}

/// Satu tab yang sedang terlihat, dan tujuannya.
class _Layer {
  _Layer(this.index, {double opacity = 1, double dx = 0})
    : _opacity = Tween(begin: opacity, end: 1),
      _dx = Tween(begin: dx, end: 0);

  final int index;
  final Tween<double> _opacity;
  final Tween<double> _dx;

  double opacity(double t) => _opacity.transform(t);
  double dx(double t) => _dx.transform(t);

  /// Melanjutkan dari keadaan sekarang, supaya tidak ada lompatan saat tab
  /// diketuk berturut-turut.
  void moveOn(double t, {double? opacity, required double dx}) {
    _opacity
      ..begin = this.opacity(t)
      ..end = opacity ?? _opacity.end;
    _dx
      ..begin = this.dx(t)
      ..end = dx;
  }
}

class _SlidingTabsState extends State<SlidingTabs>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(vsync: this, value: 1)
    ..addStatusListener((status) {
      if (status.isCompleted) setState(_settle);
    });

  /// Dari yang paling bawah. Tab yang dituju ada di sini juga.
  late var _layers = [_Layer(widget.index)];

  double get _t => Curves.easeInOut.transform(_move.value);

  void _settle() => _layers = [_Layer(widget.index)];

  @override
  void didUpdateWidget(SlidingTabs old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    final duration = _durationOf(context);
    if (duration == Duration.zero) {
      _move.value = 1;
      _settle();
      return;
    }

    final t = _t;
    final target = widget.index;
    // Kembali ke tab yang masih terlihat: tab di atasnya memudar pergi.
    final at = _layers.indexWhere((layer) => layer.index == target);
    for (final (i, layer) in _layers.indexed) {
      layer.moveOn(
        t,
        opacity: at >= 0 && i > at ? 0 : null,
        dx: (layer.index - target).sign * _distance,
      );
    }
    if (at < 0) {
      _layers.add(
        _Layer(target, opacity: 0, dx: (target - old.index).sign * _distance),
      );
    }
    _move
      ..duration = duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = {for (final layer in _layers) layer.index: layer};
    final order = [
      for (var i = 0; i < widget.children.length; i++)
        if (!visible.containsKey(i)) i,
      ...visible.keys,
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final i in order)
          Offstage(
            key: ValueKey(i),
            offstage: !visible.containsKey(i),
            child: TickerMode(
              enabled: i == widget.index,
              child: ExcludeSemantics(
                excluding: i != widget.index,
                child: IgnorePointer(
                  ignoring: i != widget.index,
                  child: AnimatedBuilder(
                    animation: _move,
                    builder: (_, child) => Opacity(
                      opacity: visible[i]?.opacity(_t) ?? 1,
                      child: _TabMotion(
                        offset: Offset(visible[i]?.dx(_t) ?? 0, 0),
                        child: child!,
                      ),
                    ),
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
