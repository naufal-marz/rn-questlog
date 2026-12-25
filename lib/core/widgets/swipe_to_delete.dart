import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

/// Baris yang terhapus kalau digeser ke kiri sampai mentok lalu dilepas.
/// Awalnya ringan, makin jauh makin berat.
class SwipeToDelete extends StatefulWidget {
  const SwipeToDelete({
    super.key,
    required this.label,
    required this.onDelete,
    required this.background,
    required this.child,
    this.leaving = false,
    this.inset = 0,
  });

  /// Nama tindakannya, untuk pembaca layar yang tidak bisa menggeser.
  final String label;
  final Future<void> Function() onDelete;

  /// Warna di belakang barisnya, supaya merahnya tidak terlihat menembus.
  final Color background;
  final Widget child;

  /// Barisnya sedang melipat pergi.
  final bool leaving;

  /// Jarak warna merah dari tepi kiri dan kanan, supaya garis bingkai panel
  /// tidak tertutup.
  final double inset;

  /// Jarak terjauh barisnya bergeser.
  static const stop = 72.0;

  /// Gerak jari sampai barisnya mentok.
  static const reach = 150.0;

  /// Seberapa jauh barisnya bergeser saat jari bergerak sejauh [finger].
  static double offsetFor(double finger) {
    final u = (finger / reach).clamp(0.0, 1.0);
    return stop * (1 - (1 - u) * (1 - u));
  }

  @override
  State<SwipeToDelete> createState() => _SwipeToDeleteState();
}

class _SwipeToDeleteState extends State<SwipeToDelete>
    with SingleTickerProviderStateMixin {
  /// Berapa piksel barisnya sudah bergeser.
  late final _offset = AnimationController(
    vsync: this,
    upperBound: SwipeToDelete.stop,
    duration: const Duration(milliseconds: 260),
  );
  var _finger = 0.0;

  bool get _atStop => _finger >= SwipeToDelete.reach;

  @override
  void didUpdateWidget(SwipeToDelete old) {
    super.didUpdateWidget(old);
    // Penghapusannya dibatalkan sebelum barisnya sempat hilang.
    if (old.leaving && !widget.leaving) _back();
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _start(DragStartDetails _) {
    // Baris yang sedang kembali ditangkap dari tempatnya sekarang.
    final left = 1 - _offset.value / SwipeToDelete.stop;
    _finger = SwipeToDelete.reach * (1 - math.sqrt(left));
    _offset.stop();
  }

  void _move(DragUpdateDetails details) {
    final before = _atStop;
    _finger = math.max(0, _finger - details.delta.dx);
    _offset.value = SwipeToDelete.offsetFor(_finger);
    if (_atStop && !before) unawaited(HapticFeedback.lightImpact());
  }

  Future<void> _release() async {
    final delete = _atStop;
    _finger = 0;
    if (!delete) return _back();
    try {
      await widget.onDelete();
    } on Object {
      _back();
      rethrow;
    }
  }

  void _back() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _offset.value = 0;
    } else {
      _offset.animateTo(0, curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) => Semantics(
    customSemanticsActions: {
      CustomSemanticsAction(label: widget.label): () =>
          unawaited(widget.onDelete()),
    },
    child: GestureDetector(
      excludeFromSemantics: true,
      onHorizontalDragStart: _start,
      onHorizontalDragUpdate: _move,
      onHorizontalDragEnd: (_) => _release(),
      onHorizontalDragCancel: () {
        _finger = 0;
        _back();
      },
      child: AnimatedBuilder(
        animation: _offset,
        builder: (_, child) {
          final offset = _offset.value;
          return ClipRect(
            clipBehavior: offset == 0 ? Clip.none : Clip.hardEdge,
            child: CustomPaint(
              painter: offset == 0
                  ? null
                  : _RedPainter(offset, widget.background, widget.inset),
              child: Transform.translate(
                offset: Offset(-offset, 0),
                child: child,
              ),
            ),
          );
        },
        child: widget.child,
      ),
    ),
  );
}

/// Merah yang makin gelap, dan tempat sampah yang makin jelas. Warnanya sama
/// di tema terang dan gelap.
class _RedPainter extends CustomPainter {
  _RedPainter(this.offset, this.row, this.inset);

  final double offset;
  final Color row;
  final double inset;

  static const _start = Color(0xFFEBC3BC);
  static const _middle = Color(0xFFCF8076);
  static const _end = Color(0xFFC46C60);
  static const _trash = Color(0xFF8C241A);

  @override
  void paint(Canvas canvas, Size size) {
    final k = offset / SwipeToDelete.stop;
    final atStop = offset >= SwipeToDelete.stop - 0.5;
    final right = size.width - inset;
    canvas
      ..drawRect(
        Rect.fromLTRB(inset, 0, right, size.height),
        Paint()
          ..color = k < 0.7
              ? Color.lerp(_start, _middle, k / 0.7)!
              : Color.lerp(_middle, _end, (k - 0.7) / 0.3)!,
      )
      ..drawRect(
        Rect.fromLTRB(inset, 0, right - offset, size.height),
        Paint()..color = row,
      )
      ..save()
      ..clipRect(Rect.fromLTRB(right - offset, 0, right, size.height));
    const icon = Icons.delete_outline;
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          fontSize: atStop ? 25 : 18 + 4 * k,
          color: _trash.withValues(alpha: atStop ? 1 : 0.25 + 0.55 * k),
        ),
      ),
    )..layout();
    text.paint(
      canvas,
      Offset(
        right - SwipeToDelete.stop / 2 - text.width / 2,
        (size.height - text.height) / 2,
      ),
    );
    text.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RedPainter old) =>
      old.offset != offset || old.row != row || old.inset != inset;
}
