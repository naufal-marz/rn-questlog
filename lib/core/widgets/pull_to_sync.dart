import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'relic_header.dart';

/// Tarik ke bawah untuk menyinkronkan.
///
/// Satu nilai, [_pull], mengatur posisi isi layar, tinggi header, dan letak
/// penanda sekaligus, sehingga semuanya bergerak bersama. `RefreshIndicator`
/// bawaan Flutter tidak dipakai karena penandanya melayang di atas isi.
class PullToSync extends StatefulWidget {
  const PullToSync({
    super.key,
    required this.onSync,
    required this.offline,
    required this.headerBuilder,
    required this.bodyBuilder,
  });

  /// Jarak tarikan jari sebelum sinkronisasi dimulai saat dilepas.
  static const trigger = 72.0;

  final Future<void> Function() onSync;

  /// Saat offline, layar langsung kembali tanpa menunggu server.
  final bool offline;

  final Widget Function(double pull, bool syncing) headerBuilder;

  /// Isi layar harus memakai [ScrollPhysics] yang diberikan.
  final Widget Function(ScrollPhysics physics) bodyBuilder;

  @override
  State<PullToSync> createState() => _PullToSyncState();
}

class _PullToSyncState extends State<PullToSync>
    with SingleTickerProviderStateMixin {
  /// Berapa piksel layar sedang turun.
  late final _pull = AnimationController.unbounded(vsync: this);
  late final _physics = _PullPhysics(this);

  /// Jarak tarikan jari. Layar turun lebih sedikit dari ini.
  var _drag = 0.0;
  var _syncing = false;

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  /// Makin jauh ditarik makin berat.
  static double _resist(double drag) => 120 * (1 - math.exp(-drag / 120));

  /// Memakai gerakan jari untuk menarik layar. Hasilnya sisa gerakan yang
  /// boleh dipakai untuk menggulir.
  double _consume(double delta, {required bool atTop}) {
    if (_syncing || (_drag == 0 && (delta <= 0 || !atTop))) return delta;
    final next = _drag + delta;
    _drag = math.max(0, next);
    _pull.value = _resist(_drag);
    return math.min(0, next);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollEndNotification &&
        notification.depth == 0 &&
        _drag > 0) {
      final far = _drag >= PullToSync.trigger;
      _drag = 0;
      unawaited(far ? _sync() : _settle(0));
    }
    return false;
  }

  Future<void> _settle(double target) async {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pull.value = target;
      return;
    }
    await _pull
        .animateTo(
          target,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        )
        .orCancel
        .catchError((_) {}, test: (e) => e is TickerCanceled);
  }

  Future<void> _sync() async {
    setState(() => _syncing = true);
    try {
      if (widget.offline) {
        await Future.wait([_settle(0), widget.onSync()]);
        return;
      }
      await _settle(RelicHeader.syncExtent);
      // Minimal 0,6 detik, supaya penandanya tidak berkedip.
      await Future.wait([
        widget.onSync(),
        Future<void>.delayed(const Duration(milliseconds: 600)),
      ]);
    } finally {
      await _settle(0);
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: AnimatedBuilder(
              animation: _pull,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, _pull.value),
                child: child,
              ),
              child: widget.bodyBuilder(_physics),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _pull,
              builder: (_, _) =>
                  widget.headerBuilder(math.max(0, _pull.value), _syncing),
            ),
          ),
        ),
      ],
    );
  }
}

/// Meneruskan gerakan jari di ujung atas ke [_PullToSyncState].
class _PullPhysics extends ClampingScrollPhysics {
  const _PullPhysics(this.owner, {super.parent});

  final _PullToSyncState owner;

  @override
  _PullPhysics applyTo(ScrollPhysics? ancestor) =>
      _PullPhysics(owner, parent: buildParent(ancestor));

  /// Tetap bisa ditarik walau isinya lebih pendek dari layar.
  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) =>
      super.applyPhysicsToUserOffset(
        position,
        owner._consume(
          offset,
          atTop: position.pixels <= position.minScrollExtent,
        ),
      );
}
