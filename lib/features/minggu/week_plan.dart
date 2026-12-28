import '../../core/time/dates.dart';
import '../tugas/task.dart';
import '../tugas/today_plan.dart';

/// Tugas satu hari di layar Minggu.
class DayPlan {
  const DayPlan(this.day, this.open, this.done, [this.missed = const []]);

  final DateTime day;
  final List<Task> open;
  final List<Task> done;

  final List<Task> missed;

  List<Task> get all => [...open, ...done, ...missed];
}

/// Isi satu minggu, dari Senin sampai Minggu.
class WeekPlan {
  const WeekPlan._({
    required this.monday,
    required this.focus,
    required this.days,
    required this.unscheduled,
  });

  factory WeekPlan.of(List<Task> tasks, DateTime monday, DateTime today) {
    // Hari ini memakai pembagian yang sama dengan layar Hari Ini, jadi
    // angkanya selalu cocok, termasuk yang terlambat.
    final now = TodayPlan.of(tasks, today);

    DayPlan dayPlan(DateTime day) {
      if (day == today) {
        final all = [...now.focus, ...now.overdue, ...now.others, ...now.done];
        return DayPlan(
          day,
          [...all.where((task) => !task.isDone)],
          [...all.where((task) => task.isDone)],
          [...tasks.where((task) => task.isMissed && task.weekDay == day)],
        );
      }
      final all = tasks.where((task) => task.weekDay == day);
      return DayPlan(
        day,
        stableSorted(all.where((task) => task.isOpen), _byPriority),
        [...all.where((task) => task.isDone)],
        [...all.where((task) => task.isMissed)],
      );
    }

    // Hanya yang memang direncanakan untuk minggu ini tetapi harinya belum
    // dipilih. Yang tanpa minggu tetap ada di questline, Cari, dan layar
    // perencanaan.
    bool isUnscheduled(Task task) =>
        task.isOpen && task.plannedDate == null && task.plannedWeek == monday;

    return WeekPlan._(
      monday: monday,
      focus: [...tasks.where((task) => task.focusWeek == monday)],
      days: [for (var i = 0; i < 7; i++) dayPlan(addDays(monday, i))],
      unscheduled: [...tasks.where(isUnscheduled)],
    );
  }

  final DateTime monday;

  /// Paling banyak lima, tetapi bisa lebih kalau dua perangkat memilih saat
  /// sama-sama offline. Yang sudah selesai tetap di sini.
  final List<Task> focus;
  final List<DayPlan> days;

  /// Belum punya hari.
  final List<Task> unscheduled;

  int get focusDone => focus.where((task) => task.isDone).length;
}

int _byPriority(Task a, Task b) =>
    (b.priority?.index ?? -1).compareTo(a.priority?.index ?? -1);

extension WeekTask on Task {
  /// Hari tempat tugas ini tampil di layar Minggu: hari rencananya, atau hari
  /// selesainya kalau tidak pernah direncanakan. Dengan begitu tugas yang
  /// dicentang tidak berpindah baris. Yang terlewat tanpa hari rencana tampil
  /// di hari tenggatnya.
  DateTime? get weekDay => plannedDate ?? (isMissed ? dueDate : completedDay);

  bool isInWeek(DateTime monday) =>
      plannedWeek == monday ||
      switch (plannedDate) {
        final day? => mondayOf(day) == monday,
        null => false,
      };
}

/// Belum selesai, padahal direncanakan sebelum minggu [monday].
List<Task> leftoversBefore(List<Task> tasks, DateTime monday) => [
  for (final task in tasks)
    if (task.isOpen &&
        ((task.plannedDate ?? task.plannedWeek)?.isBefore(monday) ?? false))
      task,
];

/// Selesai di minggu [monday], yang terbaru di atas.
List<Task> finishedIn(List<Task> tasks, DateTime monday) => stableSorted(
  tasks.where(
    (task) => switch (task.completedDay) {
      final day? => mondayOf(day) == monday,
      null => false,
    },
  ),
  (a, b) => b.completedAt!.compareTo(a.completedAt!),
);

