import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan yang hanya berlaku di perangkat ini, misalnya bagian mana yang
/// diciutkan. Tidak ikut sinkron ke perangkat lain.
class DevicePreferences {
  /// Tanpa [_store], pilihannya hanya diingat selama aplikasi terbuka.
  DevicePreferences([this._store]);

  final SharedPreferences? _store;
  final _memory = <String, List<String>>{};

  static Future<DevicePreferences> open() async {
    try {
      return DevicePreferences(await SharedPreferences.getInstance());
    } on Object {
      return DevicePreferences(); // Tidak sepenting itu sampai gagal dibuka.
    }
  }

  List<String> read(String key) =>
      _memory[key] ?? _store?.getStringList(key) ?? const [];

  void write(String key, List<String> value) {
    _memory[key] = value;
    if (_store case final store?) unawaited(store.setStringList(key, value));
  }
}

/// Diisi dengan penyimpanan sungguhan di `main.dart`.
final devicePreferencesProvider = Provider((ref) => DevicePreferences());

/// Nama bagian yang sedang diciutkan.
class CollapsedSections extends Notifier<Set<String>> {
  static const _key = 'collapsed_sections';

  @override
  Set<String> build() =>
      ref.watch(devicePreferencesProvider).read(_key).toSet();

  void toggle(String section) {
    state = state.contains(section)
        ? state.difference({section})
        : {...state, section};
    ref.read(devicePreferencesProvider).write(_key, state.toList());
  }
}

final collapsedSectionsProvider =
    NotifierProvider<CollapsedSections, Set<String>>(CollapsedSections.new);
