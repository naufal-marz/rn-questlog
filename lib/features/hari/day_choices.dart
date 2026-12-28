import '../../core/time/dates.dart';
import '../minggu/week_plan.dart';
import '../questline/questline_view.dart';
import '../tugas/task.dart';

/// Sisa kemarin: direncanakan sebelum hari [day], atau tenggatnya sudah lewat
/// dan belum punya hari.
List<Task> yesterdayLeftovers(List<Task> tasks, DateTime day) => [
  for (final task in tasks)
    if (task.isOpen &&
        ((task.plannedDate ?? task.dueDate)?.isBefore(day) ?? false))
      task,
];

/// Tugas yang ditawarkan di langkah kedua Rencanakan Hari Ini.
class DayChoices {
  const DayChoices._(this.week, this.dueSoon, this.unscheduled);

  factory DayChoices.of(
    List<Task> tasks,
    DateTime day, {
    List<QuestlineView> quests = const [],
  }) {
    final monday = mondayOf(day);
    final soon = addDays(day, 4);
    final late = {for (final task in yesterdayLeftovers(tasks, day)) task.id};
    // Langkah berikutnya dari questline yang menjadi fokus minggu ini.
    final steps = {
      for (final view in focusQuests(quests, monday)) ?view.next?.id,
    };

    bool isInWeek(Task task) =>
        task.plannedWeek == monday ||
        steps.contains(task.id) && task.plannedDate == null ||
        switch (task.plannedDate) {
          final date? => date == day || mondayOf(date) == monday,
          null => false,
        };
    bool isDueSoon(Task task) => task.dueDate?.isBefore(soon) ?? false;

    final week = <Task>[];
    final dueSoon = <Task>[];
    final unscheduled = <Task>[];
    for (final task in tasks) {
      if (!task.isOpen || late.contains(task.id)) continue;
      if (isInWeek(task)) {
        week.add(task);
      } else if (isDueSoon(task)) {
        dueSoon.add(task);
      } else if (task.plannedDate == null &&
          !(task.plannedWeek?.isAfter(monday) ?? false) &&
          !task.waitsInQuestline) {
        unscheduled.add(task);
      }
    }
    int rank(Task task) => task.plannedDate == day
        ? 0
        : task.plannedDate == null
        ? 1
        : 2 + task.plannedDate!.weekday;
    final order = {for (final (i, task) in tasks.indexed) task.id: i};
    int byOrder(Task a, Task b) => order[a.id]!.compareTo(order[b.id]!);
    week.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : byOrder(a, b);
    });
    dueSoon.sort((a, b) {
      final byDue = a.dueDate!.compareTo(b.dueDate!);
      return byDue != 0 ? byDue : byOrder(a, b);
    });
    return DayChoices._(week, dueSoon, unscheduled);
  }

  /// Rencana minggu ini: yang untuk hari ini di atas, lalu yang belum punya
  /// hari, lalu yang untuk hari berikutnya.
  final List<Task> week;

  /// Tenggatnya paling lama tiga hari lagi, tetapi belum masuk rencana.
  final List<Task> dueSoon;
  final List<Task> unscheduled;

  bool get isEmpty => week.isEmpty && dueSoon.isEmpty && unscheduled.isEmpty;
  Iterable<Task> get all => [...week, ...dueSoon, ...unscheduled];
}

/// Minggu [monday] sudah punya fokus atau tugas. Fokusnya boleh kosong, jadi
/// minggu yang sudah berisi tugas dianggap sudah direncanakan.
bool isWeekPlanned(
  List<Task> tasks,
  List<QuestlineView>? quests,
  DateTime monday,
) =>
    tasks.any((task) => task.focusWeek == monday || task.isInWeek(monday)) ||
    focusQuests(quests, monday).isNotEmpty;
