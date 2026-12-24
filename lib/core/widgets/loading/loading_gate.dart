import 'dart:async';

import 'package:flutter/widgets.dart';

/// Apa yang ditampilkan selama menunggu.
enum LoadingPhase {
  /// Baru sebentar menunggu. Belum menampilkan apa-apa, supaya tidak berkedip.
  waiting,
  loading,

  /// Terlalu lama, atau gagal.
  failed,
  ready,
}

/// Aturan waktu semua loading selain tombol: muncul setelah 0,3 detik, tampil
/// minimal 0,5 detik, dan dianggap gagal setelah 15 detik tanpa kemajuan.
class LoadingGate extends StatefulWidget {
  const LoadingGate({
    super.key,
    required this.ready,
    required this.builder,
    this.failed = false,
    this.immediately = false,
    this.progress,
  });

  static const showAfter = Duration(milliseconds: 300);
  static const minimum = Duration(milliseconds: 500);
  static const giveUpAfter = Duration(seconds: 15);

  final bool ready;

  /// Sudah pasti gagal, jadi tidak perlu menunggu 15 detik.
  final bool failed;

  /// Tampil sejak awal, tanpa menunggu 0,3 detik. Untuk melanjutkan loading
  /// yang sudah terlihat sebelumnya.
  final bool immediately;

  /// Setiap nilainya berubah, hitungan 15 detik dimulai lagi.
  final Object? progress;

  /// `retry` memulai hitungan dari awal.
  final Widget Function(
    BuildContext context,
    LoadingPhase phase,
    VoidCallback retry,
  )
  builder;

  @override
  State<LoadingGate> createState() => _LoadingGateState();
}

class _LoadingGateState extends State<LoadingGate> {
  late LoadingPhase _phase;
  Timer? _show;
  Timer? _minimum;
  Timer? _giveUp;

  @override
  void initState() {
    super.initState();
    _begin(immediately: widget.immediately);
  }

  void _begin({bool immediately = false}) {
    _cancel();
    if (widget.ready) {
      _phase = LoadingPhase.ready;
    } else if (widget.failed) {
      _phase = LoadingPhase.failed;
    } else {
      if (immediately) {
        _startShowing();
      } else {
        _phase = LoadingPhase.waiting;
        _show = Timer(LoadingGate.showAfter, () => setState(_startShowing));
      }
      _restartGiveUp();
    }
  }

  void _startShowing() {
    _phase = LoadingPhase.loading;
    _minimum = Timer(LoadingGate.minimum, () => setState(_settle));
  }

  void _restartGiveUp() {
    _giveUp?.cancel();
    _giveUp = Timer(LoadingGate.giveUpAfter, () {
      _cancel();
      setState(() => _phase = LoadingPhase.failed);
    });
  }

  /// Pindah ke isi atau panel gagal, kecuali loading baru saja muncul.
  void _settle() {
    if (!widget.ready && !widget.failed) return;
    if (_minimum?.isActive ?? false) return;
    _cancel();
    _phase = widget.ready ? LoadingPhase.ready : LoadingPhase.failed;
  }

  void _cancel() {
    _show?.cancel();
    _minimum?.cancel();
    _giveUp?.cancel();
  }

  @override
  void didUpdateWidget(LoadingGate old) {
    super.didUpdateWidget(old);
    if (widget.ready || widget.failed) return _settle();
    final startedOver = old.ready || old.failed;
    // Datanya ternyata masih mengalir setelah panel gagal tampil.
    final movedOn =
        _phase == LoadingPhase.failed && widget.progress != old.progress;
    if (startedOver || movedOn) {
      _begin();
    } else if (widget.progress != old.progress) {
      _restartGiveUp();
    }
  }

  @override
  void dispose() {
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _phase, () => setState(_begin));
}

/// Memberi tahu isi halaman bahwa loading layar penuh sedang mengurus
/// penantiannya, supaya tidak ada dua loading berurutan.
class LoadingCovered extends InheritedWidget {
  const LoadingCovered({
    super.key,
    required this.covered,
    required super.child,
  });

  final bool covered;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LoadingCovered>()?.covered ??
      false;

  @override
  bool updateShouldNotify(LoadingCovered old) => old.covered != covered;
}
