import 'dart:async';

import 'package:flutter/widgets.dart';

import '../device/phone_design.dart';

const _names = [
  'motif-pusaran.png',
  'header-terang.webp',
  'header-gelap.webp',
  'header-lebar-terang.webp',
  'header-lebar-gelap.webp',
  'logo-terang.webp',
  'logo-gelap.webp',
  'logo-polos-terang.png',
  'logo-polos-gelap.png',
  'logo-header.webp',
  'lambang-header.webp',
  'logo-masuk-terang.webp',
  'logo-masuk-gelap.webp',
];

/// Hanya untuk layar Masuk dan Daftar versi komputer.
const _webNames = [
  'akun-samping-terang.webp',
  'akun-samping-gelap.webp',
  'logo-masuk-biru.webp',
];

/// Menyiapkan gambar latar, header, dan logo sebelum layar pertama tampil.
/// Tanpa ini, header sempat putih dan judulnya tidak terbaca.
///
/// Paling lama satu detik. Gambar yang belum siap menyusul seperti biasa.
Future<void> loadRelicImages() => Future.wait([
  for (final name in [..._names, if (!phoneDesign) ..._webNames])
    _load(AssetImage('assets/images/$name')),
]).timeout(const Duration(seconds: 1), onTimeout: () => const []);

Future<void> _load(ImageProvider image) {
  final done = Completer<void>();
  final stream = image.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  void finish() {
    if (!done.isCompleted) done.complete();
    // Menunggu sebentar, supaya gambarnya sempat masuk ke penyimpanan.
    scheduleMicrotask(() => stream.removeListener(listener));
  }

  listener = ImageStreamListener((image, _) {
    image.dispose();
    finish();
  }, onError: (_, _) => finish());
  stream.addListener(listener);
  return done.future;
}
