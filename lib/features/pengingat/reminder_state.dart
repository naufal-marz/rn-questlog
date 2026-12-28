import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/device/device_preferences.dart';
import '../../core/time/dates.dart';
import 'reminder_plan.dart';

/// Sakelar dan jam pengingat. Berlaku di HP ini saja.
class ReminderSettings extends Notifier<Map<ReminderKind, ReminderTime>> {
  static const _key = 'reminders';

  @override
  Map<ReminderKind, ReminderTime> build() {
    final saved = ref.watch(devicePreferencesProvider).read(_key);
    ReminderTime read(ReminderKind kind) {
      // Tiap jenis disimpan sebagai "nyala,menit".
      final parts = kind.index < saved.length
          ? saved[kind.index].split(',')
          : const <String>[];
      final minutes = parts.length == 2 ? int.tryParse(parts[1]) : null;
      if (minutes == null || minutes < 0 || minutes >= 24 * 60) {
        return defaultReminders[kind]!;
      }
      return ReminderTime(minutes, on: parts[0] == '1');
    }

    return {for (final kind in ReminderKind.values) kind: read(kind)};
  }

  void change(ReminderKind kind, {bool? on, int? minutes}) =>
      _save({...state, kind: state[kind]!.copyWith(on: on, minutes: minutes)});

  void enableAll() => _save({
    for (final MapEntry(:key, :value) in state.entries)
      key: value.copyWith(on: true),
  });

  void _save(Map<ReminderKind, ReminderTime> next) {
    state = next;
    ref.read(devicePreferencesProvider).write(_key, [
      for (final kind in ReminderKind.values)
        '${next[kind]!.on ? 1 : 0},${next[kind]!.minutes}',
    ]);
  }
}

final reminderSettingsProvider =
    NotifierProvider<ReminderSettings, Map<ReminderKind, ReminderTime>>(
      ReminderSettings.new,
    );

const _askedKey = 'reminder_intro';

/// Halaman Izin Pengingat (25) sudah pernah dijawab di HP ini.
bool reminderIntroDone(DevicePreferences preferences) =>
    preferences.read(_askedKey).isNotEmpty;

void finishReminderIntro(DevicePreferences preferences) =>
    preferences.write(_askedKey, const ['1']);

/// Hari terakhir Rencanakan Hari Ini diselesaikan di HP ini, beserta akunnya.
/// Fokus yang dipilih sudah cukup sebagai tanda, kecuali kalau tidak memilih
/// fokus sama sekali.
class PlanMade extends Notifier<List<String>> {
  static const _key = 'plan_made';

  @override
  List<String> build() => ref.watch(devicePreferencesProvider).read(_key);

  void mark(String userId, DateTime day) {
    state = [userId, toIsoDate(day)];
    ref.read(devicePreferencesProvider).write(_key, state);
  }

  bool covers(String userId, DateTime day) =>
      state.length == 2 && state[0] == userId && state[1] == toIsoDate(day);
}

final planMadeProvider = NotifierProvider<PlanMade, List<String>>(PlanMade.new);
