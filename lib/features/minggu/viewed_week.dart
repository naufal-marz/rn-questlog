import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/device_preferences.dart';
import '../../core/time/current_day.dart';
import '../../core/time/dates.dart';

/// Senin di minggu yang sedang dilihat di tab Weekly. Selama belum digeser,
/// ikut berganti saat minggu berganti.
class ViewedWeek extends Notifier<DateTime> {
  /// Berapa minggu dari minggu ini.
  var _offset = 0;

  int get offset => _offset;

  @override
  DateTime build() =>
      addDays(mondayOf(ref.watch(currentDayProvider)), _offset * 7);

  void show(int offset) {
    _offset = offset;
    state = build();
  }
}

final viewedWeekProvider = NotifierProvider<ViewedWeek, DateTime>(
  ViewedWeek.new,
);

enum WeeklyTab { week, questline }

/// Pilihan Minggu atau Questline yang terakhir, diingat di perangkat ini.
class LastWeeklyTab extends Notifier<WeeklyTab> {
  static const _key = 'weekly_tab';

  @override
  WeeklyTab build() {
    final saved = ref.watch(devicePreferencesProvider).read(_key).firstOrNull;
    return WeeklyTab.values.asNameMap()[saved] ?? WeeklyTab.week;
  }

  void show(WeeklyTab tab) {
    state = tab;
    ref.read(devicePreferencesProvider).write(_key, [tab.name]);
  }
}

final weeklyTabProvider = NotifierProvider<LastWeeklyTab, WeeklyTab>(
  LastWeeklyTab.new,
);
