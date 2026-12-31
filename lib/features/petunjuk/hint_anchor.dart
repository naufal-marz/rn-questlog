import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'hint.dart';

/// Menandai bagian layar yang dijelaskan oleh [hint]. Tidak mengubah
/// tampilannya. Selama terpasang dan terlihat, petunjuknya boleh muncul.
class HintAnchor extends StatefulWidget {
  const HintAnchor(
    this.hint, {
    super.key,
    this.enabled = true,
    this.subject,
    this.detail,
    this.focus,
    required this.child,
  });

  final Hint hint;

  /// `false` kalau syarat munculnya belum terpenuhi.
  final bool enabled;

  /// Nama tugas di bagian itu, dan keterangannya, untuk gambar petunjuknya.
  final String? subject;
  final String? detail;

  /// Kalau yang disorot hanya sebagian dari [child].
  final Rect Function(Size size)? focus;
  final Widget child;

  static final all = <HintAnchorState>{};

  /// Berubah setiap ada penanda yang dipasang atau dilepas.
  static final changes = ValueNotifier(0);

  @override
  State<HintAnchor> createState() => HintAnchorState();
}

class HintAnchorState extends State<HintAnchor> {
  ValueListenable<TickerModeData>? _ticking;
  final _boundary = GlobalKey();

  /// Gambar bagian yang disorot, untuk digambar terang di atas latar redup.
  ui.Image? capture(double pixelRatio) {
    final box = _boundary.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary || !box.hasSize) return null;
    try {
      return box.toImageSync(pixelRatio: pixelRatio);
    } on Object catch (error) {
      debugPrint('Petunjuk tanpa gambar: $error');
      return null;
    }
  }

  /// Bagian yang disorot, dalam koordinat [child].
  Rect? get part {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return widget.focus?.call(box.size) ?? Offset.zero & box.size;
  }

  /// Letaknya di layar. Kosong kalau tidak sedang digambar, misalnya di tab
  /// yang tersimpan.
  Rect? get rect {
    if (!mounted || !(_ticking?.value.enabled ?? true)) return null;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final rect = MatrixUtils.transformRect(box.getTransformTo(null), part!);
    return rect.isFinite && !rect.isEmpty ? rect : null;
  }

  /// Halamannya, lembarnya, atau popupnya sedang paling atas dan sudah diam.
  bool get onTop {
    if (!mounted) return false;
    BuildContext inside = context;
    while (true) {
      final route = ModalRoute.of(inside);
      if (route == null) return true;
      if (!route.isCurrent) return false;
      final entering = route.animation;
      if (entering != null && !entering.isCompleted) return false;
      final navigator = route.navigator;
      if (navigator == null) return false;
      inside = navigator.context;
    }
  }

  @override
  void initState() {
    super.initState();
    HintAnchor.all.add(this);
    _changed();
  }

  /// Dikabarkan setelah gambarnya selesai, bukan di tengah membangun.
  void _changed() => WidgetsBinding.instance.addPostFrameCallback(
    (_) => HintAnchor.changes.value++,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ticking = TickerMode.getValuesNotifier(context);
  }

  @override
  void dispose() {
    HintAnchor.all.remove(this);
    _changed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: _boundary, child: widget.child);
}
