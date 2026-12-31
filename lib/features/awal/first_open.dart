import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/device_preferences.dart';

/// Perkenalan Aplikasi hanya ada di Android. Diisi `true` di `main.dart`.
final introEnabledProvider = Provider((ref) => false);

const _key = 'intro_seen';

bool introSeen(DevicePreferences preferences) =>
    preferences.read(_key).isNotEmpty;

void markIntroSeen(DevicePreferences preferences) {
  if (!introSeen(preferences)) preferences.write(_key, const ['1']);
}

/// Saklar uji `--dart-define=AWAL=perkenalan` atau `selamat`. Versi rilis
/// tidak menggubrisnya.
String? awalSwitch(String value, {bool debug = kDebugMode}) =>
    debug && (value == 'perkenalan' || value == 'selamat') ? value : null;

final awalSwitchProvider = Provider(
  (ref) => awalSwitch(const String.fromEnvironment('AWAL')),
);

/// `true` sesudah perkenalan dari saklar uji ditutup.
class PreviewIntroDone extends Notifier<bool> {
  @override
  bool build() => false;

  void finish() => state = true;
}

final previewIntroDoneProvider = NotifierProvider<PreviewIntroDone, bool>(
  PreviewIntroDone.new,
);

/// `true` selama halaman Selamat Datang masih harus tampil: sesudah mendaftar.
class WelcomePending extends Notifier<bool> {
  @override
  bool build() => ref.watch(awalSwitchProvider) == 'selamat';

  void set(bool value) => state = value;
}

final welcomePendingProvider = NotifierProvider<WelcomePending, bool>(
  WelcomePending.new,
);
