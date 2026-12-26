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

  static const _powerSyncUrl = String.fromEnvironment(
    'POWERSYNC_URL',
    defaultValue: 'http://127.0.0.1:8080',
  );

  /// Alamat versi web yang memakai database yang sama. Kosong saat memakai
  /// server di laptop, karena tidak ada alamat tetapnya.
  static const webUrl = String.fromEnvironment('WEB_URL');

  static const sourceUrl = 'https://github.com/naufal-marz/rn-questlog';

  /// Sama dengan `version` di pubspec.yaml. Dijaga oleh tes.
  static const version = '1.0.0';

  static String get supabaseUrl => _reachable(_url);
  static String get powerSyncUrl => _reachable(_powerSyncUrl);

  /// Di emulator Android, 127.0.0.1 berarti emulator itu sendiri. Laptopnya
  /// dikenali dengan alamat khusus 10.0.2.2.
  static String _reachable(String url) =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? url.replaceFirst('//127.0.0.1', '//10.0.2.2')
      : url;
}
