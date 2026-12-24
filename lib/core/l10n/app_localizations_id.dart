// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get tabToday => 'Hari Ini';

  @override
  String get tabWeekly => 'Weekly';

  @override
  String get tabHabit => 'Habit';

  @override
  String get tabCharacter => 'Karakter';

  @override
  String get addButton => 'Tambah';

  @override
  String get comingSoon => 'Segera hadir.';

  @override
  String get emptyPage => 'Halaman ini belum dibuat.';

  @override
  String get signIn => 'Masuk';

  @override
  String get signUp => 'Daftar';

  @override
  String get signOut => 'Keluar';

  @override
  String get signInTitle => 'Selamat datang kembali';

  @override
  String get signInSubtitle => 'Masuk untuk melanjutkan perjalananmu.';

  @override
  String get signInOnlineInfo =>
      'Butuh internet hanya saat masuk. Setelah itu, aplikasi bisa dipakai offline.';

  @override
  String get noAccountYet => 'Belum punya akun?';

  @override
  String get haveAccount => 'Sudah punya akun?';

  @override
  String get signUpTitle => 'Buat karaktermu';

  @override
  String get characterPlaceholder => 'Karaktermu';

  @override
  String get characterNameLabel => 'Nama karakter';

  @override
  String get emailLabel => 'Email kampus';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Min. 8 karakter, huruf dan angka';

  @override
  String get confirmPasswordLabel => 'Konfirmasi password';

  @override
  String get confirmPasswordHint => 'Ketik ulang password';

  @override
  String get showPassword => 'Lihat password';

  @override
  String get hidePassword => 'Sembunyikan password';

  @override
  String get passwordWarning =>
      'Simpan password baik-baik. Password yang lupa belum bisa dipulihkan.';

  @override
  String get errorRequired => 'Bagian ini belum diisi.';

  @override
  String get errorInvalidEmail => 'Alamat email belum benar.';

  @override
  String get errorPasswordRule => 'Minimal 8 karakter, berisi huruf dan angka.';

  @override
  String get errorPasswordMismatch => 'Password belum sama.';

  @override
  String get errorWrongCredentials => 'Email atau password salah.';

  @override
  String get errorEmailTaken => 'Email ini sudah terdaftar. Silakan masuk.';

  @override
  String get errorNoConnection =>
      'Tidak bisa terhubung ke server. Periksa koneksi internetmu.';

  @override
  String get errorTooManyAttempts =>
      'Terlalu banyak percobaan. Tunggu sebentar, ya.';

  @override
  String get errorUnknown => 'Ada yang tidak beres. Coba lagi, ya.';

  @override
  String get retry => 'Coba lagi';

  @override
  String get addTask => 'Tambah tugas';

  @override
  String get editTask => 'Ubah tugas';

  @override
  String get taskTitleLabel => 'Nama tugas';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get deleteTask => 'Hapus tugas';

  @override
  String get noTasks => 'Belum ada tugas. Ketuk + untuk menambah.';

  @override
  String get loadingTasks => 'Memuat tugasmu...';

  @override
  String get loadFailed =>
      'Datamu tidak bisa dibuka. Tutup aplikasi, lalu buka lagi.';

  @override
  String get refresh => 'Muat ulang';

  @override
  String get syncSaved => 'Semua tersimpan';

  @override
  String get tasksTitle => 'Tugas';

  @override
  String get accountTitle => 'Akun';

  @override
  String get syncing => 'Menyinkronkan...';

  @override
  String get offline => 'Offline';

  @override
  String get refreshOffline =>
      'Server tidak terjangkau. Datamu tetap tersimpan di perangkat ini.';

  @override
  String get signOutPendingTitle => 'Ada perubahan yang belum terkirim';

  @override
  String get signOutDiscard => 'Tetap keluar dan buang';

  @override
  String offlinePending(int count) {
    return 'Offline, $count perubahan menunggu';
  }

  @override
  String signOutPendingBody(int count) {
    return '$count perubahan belum sampai di server. Kalau keluar sekarang, perubahan itu hilang.';
  }

  @override
  String tasksDone(int done, int total) {
    return '$done dari $total';
  }
}
