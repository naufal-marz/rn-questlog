import '../../core/time/dates.dart';
import '../tugas/task.dart';
import '../tugas/today_plan.dart';

/// Tugas satu hari di layar Minggu.
class DayPlan {
  const DayPlan(this.day, this.open, this.done);

  final DateTime day;
  final List<Task> open;
  final List<Task> done;

  List<Task> get all => [...open, ...done];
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
    final thisWeek = mondayOf(today);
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
        );
      }
      final all = tasks.where((task) => task.weekDay == day);
      return DayPlan(
        day,
        stableSorted(all.where((task) => !task.isDone), _byPriority),
        [...all.where((task) => task.isDone)],
      );
    }

    bool isUnscheduled(Task task) {
      if (task.isDone || task.plannedDate != null || task.waitsInQuestline) {
        return false;
      }
      final week = task.plannedWeek;
      if (monday.isBefore(thisWeek)) return week == monday;
      // Yang tertinggal dari minggu lalu ikut tampil di minggu ini.
      return week == null ||
          week == monday ||
          (monday == thisWeek && week.isBefore(monday));
    }

    return WeekPlan._(
      monday: monday,
      focus: [...tasks.where((task) => task.focusWeek == monday)],
      days: [for (var i = 0; i < 7; i++) dayPlan(addDays(monday, i))],
      unscheduled: stableSorted(
        tasks.where(isUnscheduled),
        // Yang memang untuk minggu ini lebih dulu.
        (a, b) => _order(a.plannedWeek == null, b.plannedWeek == null),
      ),
    );
  }

  final DateTime monday;

  /// Paling banyak tiga, tetapi bisa lebih kalau dua perangkat memilih saat
  /// sama-sama offline. Yang sudah selesai tetap di sini.
  final List<Task> focus;
  final List<DayPlan> days;

  /// Belum punya hari.
  final List<Task> unscheduled;

  int get focusDone => focus.where((task) => task.isDone).length;
}

int _byPriority(Task a, Task b) =>
    (b.priority?.index ?? -1).compareTo(a.priority?.index ?? -1);

int _order(bool a, bool b) => (a ? 1 : 0) - (b ? 1 : 0);

extension WeekTask on Task {
  /// Hari tempat tugas ini tampil di layar Minggu: hari rencananya, atau hari
  /// selesainya kalau tidak pernah direncanakan. Dengan begitu tugas yang
  /// dicentang tidak berpindah baris.
  DateTime? get weekDay => plannedDate ?? completedDay;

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
    if (!task.isDone &&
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
          task.focusWeek == monday ||
          !task.isDone &&
              (task.isInWeek(monday) ||
                  task.plannedDate == null &&
                      task.plannedWeek == null &&
                      !task.waitsInQuestline),
    ),
    (a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0
          ? byRank
          : (a.dueDate ?? never).compareTo(b.dueDate ?? never);
    },
  );
}

/// Minggu yang direview dari minggu [viewed]. Setiap Senin, yang direview
/// adalah minggu lalu. `null` kalau minggunya belum dijalani, atau sudah lewat.
DateTime? reviewWeekFor(DateTime viewed, DateTime today) {
  final thisWeek = mondayOf(today);
  final lastWeek = addDays(thisWeek, -7);
  if (today.weekday == DateTime.monday) {
    return viewed == thisWeek || viewed == lastWeek ? lastWeek : null;
  }
  return viewed == thisWeek ? thisWeek : null;
}
