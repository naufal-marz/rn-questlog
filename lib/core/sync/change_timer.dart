import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Mengukur waktu dari tombol ditekan sampai layar berubah, untuk uji
/// sinkronisasi nomor 1. Tidak berjalan di versi rilis.
abstract final class ChangeTimer {
  static final _watch = Stopwatch();

  static void start() {
    if (!kReleaseMode) {
      _watch
        ..reset()
        ..start();
    }
  }

  /// Dipanggil saat data baru digambar. Dicatat setelah gambarnya selesai.
  static void stopAfterFrame() {
    if (!_watch.isRunning) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!_watch.isRunning) return;
      _watch.stop();
      debugPrint('UJI tampilan berubah dalam ${_watch.elapsedMilliseconds} ms');
    });
  }
}
