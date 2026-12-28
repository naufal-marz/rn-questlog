import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/time/current_day.dart';
import 'task.dart';
import 'task_repository.dart';

/// Tugas satu hari, sudah dibagi sesuai bagian di layar Hari Ini. Satu tugas
/// hanya muncul di satu bagian.
class TodayPlan {
  const TodayPlan._({
    required this.focus,
    required this.overdue,
    required this.others,
    required this.done,
  });

  factory TodayPlan.of(List<Task> tasks, DateTime day) {
    bool isFocus(Task task) =>
        task.focusDate == day && !(task.plannedDate?.isAfter(day) ?? false);

    // Dua perangkat yang sama-sama offline bisa memilih fokus berbeda, jadi
    // setelah sinkron jumlahnya mungkin lebih dari batas.
    // Yang terlewat tidak tampil di Hari Ini, termasuk di tempat fokusnya.
    final shown = tasks.where((task) => !task.isMissed);

    final focus = stableSorted(
      shown.where(isFocus),
      (a, b) => (a.focusOrder ?? 9).compareTo(b.focusOrder ?? 9),
    ).take(maxFocus).toList();
    final focusIds = {for (final task in focus) task.id};
    final rest = shown.where((task) => !focusIds.contains(task.id));
    final open = rest.where((task) => !task.isDone).toList();

    return TodayPlan._(
      focus: focus,
      overdue: stableSorted(
        open.where((task) => task.lateSince(day) != null),
        (a, b) => a.lateSince(day)!.compareTo(b.lateSince(day)!),
      ),
      others: stableSorted(
        open.where(
          (task) =>
              task.lateSince(day) == null &&
              (task.plannedDate == day || task.dueDate == day || isFocus(task)),
        ),
        (a, b) => (b.priority?.index ?? -1).compareTo(a.priority?.index ?? -1),
      ),
      done: stableSorted(
        rest.where((task) => task.completedDay == day),
        (a, b) => b.completedAt!.compareTo(a.completedAt!),
      ),
    );
  }

  /// Paling banyak [maxFocus]. Yang sudah selesai tetap di sini.
  final List<Task> focus;

  /// Yang paling lama terlambat di atas.
  final List<Task> overdue;

  /// Prioritas tinggi di atas, lalu sesuai urutan dicatat.
  final List<Task> others;

  /// Yang diselesaikan hari ini, selain fokus. Terbaru di atas.
  final List<Task> done;

  /// Semua yang bisa menjadi fokus hari ini.
  List<Task> get focusChoices => [...focus, ...overdue, ...others];

  /// [ids] tanpa tugas yang sementara itu dihapus atau dipindah ke hari lain.
  List<String> pickedFocus(List<String> ids) {
    final available = {for (final task in focusChoices) task.id};
    return [...ids.where(available.contains)];
  }

  /// Tidak ada lagi yang perlu dikerjakan atau dipilih.
  bool get isEmpty => focus.isEmpty && overdue.isEmpty && others.isEmpty;
}

/// Mengurutkan tanpa mengacak yang nilainya sama. `List.sort` tidak menjamin
/// itu.
List<Task> stableSorted(
  Iterable<Task> tasks,
  int Function(Task a, Task b) compare,
) {
  final indexed = tasks.indexed.toList()
    ..sort((a, b) {
      final order = compare(a.$2, b.$2);
      return order != 0 ? order : a.$1.compareTo(b.$1);
    });
  return [for (final (_, task) in indexed) task];
}

extension Lateness on Task {
  /// Sejak hari apa tugas ini terlambat: tenggatnya, atau hari dikerjakannya
  /// kalau itu yang sudah lewat. `null` kalau tidak terlambat pada [day].
  DateTime? lateSince(DateTime day) {
    if (!isOpen) return null;
    for (final date in [dueDate, plannedDate]) {
      if (date != null && date.isBefore(day)) return date;
    }
    return null;
  }
}

final todayPlanProvider = Provider.autoDispose<AsyncValue<TodayPlan>>((ref) {
  final day = ref.watch(currentDayProvider);
  return ref.watch(tasksProvider).whenData((tasks) => TodayPlan.of(tasks, day));
});