/// Yang bisa dipilih menjadi fokus minggu [monday]: fokus yang sudah ada, lalu
/// tugas minggu itu, lalu yang belum punya hari. Tenggat terdekat lebih dulu.
List<Task> focusChoices(List<Task> tasks, DateTime monday) {
  int rank(Task task) => task.focusWeek == monday
      ? 0
      : task.isInWeek(monday)
      ? 1
      : 2;
  final never = DateTime(9999);
  return stableSorted(
    tasks.where(
      (task) =>
          !task.isMissed &&
          (task.focusWeek == monday ||
              !task.isDone &&
                  (task.isInWeek(monday) ||
                      task.plannedDate == null &&
                          task.plannedWeek == null &&
                          !task.waitsInQuestline)),
    ),
    (a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0
          ? byRank
          : (a.dueDate ?? never).compareTo(b.dueDate ?? never);
    },
  );
}

/// Tugas biasa yang tenggatnya paling lambat hari Minggu di minggu [monday],
/// termasuk yang sudah terlambat. Yang tenggatnya paling lama di atas.
List<Task> dueInWeek(List<Task> tasks, DateTime monday) {
  final sunday = addDays(monday, 6);
  return stableSorted(
    tasks.where(
      (task) =>
          task.questlineId == null &&
          task.isOpen &&
          (task.dueDate?.isAfter(sunday) == false),
    ),
    (a, b) => a.dueDate!.compareTo(b.dueDate!),
  );
}

/// Sisa pilihan fokus. Tugas questline dipilih lewat questline-nya, kecuali
/// yang sudah tersimpan sebagai fokus sendiri.
List<Task> otherChoices(List<Task> tasks, DateTime monday) {
  final due = {for (final task in dueInWeek(tasks, monday)) task.id};
  return [
    for (final task in focusChoices(tasks, monday))
      if (!due.contains(task.id) &&
          (task.questlineId == null || task.focusWeek == monday))
        task,
  ];
}

/// Yang disebar ke hari di langkah ketiga. Tugas questline hanya ikut kalau
/// sudah masuk minggu itu atau menjadi fokus.
List<Task> spreadTasks(List<Task> tasks, DateTime monday) => [
  for (final task in focusChoices(tasks, monday))
    if (task.isOpen &&
        (task.questlineId == null ||
            task.isInWeek(monday) ||
            task.focusWeek == monday))
      task,
];

/// Centang di bawah questline yang dipilih: yang masuk ke minggu itu, dan yang
/// dikembalikan. [ticks] hanya berisi yang diubah pengguna.
({List<String> take, List<String> drop}) tickChanges(
  Iterable<Task> tasks,
  Map<String, bool> ticks,
  DateTime monday,
) {
  final take = <String>[];
  final drop = <String>[];
  for (final task in tasks) {
    final inWeek = task.isInWeek(monday);
    final wanted = ticks[task.id] ?? inWeek;
    if (wanted == inWeek) continue;
    (wanted ? take : drop).add(task.id);
  }
  return (take: take, drop: drop);
}

/// Hari review pertama akun yang dibuat pada [signedUp], yaitu hari Minggu di
/// minggu pendaftarannya. Yang mendaftar di hari Minggu mulai minggu depannya,
/// karena belum ada yang bisa ditinjau. `null` kalau tanggalnya tidak diketahui.
DateTime? firstReviewOn(DateTime? signedUp) => signedUp == null
    ? null
    : addDays(
        dateOnly(signedUp),
        signedUp.weekday == DateTime.sunday ? 7 : 7 - signedUp.weekday,
      );

/// Minggu yang bisa direview hari ini. Di hari Minggu, minggu yang sedang
/// berjalan. Di hari lain, minggu lalu, sampai digantikan hari Minggu nanti.
DateTime reviewedWeek(DateTime today) => today.weekday == DateTime.sunday
    ? mondayOf(today)
    : addDays(mondayOf(today), -7);

/// Minggu yang dibuka tombol Review saat melihat minggu [viewed]. `null` kalau
/// tombolnya tidak ada: minggu yang belum dijalani, atau yang sudah tergantikan.
DateTime? reviewWeekFor(DateTime viewed, DateTime today) {
  final target = reviewedWeek(today);
  return viewed == mondayOf(today) || viewed == target ? target : null;
}

/// Yang perlu diputuskan saat mereview minggu [monday]: semua yang direncanakan
/// sampai akhir minggu itu dan belum selesai. Selama masih hari Minggu, tugas
/// untuk hari itu belum ikut, karena masih bisa dikerjakan.
List<Task> pendingInReview(List<Task> tasks, DateTime monday, DateTime today) =>
    [
      for (final task in leftoversBefore(tasks, addDays(monday, 7)))
        if (task.plannedDate != today) task,
    ];
