import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../device/device_preferences.dart';

const _key = 'theme_mode';

/// Pilihan yang tersimpan. Dibaca juga oleh layar pembuka.
ThemeMode savedThemeMode(DevicePreferences preferences) =>
    ThemeMode.values.asNameMap()[preferences.read(_key).firstOrNull] ??
    ThemeMode.system;

/// Tema yang dipilih di perangkat ini. Awalnya mengikuti perangkat.
///
/// Di web, nilainya juga dibaca oleh web/index.html untuk layar loading.
class ThemeChoice extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => savedThemeMode(ref.watch(devicePreferencesProvider));

  void choose(ThemeMode mode) {
    state = mode;
    ref.read(devicePreferencesProvider).write(_key, [mode.name]);
  }
}

final themeChoiceProvider = NotifierProvider<ThemeChoice, ThemeMode>(
  ThemeChoice.new,
);
