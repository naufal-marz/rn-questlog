import 'package:flutter/material.dart';

/// Lama melipat dan membuka satu bagian.
const foldTime = Duration(milliseconds: 300);

/// Melipat [child] sampai hilang saat [visible] menjadi `false`, dan
/// membukanya lagi saat `true`. Isi di bawahnya ikut bergeser dengan halus.
class Fold extends StatefulWidget {
  const Fold({
    super.key,
    required this.visible,
    this.appear = false,
    required this.child,
  });

  final bool visible;

  /// Membuka dari terlipat saat pertama kali tampil.
  final bool appear;

  final Widget child;

  @override
  State<Fold> createState() => _FoldState();
}

class _FoldState extends State<Fold> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: foldTime,
    value: widget.visible && !widget.appear ? 1 : 0,
  )..addStatusListener(_onStatus);
  late final _size = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );
  var _started = false;

  /// Isi yang sudah terlipat habis tidak perlu dibuat lagi.
  void _onStatus(AnimationStatus status) {
    if (status.isDismissed) setState(() {});
  }

  void _run() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = widget.visible ? 1 : 0;
    } else if (widget.visible) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.visible && widget.appear) _run();
  }

  @override
  void didUpdateWidget(Fold old) {
    super.didUpdateWidget(old);
    if (old.visible != widget.visible) _run();
  }

  @override
  void dispose() {
    _size.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible && _controller.isDismissed) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      ignoring: !widget.visible,
      child: SizeTransition(
        sizeFactor: _size,
        alignment: Alignment.topCenter,
        child: FadeTransition(opacity: _size, child: widget.child),
      ),
    );
  }
}
