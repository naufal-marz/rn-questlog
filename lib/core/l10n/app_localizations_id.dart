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
  String get signUpTitle => 'Buat Karaktermu';

  @override
  String get signUpSubtitle => 'Isi data di bawah untuk mulai bertualang.';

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
  String get syncing => 'Menyinkronkan...';

  @override
  String get offline => 'Offline';

  @override
  String get refreshOffline =>
      'Server tidak terjangkau. Datamu tetap tersimpan di perangkat ini.';

  @override
  String get signOutTitle => 'Keluar dari akun?';

  @override
  String get signOutBody => 'Untuk masuk lagi, kamu butuh internet.';

  @override
  String get signOutDiscard => 'Tetap keluar dan buang perubahan';

  @override
  String offlinePending(int count) {
    return 'Offline, $count perubahan menunggu';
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
  String get noWeekFocusTitle => 'Belum ada fokus';

  @override
  String get noWeekFocusBody => 'Boleh pilih sampai 5.';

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
  String get addFirstTaskBelow => 'Tulis tugas pertamanya di bawah.';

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
    return 'Minggu $range. Tidak apa-apa, kita mulai lagi.';
  }

  @override
  String get tasksDoneLabel => 'tugas selesai';

  @override
  String seeMore(int count) {
    return 'Lihat $count lainnya';
  }

  @override
  String get nothingDoneThen => 'Tidak ada tugas yang selesai di minggu itu.';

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

  @override
  String get questlinesActive => 'Sedang berjalan';

  @override
  String get shapeStaged => 'Bertahap';

  @override
  String get shapeList => 'Daftar';

  @override
  String get shapeStagedInfo => 'Berurutan, seperti bab demi bab skripsi.';

  @override
  String get shapeListInfo => 'Tanpa urutan, seperti tugas per mata kuliah.';

  @override
  String questTasks(int done, int total) {
    return '$done dari $total tugas';
  }

  @override
  String questTasksDone(int done, int total) {
    return '$done dari $total tugas selesai';
  }

  @override
  String countOf(int done, int total) {
    return '$done dari $total';
  }

  @override
  String sectionsFinished(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get nextUp => 'Berikutnya:';

  @override
  String get nearestDue => 'Tenggat dekat:';

  @override
  String get nextStepTitle => 'Langkah berikutnya';

  @override
  String get newQuestline => 'Buat Questline';

  @override
  String get createQuestline => 'Buat questline';

  @override
  String get questlineEmptyTitle => 'Punya pekerjaan besar?';

  @override
  String get questlineEmptyBody =>
      'Pecah jadi langkah kecil di dalam satu questline, misalnya \"Skripsi\" atau \"UAS Semester 5\".';

  @override
  String get goalQuestion => 'Apa hasil akhirnya?';

  @override
  String get goalSubtitle =>
      'Tulis seperti sudah selesai, supaya arahnya jelas.';

  @override
  String get questlineName => 'Nama questline';

  @override
  String get questlineNameHint => 'Misalnya: Skripsi';

  @override
  String get goalLabel => 'Hasil akhir';

  @override
  String get goalHint => 'Boleh dikosongkan';

  @override
  String get goalExample => 'Contoh hasil akhir: semua UAS terkumpul';

  @override
  String get shapeTitle => 'Bentuk';

  @override
  String get pickOne => 'Pilih satu';

  @override
  String get dueQuestion => 'Kapan harus selesai?';

  @override
  String get dueSubtitle => 'Boleh dikosongkan kalau belum tahu.';

  @override
  String weeksLeft(int count) {
    return '$count minggu lagi';
  }

  @override
  String daysLeft(int count) {
    return '$count hari lagi';
  }

  @override
  String get previousMonth => 'Bulan sebelumnya';

  @override
  String get followingMonth => 'Bulan berikutnya';

  @override
  String get pickDayTitle => 'Pilih hari';

  @override
  String get pickDueTitle => 'Pilih tenggat';

  @override
  String get useThisDate => 'Pakai tanggal ini';

  @override
  String get thisFriday => 'Jumat ini';

  @override
  String daysAgo(int count) {
    return '$count hari lalu';
  }

  @override
  String get noFocusThatWeek => 'Tidak ada fokus minggu itu';

  @override
  String get questCardTitle => 'Daily Quest selesai!';

  @override
  String questCardStreak(int count) {
    return 'Api semangatmu jadi $count hari.';
  }

  @override
  String get milestoneQuestion => 'Apa saja bagian besarnya?';

  @override
  String get milestoneSubtitle =>
      'Tulis 2 sampai 5 milestone, urut dari yang pertama.';

  @override
  String get milestone => 'Milestone';

  @override
  String get addMilestoneHere => 'Tulis milestone lain';

  @override
  String get firstMilestoneHere => 'Tulis milestone pertama';

  @override
  String get milestoneTipTitle => 'Apa itu milestone?';

  @override
  String get milestoneTip =>
      'Tahap besar yang hasilnya bisa dilihat, misalnya satu bab yang sudah dikumpulkan.';

  @override
  String get groupQuestion => 'Mau dikelompokkan apa?';

  @override
  String get groupSubtitle =>
      'Urutannya bebas, jadi boleh dikerjakan dari mana saja.';

  @override
  String get group => 'Kelompok';

  @override
  String groupCount(int count) {
    return '$count kelompok';
  }

  @override
  String get addGroupHere => 'Tulis kelompok lain';

  @override
  String get firstGroupHere => 'Tulis kelompok pertama';

  @override
  String get groupTipTitle => 'Contoh kelompok';

  @override
  String get groupTip =>
      'Mata kuliah saat musim UAS, atau nama ruangan saat bersih-bersih rumah.';

  @override
  String get firstTasksQuestion => 'Apa langkah pertamanya?';

  @override
  String get firstTasksSubtitle =>
      'Tulis tugas kecil yang bisa selesai dalam 1 hari.';

  @override
  String get groupTasksQuestion => 'Apa saja tugasnya?';

  @override
  String get groupTasksSubtitle =>
      'Tulis tugas dan tenggatnya, satu kelompok demi satu.';

  @override
  String countTasks(int count) {
    return '$count tugas';
  }

  @override
  String get addNextTask => 'Tulis tugas berikutnya';

  @override
  String removeItem(String name) {
    return 'Hapus $name';
  }

  @override
  String moveItem(String name) {
    return 'Ubah urutan $name';
  }

  @override
  String get discardTitle => 'Buang isian ini?';

  @override
  String get discardBody =>
      'Questline yang belum selesai dibuat tidak akan disimpan.';

  @override
  String get discard => 'Buang';

  @override
  String get keepEditing => 'Lanjut mengisi';

  @override
  String goalLine(String goal) {
    return 'Hasil akhir: $goal';
  }

  @override
  String sendToWeek(int count) {
    return 'Kirim $count tugas ke minggu ini';
  }

  @override
  String sentToWeek(int count) {
    return '$count tugas masuk ke Belum dijadwalkan di Weekly.';
  }

  @override
  String milestoneDone(String name) {
    return '$name selesai!';
  }

  @override
  String fillNext(String name) {
    return 'Sekarang isi tugas untuk $name.';
  }

  @override
  String fillFirst(String name) {
    return 'Mulai dari tugas pertama untuk $name.';
  }

  @override
  String get addTaskHere => 'Tambah tugas';

  @override
  String get addMilestone => 'Tambah milestone';

  @override
  String get addGroup => 'Tambah kelompok';

  @override
  String get allTasksDoneTitle => 'Semua tugas selesai';

  @override
  String get allTasksDoneBody =>
      'Questline ini sudah tuntas? Kalau masih ada yang kurang, tambah tugasnya di bawah.';

  @override
  String get markQuestlineDone => 'Tandai selesai';

  @override
  String get reopen => 'Buka lagi';

  @override
  String get edit => 'Ubah';

  @override
  String get editQuestline => 'Ubah questline';

  @override
  String get questlineMenu => 'Menu questline';

  @override
  String sectionMenu(String name) {
    return 'Menu $name';
  }

  @override
  String get rename => 'Ganti nama';

  @override
  String get moveUp => 'Pindah ke atas';

  @override
  String get moveDown => 'Pindah ke bawah';

  @override
  String deleteName(String name) {
    return 'Hapus $name';
  }

  @override
  String deleteWithTasks(int count) {
    return 'beserta $count tugas di dalamnya?';
  }

  @override
  String get deleteEmpty => 'Belum ada tugas di dalamnya.';

  @override
  String get deleteKeepsXp =>
      'XP yang sudah kamu dapat tetap ada, dan level tidak turun.';

  @override
  String deleteTasksButton(int count) {
    return 'Hapus $count tugas';
  }

  @override
  String get withoutSection => 'Tugas lain';

  @override
  String get openQuestline => 'Buka questline';

  @override
  String get noQuestline => 'Tanpa questline';

  @override
  String get questlineChoose => 'Pilih';

  @override
  String get sectionPick => 'Masuk ke bagian mana?';

  @override
  String get deleteQuestlineOnly => 'Hapus questline';

  @override
  String get deleteSectionOnly => 'Hapus';

  @override
  String get questlineDoneInfo => 'Questline selesai';

  @override
  String get savedChanges => 'Simpan perubahan';

  @override
  String get planToday => 'Rencanakan Hari Ini';

  @override
  String get yesterdayQuestion => 'Bereskan sisa kemarin';

  @override
  String get yesterdaySubtitle =>
      'Tentukan dulu yang belum selesai, supaya tidak tercecer.';

  @override
  String get unfinishedTasks => 'Tugas belum selesai';

  @override
  String get moveDay => 'Pindah hari';

  @override
  String get moveDayTitle => 'Pindah ke hari apa?';

  @override
  String get undecidedNote => 'Yang belum diputuskan tetap ada di Terlambat.';

  @override
  String get todayQuestion => 'Apa yang dikerjakan hari ini?';

  @override
  String get todaySubtitle =>
      'Pilih secukupnya. Sisanya tetap aman di rencana minggu.';

  @override
  String get fromWeekPlan => 'Dari rencana minggu ini';

  @override
  String get dueSoonTitle => 'Tenggat dekat';

  @override
  String pickedOf(int done, int total) {
    return '$done dari $total';
  }

  @override
  String get nothingToPick =>
      'Belum ada tugas untuk dipilih. Tulis satu yang paling penting hari ini.';

  @override
  String get addNewTask => 'Tambah tugas baru';

  @override
  String tasksForToday(int count) {
    return '$count tugas untuk hari ini';
  }

  @override
  String get planWeekFirst => 'Rencanakan minggu dulu';

  @override
  String get reviewReadyTitle => 'Review minggumu sudah siap!';

  @override
  String get reviewReadyBody => 'Yuk, lihat performamu minggu ini.';

  @override
  String get reviewNowOrLater => 'Boleh sekarang atau nanti malam.';

  @override
  String get newWeekStarts => 'Minggu baru dimulai!';

  @override
  String lastWeekDone(int count) {
    return 'Minggu lalu kamu menyelesaikan $count tugas.';
  }

  @override
  String lastWeekLeft(int count) {
    return 'Masih ada $count tugas yang tertinggal dari minggu lalu.';
  }

  @override
  String lastWeekDoneLeft(int done, int left) {
    return 'Minggu lalu kamu menyelesaikan $done tugas, dan masih ada $left yang tertinggal.';
  }

  @override
  String lastWeekClear(int count) {
    return 'Bereskan dulu, supaya tidak menumpuk.';
  }

  @override
  String get lastWeekLook =>
      'Lihat dulu hasil minggu lalu, sebelum memulai minggu ini.';

  @override
  String get newWeekFocus =>
      'Pilih dulu fokus minggu ini, supaya setiap hari kamu tahu apa yang perlu dikerjakan.';

  @override
  String get startReview => 'Mulai review';

  @override
  String get straightToToday => 'Nanti saja, langsung ke hari ini';

  @override
  String get planShort => 'Rencana';

  @override
  String get lastWeekShort => 'minggu lalu';

  @override
  String get thisWeekShort => 'minggu ini';

  @override
  String get todayShort => 'hari ini';

  @override
  String get xpCapReached => 'batas XP hari ini tercapai';

  @override
  String get streakDays => 'hari Api';

  @override
  String get dailyQuest => 'Daily Quest';

  @override
  String get levelWord => 'Level';

  @override
  String get levelUpTitle => 'Naik Level!';

  @override
  String get levelUpBodyPlain => 'Kerja kerasmu terbayar.';

  @override
  String levelUpBody(String name) {
    return 'Kerja kerasmu terbayar, $name.';
  }

  @override
  String get xpEarnedLabel => 'XP didapat';

  @override
  String get hideInvite => 'Sembunyikan ajakan';

  @override
  String get search => 'Cari';

  @override
  String get searchHint => 'Cari tugas';

  @override
  String get clearSearch => 'Hapus pencarian';

  @override
  String get clearFilters => 'Hapus filter';

  @override
  String get filterTitle => 'Filter';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAll => 'Semua';

  @override
  String get statusOpen => 'Belum selesai';

  @override
  String get statusDone => 'Selesai';

  @override
  String get recentSearches => 'Pencarian terakhir';

  @override
  String get clearRecent => 'Hapus';

  @override
  String get searchIntro =>
      'Ketik sebagian nama tugas, atau pakai filter di atas.';

  @override
  String get searchIntroWide =>
      'Ketik sebagian nama tugas, atau pakai filter di samping.';

  @override
  String get nothingFound => 'Tidak ketemu';

  @override
  String get nothingFoundInfo => 'Coba kata lain, atau longgarkan filternya.';

  @override
  String get infoDue => 'tenggat';

  @override
  String infoDone(String day) {
    return 'selesai $day';
  }

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String get categoriesIntro =>
      'Tugas di kategori class-mu dapat bonus XP 20%.';

  @override
  String get defaultCategories => 'Bawaan';

  @override
  String get ownCategories => 'Buatan sendiri';

  @override
  String get addCategory => 'Tambah kategori';

  @override
  String get editCategory => 'Ubah kategori';

  @override
  String get deleteCategory => 'Hapus kategori';

  @override
  String get defaultCategoriesNote => 'Kategori bawaan tidak bisa dihapus.';

  @override
  String get categoryName => 'Nama kategori';

  @override
  String get categoryNameHint => 'Misalnya: Organisasi';

  @override
  String get categoryClass => 'Class pasangannya';

  @override
  String classLabel(String name) {
    return 'Class $name';
  }

  @override
  String categoryMoves(String category) {
    return 'Isinya pindah ke $category. Tidak ada tugas yang terhapus.';
  }

  @override
  String get categoryDeleteAsk =>
      'Kategori ini akan hilang dari semua perangkatmu.';

  @override
  String get manageCategories => 'Atur kategori';

  @override
  String get collapseMenu => 'Perkecil menu';

  @override
  String get expandMenu => 'Lebarkan menu';

  @override
  String get prepPack => 'Paket Persiapan';

  @override
  String get dragHint => 'Tarik ke salah satu hari';

  @override
  String moreTasks(int x) {
    return '$x tugas lagi';
  }

  @override
  String get spreadSubtitleWide =>
      'Tarik tugas ke harinya, atau klik tugas lalu klik harinya.';

  @override
  String get questBoard => 'Papan Quest';

  @override
  String get questBoardFrom => 'Ambil dari Papan Quest';

  @override
  String get dailyPack => 'Paket harian';

  @override
  String get yourQuests => 'Quest pilihanmu';

  @override
  String questsPicked(int x) {
    return '$x quest dipilih';
  }

  @override
  String get questsGoToday => 'Masuk ke tugas hari ini.';

  @override
  String get noQuestPicked => 'Belum ada quest yang dipilih.';

  @override
  String takeQuests(int x) {
    return 'Ambil $x quest';
  }

  @override
  String get rewardIfDone => 'Hadiah kalau semua selesai';

  @override
  String xpReward(int x) {
    return '+$x XP';
  }

  @override
  String xpAmount(int x) {
    return '$x XP';
  }

  @override
  String get startDay => 'Mulai';

  @override
  String get startWhich => 'Mulai hari apa?';

  @override
  String get change => 'Ubah';

  @override
  String spreadOver(int x) {
    return 'Tersebar ke $x hari';
  }

  @override
  String questCount(int x) {
    return '$x quest';
  }

  @override
  String addQuests(int x) {
    return 'Tambahkan $x quest';
  }

  @override
  String get uncheckHint => 'Quest yang tidak perlu bisa dihapus centangnya.';

  @override
  String questsAdded(int x) {
    return '$x quest ditambahkan';
  }

  @override
  String get packLight => 'Quest Ringan';

  @override
  String get packStudy => 'Teman Belajar';

  @override
  String get packHome => 'Rapikan Rumah';

  @override
  String get packExam => 'Minggu Ujian';

  @override
  String get packDeadline => 'Minggu Deadline';

  @override
  String get packWeekend => 'Akhir Pekan';

  @override
  String get questDesk => 'Rapikan meja 10 menit';

  @override
  String get questWalk => 'Jalan kaki 15 menit';

  @override
  String get questRead => 'Baca 5 halaman';

  @override
  String get questReply => 'Balas pesan yang tertunda';

  @override
  String get questClothes => 'Siapkan baju untuk besok';

  @override
  String get questIdea => 'Catat satu ide';

  @override
  String get questNotes => 'Baca ulang catatan kuliah';

  @override
  String get questFocus25 => 'Belajar fokus 25 menit';

  @override
  String get questSummary => 'Tulis ringkasan satu halaman';

  @override
  String get questPractice => 'Kerjakan 5 soal latihan';

  @override
  String get questMaterials => 'Rapikan file kuliah';

  @override
  String get questAsk => 'Catat satu hal yang belum paham';

  @override
  String get questBed => 'Rapikan tempat tidur';

  @override
  String get questDishes => 'Cuci piring';

  @override
  String get questSweep => 'Sapu satu ruangan';

  @override
  String get questTrash => 'Buang sampah';

  @override
  String get questFold => 'Lipat baju bersih';

  @override
  String get questFridge => 'Cek isi kulkas';

  @override
  String get prepCollect => 'Kumpulkan catatan kuliah';

  @override
  String get prepSummarise => 'Buat ringkasan tiap bab';

  @override
  String get prepExercises => 'Kerjakan latihan soal';

  @override
  String get prepRepeat => 'Ulangi bagian yang sulit';

  @override
  String get prepTools => 'Siapkan alat ujian';

  @override
  String get prepSplit => 'Pecah tugas jadi bagian kecil';

  @override
  String get prepHardest => 'Kerjakan bagian tersulit';

  @override
  String get prepContinue => 'Lanjutkan bagian berikutnya';

  @override
  String get prepCheck => 'Periksa dan perbaiki hasilnya';

  @override
  String get prepSubmit => 'Kumpulkan hasil akhirnya';

  @override
  String get prepLaundry => 'Cuci baju seminggu';

  @override
  String get prepRoom => 'Bersihkan kamar';

  @override
  String get prepShopping => 'Belanja kebutuhan minggu depan';

  @override
  String get prepBag => 'Siapkan tas untuk Senin';

  @override
  String firstReview(String date) {
    return 'Review pertamamu hari $date';
  }

  @override
  String get reviewStillCounting =>
      'Tugas yang kamu selesaikan sampai malam ini tetap dihitung.';

  @override
  String lastWeekResult(int count) {
    return 'Minggu lalu: $count tugas selesai';
  }

  @override
  String get saveTask => 'Simpan tugas';

  @override
  String get dropUnscheduled => 'Lepaskan di sini kalau harinya belum dipilih';

  @override
  String get showDayTasks => 'Tampilkan tugas hari ini';

  @override
  String get addHabit => 'Tambah habit';

  @override
  String get editHabit => 'Ubah habit';

  @override
  String get saveHabit => 'Simpan habit';

  @override
  String get habitDetail => 'Detail habit';

  @override
  String get habitMenu => 'Menu habit';

  @override
  String get habitTraining => 'Latihan';

  @override
  String get habitVow => 'Ikrar';

  @override
  String get habitTemptation => 'Godaan';

  @override
  String get habitTrainingInfo => 'Kebiasaan yang ingin diperbanyak.';

  @override
  String get habitVowInfo => 'Janji yang ditepati sesuai jadwal.';

  @override
  String get habitTemptationInfo => 'Kebiasaan yang ingin dikurangi.';

  @override
  String get habitTrainingHint => 'Tekan + saat dilakukan';

  @override
  String get habitVowHint => 'Tekan + atau − setiap jadwal';

  @override
  String get habitTemptationHint => 'Tekan − jika terlanjur';

  @override
  String habitsToday(int done, int total) {
    return 'Hari ini $done dari $total habit';
  }

  @override
  String get habitsNoneToday => 'Tidak ada yang perlu dicatat hari ini';

  @override
  String habitsLeft(int count) {
    return 'Tinggal $count lagi.';
  }

  @override
  String get habitsAllDone => 'Semua habit hari ini tercapai!';

  @override
  String get longestStreak => 'Streak terpanjang';

  @override
  String longestStreakOf(String name, int count) {
    return 'Streak terpanjang: $name, $count hari';
  }

  @override
  String longestStreakTimesOf(String name, int count) {
    return 'Streak terpanjang: $name, $count kali';
  }

  @override
  String get noStreakYet => 'Belum ada streak. Mulai dari satu hari.';

  @override
  String get habitSummary => 'Ringkasan';

  @override
  String get allHabitsDone => 'Semua habit hari itu selesai';

  @override
  String get streakWord => 'streak';

  @override
  String get cleanDays => 'hari bersih';

  @override
  String get daysInRow => 'hari beruntun';

  @override
  String get timesInRow => 'kali beruntun';

  @override
  String bestDays(int count) {
    return 'Rekor $count hari';
  }

  @override
  String bestTimes(int count) {
    return 'Rekor $count kali';
  }

  @override
  String get fillYesterday => 'Isi kemarin';

  @override
  String nextHabitDay(String day) {
    return 'Berikutnya $day';
  }

  @override
  String get noHabits => 'Belum ada habit';

  @override
  String get noHabitsPhone => 'Pilih contoh di bawah atau tekan +.';

  @override
  String get noHabitsWide => 'Pilih contoh di samping atau buat sendiri.';

  @override
  String get habitExamples => 'Contoh untuk memulai';

  @override
  String get exampleReading => 'Membaca';

  @override
  String get exampleMedicine => 'Minum obat';

  @override
  String get exampleLateNight => 'Begadang';

  @override
  String get iconAndName => 'Ikon dan nama';

  @override
  String get habitName => 'Nama habit';

  @override
  String get pickIcon => 'Pilih ikon';

  @override
  String get fieldType => 'Tipe';

  @override
  String get typeLocked => 'Tipe tidak bisa diganti setelah habit dibuat.';

  @override
  String inClass(String category, String questClass) {
    return '$category masuk ke class $questClass.';
  }

  @override
  String get fieldSchedule => 'Jadwal';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String get certainDays => 'Hari tertentu';

  @override
  String get scheduleNote => 'Hari di luar jadwal tidak memutus streak.';

  @override
  String scheduleStreakDrop(int count, int goal) {
    return 'Dengan jadwal ini, streak $count menjadi $goal.';
  }

  @override
  String toNextBonus(int count, int xp, int goal) {
    return '$count lagi ke bonus $xp XP di streak ke-$goal';
  }

  @override
  String get allBonuses => 'Semua bonus di streak ini sudah didapat.';

  @override
  String get markKept => 'Dijalankan';

  @override
  String get markClean => 'Bersih';

  @override
  String get markMissed => 'Biarkan terlewat';

  @override
  String get markSlipped => 'Terlanjur';

  @override
  String get markPending => 'Belum diisi';

  @override
  String get yesterdayUnfilled => 'Kemarin belum diisi';

  @override
  String get yesterdayFilled => 'Kemarin sudah diisi';

  @override
  String get yesterdayClean => 'Kemarin tercatat bersih';

  @override
  String get yesterdayNote => 'Bisa diisi sampai malam ini.';

  @override
  String get yesterdayFilledNote => 'Masih bisa diubah sampai malam ini.';

  @override
  String get yesterdayCleanNote => 'Tekan − kalau ternyata terlanjur.';

  @override
  String get comebackTitle => 'Bangkit lagi, hebat!';

  @override
  String get comebackBody => 'Pernah putus, sekarang jalan lagi.';

  @override
  String get streakLostTitle => 'Tidak apa-apa';

  @override
  String get streakLostBody =>
      'Rekormu tetap tersimpan. Mulai lagi pelan-pelan.';

  @override
  String get habitDeleteTitle => 'Hapus habit?';

  @override
  String get habitDeleteNote =>
      'Semua catatannya ikut terhapus. XP yang sudah didapat tetap ada.';

  @override
  String get habitDeleteConfirm => 'Hapus habit';

  @override
  String markPlus(String name) {
    return 'Catat $name';
  }

  @override
  String markMinus(String name) {
    return 'Catat $name tidak dijalankan';
  }

  @override
  String markSlip(String name) {
    return 'Catat terlanjur: $name';
  }

  @override
  String get habitsTodayTitle => 'Habit hari ini';

  @override
  String habitsCount(int done, int total) {
    return '$done dari $total';
  }

  @override
  String habitStreakInfo(String type, int count) {
    return '$type · streak $count';
  }

  @override
  String habitCleanInfo(String type, int count) {
    return '$type · $count hari bersih';
  }

  @override
  String get startSmall => 'Mulai dari satu kebiasaan kecil.';

  @override
  String get noOtherTasks => 'Tidak ada tugas lain hari ini.';

  @override
  String get orWord => 'atau';

  @override
  String get vowsUnfilled => 'Ikrar belum diisi';

  @override
  String get vowYesterday => 'Kemarin dijalankan?';

  @override
  String get vowsNote => 'Lewat dari kemarin tidak bisa diisi lagi.';

  @override
  String get dontForgetHabits => 'Jangan lupa habit hari ini';

  @override
  String get habitRecapQuestion => 'Bagaimana habitmu?';

  @override
  String habitRecapSubtitle(String range) {
    return 'Rekap $range.';
  }

  @override
  String timesCount(int count) {
    return '$count kali';
  }

  @override
  String keptOfDays(int kept, int due) {
    return '$kept dari $due hari';
  }

  @override
  String xpOfNext(int current, int needed) {
    return '$current / $needed XP';
  }

  @override
  String get chooseClass => 'Pilih Class';

  @override
  String classAtLevel(int level) {
    return 'Terbuka di level $level';
  }

  @override
  String classReady(int level) {
    return 'Kamu sudah level $level. Pilih class sesuai kebiasaanmu.';
  }

  @override
  String get classAnytime => 'Class boleh diganti kapan saja.';

  @override
  String get classPreview =>
      'Setiap class memberi bonus untuk satu jenis tugas.';

  @override
  String get classScholar => 'Kuliah dan belajar';

  @override
  String get classWarrior => 'Pekerjaan';

  @override
  String get classMonk => 'Kesehatan dan diri';

  @override
  String get classDruid => 'Hobi dan kreativitas';

  @override
  String get picked => 'Dipilih';

  @override
  String becomeClass(String name) {
    return 'Jadi $name';
  }

  @override
  String get currentClass => 'Class-mu sekarang';

  @override
  String classChosen(String name) {
    return 'Kamu sekarang $name!';
  }

  @override
  String classBonusFor(String category) {
    return 'XP untuk tugas $category';
  }

  @override
  String classBonusExample(int from, int to) {
    return 'Tugas sulit: $from XP menjadi $to XP';
  }

  @override
  String get classUnlocked => 'Terbuka: pilihan class';

  @override
  String get settings => 'Pengaturan';

  @override
  String categoryCount(int count) {
    return '$count kategori';
  }

  @override
  String get appearance => 'Tampilan';

  @override
  String get themeDevice => 'Ikuti perangkat';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get themeDeviceInfo => 'Sama dengan tema laptop atau HP-mu.';

  @override
  String get themeLightInfo => 'Biru muda dan kertas gading.';

  @override
  String get themeDarkInfo => 'Hijau giok dan arang lembut.';

  @override
  String get themeInstant => 'Langsung berubah saat dipilih.';

  @override
  String get themeThisDevice => 'Hanya berlaku di perangkat ini.';

  @override
  String get accountAndSync => 'Akun dan Sinkronisasi';

  @override
  String get aboutApp => 'Tentang Aplikasi';

  @override
  String versionLabel(String version) {
    return 'Versi $version';
  }

  @override
  String get recordDays => 'rekor hari';

  @override
  String xpToLevel(int level) {
    return 'XP ke level $level';
  }

  @override
  String questsLeft(int count) {
    return '$count tugas lagi untuk bonus XP dan Api semangat.';
  }

  @override
  String get questsMet =>
      'Tercapai! Bonus XP dan Api semangat sudah kamu dapat.';

  @override
  String get syncedInfo => 'Data di Android dan web sudah sama.';

  @override
  String get syncedNow => 'Terakhir sinkron: baru saja.';

  @override
  String get syncingInfo => 'Perubahan terbaru sedang dikirim dan diambil.';

  @override
  String get offlineInfo =>
      'Tetap bisa dipakai. Perubahan terkirim sendiri saat internet kembali.';

  @override
  String get waitingToSend => 'Menunggu dikirim';

  @override
  String andMore(int count) {
    return 'dan $count lainnya';
  }

  @override
  String get onlyYouTitle => 'Hanya kamu yang bisa melihat';

  @override
  String get onlyYouBody => 'Data tiap akun disimpan terpisah.';

  @override
  String unsentTitle(int count) {
    return '$count perubahan belum tersimpan di server';
  }

  @override
  String get unsentBody =>
      'Kalau keluar sekarang, perubahan itu hilang. Sambungkan internet dulu.';

  @override
  String get kindTask => 'Tugas';

  @override
  String get kindCategory => 'Kategori';

  @override
  String get kindHabit => 'Habit';

  @override
  String get kindQuestline => 'Questline';

  @override
  String changeAdded(String kind, String name) {
    return '$kind baru: $name';
  }

  @override
  String changeEdited(String kind, String name) {
    return '$kind diubah: $name';
  }

  @override
  String changeRemoved(String kind) {
    return '$kind dihapus';
  }

  @override
  String changeDone(String name) {
    return '$name selesai';
  }

  @override
  String changeHabitKept(String name) {
    return '$name dijalankan';
  }

  @override
  String changeHabitLog(String name) {
    return 'Catatan habit: $name';
  }

  @override
  String get changeHabitCleared => 'Catatan habit dibatalkan';

  @override
  String changeClass(String name) {
    return 'Class diganti ke $name';
  }

  @override
  String get changeReview => 'Bonus Review Minggu';

  @override
  String get changeOther => 'Perubahan lain';

  @override
  String get aboutLead => 'Ubah daftar tugasmu menjadi petualangan.';

  @override
  String get aboutBody =>
      'Rencanakan minggumu, selesaikan quest, dan lihat karaktermu tumbuh setiap hari.';

  @override
  String get madeBy => 'Dibuat oleh';

  @override
  String get webVersion => 'Versi web';

  @override
  String get sourceCode => 'Kode sumber';

  @override
  String get licences => 'Lisensi komponen';

  @override
  String get madeWith => 'Dibuat dengan Flutter';

  @override
  String get continueOnWeb => 'Lanjutkan di web';

  @override
  String get open => 'Buka';

  @override
  String get copyAddress => 'Salin alamat';

  @override
  String get addressCopied => 'Alamatnya sudah disalin.';

  @override
  String openFailed(String address) {
    return 'Browser tidak bisa dibuka. Alamatnya: $address';
  }

  @override
  String get missed => 'Terlewat';

  @override
  String get missedQuestion => 'Sudah tidak bisa dikumpulkan?';

  @override
  String get markedMissed => 'Dibiarkan terlewat';

  @override
  String missedSince(String date) {
    return 'terlewat, $date';
  }

  @override
  String countMissed(int count) {
    return '$count terlewat';
  }

  @override
  String get missedNote => 'Terlewat: tetap tercatat, tidak ditanyakan lagi.';

  @override
  String get nothingWaitingTitle => 'Tidak ada tugas yang menunggu';

  @override
  String get iconLabel => 'Ikon';

  @override
  String get iconTitle => 'Ikon questline';

  @override
  String get iconInfo => 'Tampil di setiap tugas dari questline ini.';

  @override
  String get iconExample => 'Revisi bab 1';

  @override
  String get iconExampleInfo => 'Contoh di kartu tugas';

  @override
  String get useIcon => 'Pakai ikon ini';

  @override
  String get iconMap => 'Peta';

  @override
  String get iconBook => 'Buku terbuka';

  @override
  String get iconSchool => 'Topi wisuda';

  @override
  String get iconWork => 'Tas kerja';

  @override
  String get iconRocket => 'Roket';

  @override
  String get iconFlag => 'Bendera';

  @override
  String get iconStar => 'Bintang';

  @override
  String get iconHeart => 'Hati';

  @override
  String get iconHome => 'Rumah';

  @override
  String get iconCode => 'Kode';

  @override
  String get iconBrush => 'Kuas';

  @override
  String get iconMusic => 'Not musik';

  @override
  String get iconCamera => 'Kamera';

  @override
  String get iconSend => 'Pesawat kertas';

  @override
  String get iconDumbbell => 'Dumbel';

  @override
  String get iconCompass => 'Kompas';

  @override
  String get iconTrophy => 'Piala';

  @override
  String get iconLeaf => 'Daun';

  @override
  String questlineBadge(String name) {
    return 'Questline $name';
  }

  @override
  String get fillingNow => 'Sedang diisi';

  @override
  String get notFilled => 'Belum diisi';

  @override
  String get dueSoon => 'Tenggat terdekat';

  @override
  String get dueSoonShort => 'Tenggat dekat';

  @override
  String get nextUpShort => 'Berikutnya';

  @override
  String daysLate(int count) {
    return 'terlambat $count hari';
  }

  @override
  String countNotDone(int count) {
    return '$count belum';
  }

  @override
  String get fillWhenNear => 'Isi setelah bagian sebelumnya hampir selesai.';

  @override
  String get percentDoneLabel => 'selesai';

  @override
  String get dueThisWeek => 'Tenggat minggu ini';

  @override
  String lateSince(String date) {
    return 'terlambat, $date';
  }

  @override
  String get pickWhich => 'Mau mengerjakan yang mana minggu ini?';

  @override
  String get pickWhichShort => 'Mau mengerjakan yang mana?';

  @override
  String lateCount(int count) {
    return '$count terlambat';
  }

  @override
  String dueWeekCount(int count) {
    return '$count tenggat minggu ini';
  }

  @override
  String pickUpTo(int max, int count) {
    return 'Pilih sampai $max fokus. $count sudah dipilih.';
  }

  @override
  String get fromLastWeek => 'dari minggu lalu';

  @override
  String focusPicked(int count, int max) {
    return '$count dari $max dipilih';
  }

  @override
  String get homeLogo => 'Ke halaman home';

  @override
  String get homeFeatures => 'Fitur';

  @override
  String get homeAbout => 'Tentang';

  @override
  String get homeHeroTitle => 'Ubah daftar tugasmu\nmenjadi petualangan';

  @override
  String get homeHeroSubtitle =>
      'Rencanakan minggumu, selesaikan quest,\ndan lihat karaktermu tumbuh setiap hari.';

  @override
  String get homeStart => 'Mulai gratis';

  @override
  String get homeOneAccount => 'Satu akun untuk Android dan web';

  @override
  String get homeAppPicture => 'Tampilan halaman Hari Ini di web';

  @override
  String get homeSectionTitle => 'Dari rencana sampai naik level';

  @override
  String get homeSectionSubtitle =>
      'Lima cara RN Quest Log membantumu menyelesaikan pekerjaan.';

  @override
  String get intro1Title => 'Selesaikan yang penting';

  @override
  String get intro1Text =>
      'Catat tugasmu, pilih fokus hari ini,\nlalu bereskan satu per satu.';

  @override
  String get intro2Title => 'Rencanakan minggumu';

  @override
  String get intro2Text =>
      'Bingung mulai dari mana?\nKami bantu susun rencananya.';

  @override
  String get intro3Title => 'Pecah pekerjaan besar';

  @override
  String get intro3Text =>
      'Ubah project besar jadi langkah kecil\nyang bisa selesai hari ini.';

  @override
  String get intro4Title => 'Naik level';

  @override
  String get intro4Text =>
      'Selesaikan tugas dan jaga kebiasaan,\nkaraktermu ikut berkembang.';

  @override
  String get intro5Title => 'Satu akun, di mana saja';

  @override
  String get intro5Text =>
      'Data tersinkron di Android dan web.\nTiap akun punya datanya sendiri.';

  @override
  String get introFocusTitle => 'Fokus hari ini';

  @override
  String get introFocusLeft => 'Tinggal 1 tugas lagi';

  @override
  String get introTaskReport => 'Kirim laporan';

  @override
  String get introTaskBill => 'Bayar tagihan internet';

  @override
  String get introTaskBackground => 'Tulis latar belakang';

  @override
  String get introTaskGroceries => 'Belanja bulanan';

  @override
  String get introTaskPapers => 'Cari 5 jurnal';

  @override
  String get introThisWeek => 'Minggu ini';

  @override
  String get introThesis => 'Skripsi';

  @override
  String get introBigWork => 'Pekerjaan besar';

  @override
  String get introFlameDays => 'hari Api';

  @override
  String get introTraining => 'Latihan';

  @override
  String get introRecordDays => 'rekor hari';

  @override
  String get introSeparate => 'Data tiap akun terpisah';

  @override
  String get homeReadyTitle => 'Siap memulai petualanganmu?';

  @override
  String get homeReadySubtitle =>
      'Buat karaktermu, lalu selesaikan quest pertamamu hari ini.';

  @override
  String get homeHaveAccount => 'Sudah punya akun?';

  @override
  String get homeBuiltWith => 'Dibuat dengan Flutter';

  @override
  String get homeSource => 'Kode sumber di GitHub';

  @override
  String introChapter(int number) {
    return 'Bab $number';
  }

  @override
  String introTaskCount(int count) {
    return '$count tugas';
  }

  @override
  String introOnly(String name) {
    return 'Hanya $name';
  }

  @override
  String homeMadeBy(String name) {
    return 'Dibuat oleh $name';
  }

  @override
  String get reminderPageTitle => 'Pengingat';

  @override
  String get reminderAsk => 'Mau kami ingatkan?';

  @override
  String get reminderWhy1 => 'Supaya rencana dan Daily Quest-mu';

  @override
  String get reminderWhy2 => 'tidak terlewat.';

  @override
  String get reminderPlan => 'Rencana pagi';

  @override
  String reminderDailyAt(String time) {
    return 'Tiap hari $time';
  }

  @override
  String reminderSundayAt(String time) {
    return 'Minggu $time';
  }

  @override
  String get reminderQuiet => 'Kalau sudah selesai, kami tidak mengganggumu.';

  @override
  String get reminderChangeLater => 'Jamnya bisa diubah di Pengaturan.';

  @override
  String get reminderEnable => 'Nyalakan pengingat';

  @override
  String get reminderNotNow => 'Nanti saja';

  @override
  String get notifications => 'Notifikasi';

  @override
  String notificationsOnCount(int count) {
    return '$count pengingat menyala';
  }

  @override
  String get notificationsOff => 'Mati';

  @override
  String get reminderDaily => 'Tiap hari';

  @override
  String get reminderIfNotDone => 'Kalau belum selesai';

  @override
  String get reminderEverySunday => 'Tiap hari Minggu';

  @override
  String get notificationsHint => 'Ketuk jamnya untuk mengubah.';

  @override
  String get notificationsLocal => 'Hanya berlaku di HP ini.';

  @override
  String get notificationsBlocked => 'Izin notifikasi untuk aplikasi ini mati.';

  @override
  String get openPhoneSettings => 'Buka pengaturan HP';

  @override
  String changeTimeOf(String name) {
    return 'Ubah jam $name';
  }

  @override
  String get planReminderTitle => 'Rencanakan harimu';

  @override
  String get planReminderBody1 => 'Hindari panik dikejar tenggat sore nanti.';

  @override
  String get planReminderBody2 => 'Selesai lebih awal, malammu bisa santai.';

  @override
  String get planReminderBody3 =>
      'Lewati bingung \"mulai dari mana\" hari ini.';

  @override
  String get questReminderTitle => 'Daily Quest belum selesai';

  @override
  String get questReminderBody =>
      'Selesaikan sebelum hari berganti untuk bonus +30 XP.';

  @override
  String get reviewReminderTitle => 'Saatnya Review Minggu';

  @override
  String get reviewReminderBody1 => 'Sejauh apa kamu melangkah minggu ini?';

  @override
  String get reviewReminderBody2 =>
      'Quest mana yang paling membanggakan minggu ini?';

  @override
  String get reviewReminderBody3 =>
      'Penasaran berapa quest yang kamu taklukkan?';

  @override
  String get eggBalloonTitle => 'Balon Peta Tersesat';

  @override
  String get eggBalloonStory =>
      'Seorang pembuat peta berbaju hijau kehilangan balonnya. Ia berterima kasih dan memberimu sebuah gelar.';

  @override
  String eggTitleBadge(String name) {
    return 'Gelar: $name';
  }

  @override
  String get eggTitleName => 'Sahabat Peta';

  @override
  String get eggTapClose => 'Ketuk di mana saja untuk menutup';

  @override
  String get eggClickClose => 'Klik di mana saja untuk menutup';

  @override
  String introPage(int page, int count) {
    return 'Halaman $page dari $count';
  }

  @override
  String welcomeHello(String name) {
    return 'Halo, $name!';
  }

  @override
  String get welcomeHelloPlain => 'Halo!';

  @override
  String get welcomeStory =>
      'Kamu mulai sebagai Novice.\nSelesaikan tugas untuk naik level.';

  @override
  String get welcomeWhere => 'Mau mulai dari mana?';

  @override
  String get welcomePlanTitle => 'Rencanakan hari ini';

  @override
  String get welcomePlanText => 'Tulis tugasmu, lalu pilih fokusnya.';

  @override
  String get welcomeBoardText => 'Belum ada ide? Pilih quest ringan.';

  @override
  String get hintGotIt => 'Mengerti';

  @override
  String get hintDailyText =>
      'Selesaikan 3 tugas hari ini untuk bonus 30 XP dan menjaga Api semangat.';

  @override
  String hintDailyProgress(int done) {
    return '$done dari 3 tugas';
  }

  @override
  String get hintSwipeTitle => 'Geser untuk hapus';

  @override
  String get hintSwipeText => 'Geser tugas ke kiri untuk menghapusnya.';

  @override
  String get hintSwipeBefore => 'Salah geser? Ketuk ';

  @override
  String get hintSwipeAfter => ' yang muncul di bawah.';

  @override
  String get hintQuestlineText =>
      'Kumpulan tugas untuk satu tujuan.\nAda dua bentuk yang bisa dipilih:';

  @override
  String get hintStagedInfo => 'Untuk tahap berurutan';

  @override
  String get hintListInfo => 'Untuk kelompok bebas';

  @override
  String get hintHabitTitle => 'Tiga jenis habit';

  @override
  String get hintHabitText => 'Jenisnya menentukan tombol yang kamu tekan.';

  @override
  String get hintHabitTraining => 'Tekan + saat kamu melakukannya';

  @override
  String get hintHabitVow => '+ kalau ditepati, − kalau tidak';

  @override
  String get hintHabitTemptation => 'Tekan − saat kamu tergoda';

  @override
  String get hintClassText =>
      'Class memberi bonus XP 20% untuk tugas yang kategorinya sesuai. Boleh diganti kapan saja.';

  @override
  String hintClassTask(String category) {
    return 'Tugas $category, sulit';
  }

  @override
  String get hintMoveTitle => 'Pindahkan tugas';

  @override
  String get hintMovePhone =>
      'Tekan dan tahan tugas, lalu seret ke hari lain. Lepas di Belum dijadwalkan kalau harinya belum pasti.';

  @override
  String get hintMoveWide =>
      'Seret tugas ke hari lain. Lepas di Belum dijadwalkan kalau harinya belum pasti.';

  @override
  String get hintMissedTitle => 'Tugas Terlewat';

  @override
  String get hintMissedText =>
      'Sudah tidak bisa dikumpulkan? Nyalakan Terlewat. Tugasnya tetap tercatat, tetapi tidak ditanyakan lagi.';

  @override
  String get hintMissedExample => 'Laporan lab';

  @override
  String get hintMissedDue => 'tenggat kemarin';

  @override
  String get hintMissedDone => 'terlewat';

  @override
  String get hintMissedFooter => 'Berubah pikiran? Matikan saja.';

  @override
  String get hintsRow => 'Petunjuk';

  @override
  String get hintsReplay => 'Ulangi';

  @override
  String get hintsReplayed => 'Petunjuk akan muncul lagi.';
}
