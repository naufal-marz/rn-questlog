import 'package:flutter/foundation.dart';

/// Alamat dan kunci publik server.
///
/// Tanpa pengaturan apa pun, aplikasi memakai Supabase di laptop. Kunci di
/// bawah adalah kunci bawaan Supabase lokal, sama di semua komputer, jadi bukan
/// rahasia. Staging dan production mengisi nilainya lewat `--dart-define`.
abstract final class AppConfig {
  static const _url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'http://127.0.0.1:54321',
  );

  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH',
  );

  /// Di emulator Android, 127.0.0.1 berarti emulator itu sendiri. Laptopnya
  /// dikenali dengan alamat khusus 10.0.2.2.
  static String get supabaseUrl =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? _url.replaceFirst('//127.0.0.1', '//10.0.2.2')
      : _url;
}
