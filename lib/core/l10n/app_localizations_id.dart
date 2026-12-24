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
  String get taskTitleLabel => 'Nama tugas';

  @override
  String get cancel => 'Batal';

  @override
  String get deleteTask => 'Hapus tugas';

  @override
  String get refresh => 'Muat ulang';

  @override
  String get syncSaved => 'Semua tersimpan';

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

  @override
  String get categoryStudy => 'Kuliah';

  @override
  String get categoryWork => 'Kerja';

  @override
  String get categorySelf => 'Diri';

  @override
  String get categoryHobby => 'Hobi';

  @override
  String get fieldDay => 'Hari';

  @override
  String get fieldPlannedDate => 'Hari dikerjakan';

  @override
  String get fieldDueDate => 'Tenggat';

  @override
  String get fieldCategory => 'Kategori';

  @override
  String get fieldDifficulty => 'Kesulitan';

  @override
  String get fieldPriority => 'Prioritas';

  @override
  String get fieldNotes => 'Catatan';

  @override
  String get dayToday => 'Hari ini';

  @override
  String get dayTomorrow => 'Besok';

  @override
  String get pickDate => 'Pilih tanggal';

  @override
  String get noDay => 'Tanpa hari';

  @override
  String get thisWeek => 'Minggu ini';

  @override
  String get noDueDate => 'Tanpa tenggat';

  @override
  String get noCategory => 'Tanpa kategori';

  @override
  String get noPriority => 'Tanpa prioritas';

  @override
  String get priorityHigh => 'Tinggi';

  @override
  String get priorityMedium => 'Sedang';

  @override
  String get priorityLow => 'Rendah';

  @override
  String get difficultyEasy => 'Mudah';

  @override
  String get difficultyMedium => 'Sedang';

  @override
  String get difficultyHard => 'Sulit';

  @override
  String get quickAddHint =>
      'Hanya judul yang wajib. Kotak tetap terbuka setelah simpan.';

  @override
  String get taskDetail => 'Detail tugas';

  @override
  String get subtasksTitle => 'Sub-tugas';

  @override
  String get detailsTitle => 'Rincian';

  @override
  String get addSubtask => 'Tambah sub-tugas';

  @override
  String get deleteSubtask => 'Hapus sub-tugas';

  @override
  String get moveSubtask => 'Ubah urutan';

  @override
  String get notesHint => 'Tulis catatan';

  @override
  String get noNotes => 'Belum ada';

  @override
  String get markDone => 'Tandai selesai';

  @override
  String get save => 'Simpan';

  @override
  String get allStepsDoneTitle => 'Semua sub-tugas selesai';

  @override
  String get allStepsDoneBody => 'Tandai tugas ini selesai juga?';

  @override
  String get notYet => 'Nanti saja';

  @override
  String get done => 'Selesai';

  @override
  String get undo => 'Urungkan';

  @override
  String get close => 'Tutup';

  @override
  String taskAdded(String title) {
    return '\"$title\" ditambahkan.';
  }

  @override
  String taskDeleted(String title) {
    return '\"$title\" dihapus.';
  }

  @override
  String get loading => 'Memuat';

  @override
  String get loadingButton => 'Sedang memuat';

  @override
  String get loadFailedTitle => 'Belum bisa dimuat';

  @override
  String get loadFailedBody =>
      'Periksa internetmu, lalu coba lagi. Data di perangkat ini tetap aman.';

  @override
  String get back => 'Kembali';

  @override
  String get focusTitle => 'Fokus';

  @override
  String get focusEmpty => 'Pilih sampai 3 tugas yang paling penting hari ini.';

  @override
  String get pickFocus => 'Pilih fokus';

  @override
  String get focusQuestion => 'Mana 3 yang paling penting?';

  @override
  String get focusSubtitle => 'Fokus tampil paling atas di Hari Ini.';

  @override
  String focusPicked(int count, int max) {
    return '$count dari $max dipilih';
  }

  @override
  String get todayTasksTitle => 'Tugas hari ini';

  @override
  String get noTasksToday => 'Belum ada tugas untuk hari ini.';

  @override
  String get startToday => 'Mulai hari ini';

  @override
  String get overdueTitle => 'Terlambat';

  @override
  String get otherTasksTitle => 'Tugas lain';

  @override
  String doneCount(int count) {
    return 'Selesai ($count)';
  }

  @override
  String get emptyTodayTitle => 'Apa satu hal terpenting hari ini?';

  @override
  String get emptyTodayHint => 'Tulis satu tugas...';

  @override
  String get allDoneTitle => 'Semua tugas hari ini selesai';

  @override
  String subtaskCount(int done, int total) {
    return 'Sub-tugas $done/$total';
  }

  @override
  String dueDay(String day) {
    return 'tenggat $day';
  }

  @override
  String plannedDay(String day) {
    return 'rencana $day';
  }

  @override
  String get dayTodayInline => 'hari ini';

  @override
  String get dayTomorrowInline => 'besok';

  @override
  String get dayYesterdayInline => 'kemarin';

  @override
  String get taskDeletedShort => 'Tugas dihapus';

  @override
  String get priorityNone => 'Tanpa';

  @override
  String get nextWeek => 'Minggu depan';

  @override
  String get showSubtasks => 'Lihat sub-tugas';

  @override
  String get hideSubtasks => 'Tutup sub-tugas';

  @override
  String get tabWeek => 'Minggu';

  @override
  String get tabQuestline => 'Questline';

  @override
  String get weekFocus => 'Fokus minggu ini';

  @override
  String get nextWeekFocus => 'Fokus minggu depan';

  @override
  String get otherWeekFocus => 'Fokus minggu itu';

  @override
  String get toThisWeek => 'Ke minggu ini';

  @override
  String get previousWeek => 'Minggu sebelumnya';

  @override
  String get followingWeek => 'Minggu berikutnya';

  @override
  String focusDone(int done, int total) {
    return '$done dari $total beres';
  }

  @override
  String get notPlannedTitle => 'Belum direncanakan';

  @override
  String get notPlannedBody => 'Pilih 1 sampai 3 fokus dulu.';

  @override
  String get planWeek => 'Rencanakan Minggu';

  @override
  String get planThisWeek => 'Rencanakan minggu ini';

  @override
  String get planNextWeek => 'Rencanakan minggu depan';

  @override
  String get review => 'Review';

  @override
  String get reviewLastWeek => 'Review minggu lalu';

  @override
  String get reviewWeek => 'Review Minggu';

  @override
  String get noTasksYet => 'Belum ada tugas';

  @override
  String get noTasksThatDay => 'Tidak ada tugas';

  @override
  String countDone(int count) {
    return '$count selesai';
  }

  @override
  String countOpen(int count) {
    return '$count belum';
  }

  @override
  String andOthers(String title, int count) {
    return '$title, dan $count lainnya';
  }

  @override
  String get unscheduled => 'Belum dijadwalkan';

  @override
  String get unscheduledInline => 'belum dijadwalkan';

  @override
  String moreCount(int count) {
    return '+$count lainnya';
  }

  @override
  String get showLess => 'Ciutkan';

  @override
  String get skip => 'Lewati';

  @override
  String get next => 'Lanjut';

  @override
  String get leftoverQuestion => 'Bereskan sisa minggu lalu';

  @override
  String get leftoverSubtitle =>
      'Putuskan satu per satu, supaya minggu ini mulai bersih.';

  @override
  String get unfinished => 'Belum selesai';

  @override
  String get keepForLater => 'Simpan dulu';

  @override
  String get deleteChoice => 'Hapus';

  @override
  String get keepForLaterNote => 'Simpan dulu: pindah ke Belum dijadwalkan.';

  @override
  String movedTimes(int count) {
    return 'sudah $count kali dipindah';
  }

  @override
  String get noDueDateInline => 'tanpa tenggat';

  @override
  String tasksDeletedCount(int count) {
    return '$count tugas dihapus';
  }

  @override
  String get weekFocusQuestion => 'Apa yang harus beres?';

  @override
  String get weekFocusSubtitle => 'Pilih 1 sampai 3 tugas yang paling penting.';

  @override
  String get tasksTitle => 'Tugas';

  @override
  String get writeNewTask => 'Tulis tugas baru';

  @override
  String get noTasksToPick =>
      'Belum ada tugas yang bisa dipilih. Tulis satu dulu.';

  @override
  String get spreadQuestion => 'Kapan mau dikerjakan?';

  @override
  String get spreadSubtitle => 'Pilih tugas, lalu ketuk harinya.';

  @override
  String get putHere => 'Taruh di sini';

  @override
  String get allScheduled => 'Semua tugas sudah punya hari.';

  @override
  String get savePlan => 'Simpan rencana';

  @override
  String get reviewDoneQuestion => 'Ini yang sudah kamu bereskan';

  @override
  String reviewDoneSubtitle(String range) {
    return 'Minggu $range. Kerja bagus!';
  }

  @override
  String reviewNoneSubtitle(String range) {
    return 'Minggu $range. Tidak apa-apa, minggu depan mulai lagi.';
  }

  @override
  String get tasksDoneLabel => 'tugas selesai';

  @override
  String seeMore(int count) {
    return 'Lihat $count lainnya';
  }

  @override
  String get nothingDone =>
      'Belum ada tugas yang selesai minggu ini. Pilih satu yang kecil untuk memulai.';

  @override
  String get pendingQuestion => 'Mau diapakan yang tertunda?';

  @override
  String get pendingSubtitle => 'Pilih yang masih penting, lepaskan sisanya.';

  @override
  String get closingQuestion => 'Satu minggu lagi beres';

  @override
  String get closingSubtitle => 'Siap merencanakan minggu berikutnya?';

  @override
  String get reviewFinished => 'Review selesai';

  @override
  String stepOf(int step, int total) {
    return 'Langkah $step dari $total';
  }
}
