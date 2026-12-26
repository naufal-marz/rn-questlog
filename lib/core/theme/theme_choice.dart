import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../device/device_preferences.dart';

/// Tema yang dipilih di perangkat ini. Awalnya mengikuti perangkat.
///
/// Di web, nilainya juga dibaca oleh web/index.html untuk layar loading.
class ThemeChoice extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(devicePreferencesProvider).read(_key).firstOrNull;
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  void choose(ThemeMode mode) {
    state = mode;
    ref.read(devicePreferencesProvider).write(_key, [mode.name]);
  }
}

final themeChoiceProvider = NotifierProvider<ThemeChoice, ThemeMode>(
  ThemeChoice.new,
);
