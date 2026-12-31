import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'reminder_plan.dart';

/// Satu-satunya pintu ke notifikasi HP, supaya tes bisa memakai tiruannya.
abstract class ReminderService {
  /// [onTap] dipanggil dengan payload notifikasi yang diketuk, saat
  /// aplikasinya terbuka atau di latar belakang.
  Future<void> init(void Function(String payload) onTap);

  /// Payload notifikasi yang diketuk saat aplikasinya tertutup.
  Future<String?> launchPayload();

  /// Izin notifikasi untuk aplikasi ini menyala.
  Future<bool> allowed();

  /// Memunculkan kotak izin Android kalau masih boleh. Hasilnya keadaan izin
  /// sesudahnya.
  Future<bool> requestPermission();

  Future<void> openSettings();

  /// Nama zona waktu HP saat ini.
  Future<String> timeZone();

  /// Menjadikan jadwal di HP sama dengan [plan]. [channels] adalah nama saluran
  /// per jenis, sesuai bahasa HP.
  Future<void> replaceAll(
    ReminderPlan plan,
    Map<ReminderKind, String> channels,
  );

  /// Membatalkan semua, termasuk yang sudah tampil.
  Future<void> cancelAll();
}

/// Kosong di web dan di tes. Di Android diisi dari `main.dart`.
final reminderServiceProvider = Provider<ReminderService?>((ref) => null);
