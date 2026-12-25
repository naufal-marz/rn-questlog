import 'package:flutter/foundation.dart';

/// Untuk tes: `true` atau `false` memaksa versi HP atau web.
@visibleForTesting
bool? debugPhoneDesign;

/// Tampilan dan gerakan khusus HP: geser untuk hapus, bagian yang bisa
/// diciutkan, dan header yang mengecil. Versi web masih memakai tampilan
/// sebelumnya sampai mockup-nya disesuaikan.
bool get phoneDesign => debugPhoneDesign ?? !kIsWeb;
