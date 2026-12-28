import 'dart:math' as math;

import '../tugas/task.dart';
import 'questline.dart';

/// Satu milestone atau kelompok beserta tugasnya.
class SectionView {
  const SectionView(this.section, this.tasks);

  /// Kosong untuk tugas yang tidak masuk milestone atau kelompok mana pun.
  final QuestlineSection? section;
  final List<Task> tasks;

  int get done => tasks.where((task) => task.isDone).length;

  /// Tidak ada lagi yang menunggu. Yang terlewat tidak menahan milestone.
  bool get isFinished => tasks.isNotEmpty && !tasks.any((task) => task.isOpen);
}

/// Questline beserta tugasnya, dan apa yang perlu dikerjakan berikutnya.
class QuestlineView {
  QuestlineView(this.questline, Iterable<Task> all)
    : sections = _split(questline, all);

  final Questline questline;

  /// Sesuai urutannya. Tugas tanpa milestone ada di paling bawah.
  final List<SectionView> sections;

  static List<SectionView> _split(Questline questline, Iterable<Task> all) {
    final mine = [
      for (final task in all)
        if (task.questlineId == questline.id) task,
    ];
    final order = {for (final (i, task) in mine.indexed) task.id: i};
    mine.sort((a, b) {
      final byPosition = a.position.compareTo(b.position);
      return byPosition != 0
          ? byPosition
          : order[a.id]!.compareTo(order[b.id]!);
    });
    final known = {for (final section in questline.sections) section.id};
    final loose = [
      for (final task in mine)
        if (!known.contains(task.sectionId)) task,
    ];
    return [
      for (final section in questline.sections)
        SectionView(section, [
          for (final task in mine)
            if (task.sectionId == section.id) task,
        ]),
      if (loose.isNotEmpty) SectionView(null, loose),
    ];
  }

  Iterable<Task> get tasks => sections.expand((section) => section.tasks);
  int get total => tasks.length;
  int get done => tasks.where((task) => task.isDone).length;

  /// Tetap dihitung belum selesai di persennya.
  int get missed => tasks.where((task) => task.isMissed).length;
  double get progress => total == 0 ? 0 : done / total;

  /// 100 hanya kalau semuanya memang selesai.
  int get percent => done == total
      ? (progress * 100).round()
      : math.min(99, (progress * 100).round());

  /// Milestone yang sedang berjalan: yang pertama belum selesai. Kosong kalau
  /// semuanya sudah selesai.
  SectionView? get current =>
      sections.where((section) => !section.isFinished).firstOrNull;

  /// Tugas pertama yang belum selesai di milestone yang sedang berjalan.
  Task? get next => current?.tasks.where((task) => task.isOpen).firstOrNull;

  /// Tenggat terdekat dari tugas yang belum selesai.
  Task? get nearestDue {
    Task? nearest;
    for (final task in tasks) {
      final due = task.dueDate;
      if (!task.isOpen || due == null) continue;
      if (nearest == null || due.isBefore(nearest.dueDate!)) nearest = task;
    }
    return nearest;
  }

  /// Yang bisa dicentang di Rencanakan Minggu: tugas terbuka di milestone
  /// yang sedang berjalan, atau semuanya kalau bentuknya daftar.
  List<Task> get pickable => [
    for (final task
        in questline.isStaged ? current?.tasks ?? const <Task>[] : tasks)
      if (task.isOpen) task,
  ];

  /// Yang dikirim ke minggu [monday]: belum punya hari, dari milestone yang
  /// sedang berjalan.
  List<Task> toSend(DateTime monday) => [
    for (final task in current?.tasks ?? const <Task>[])
      if (task.isOpen && task.plannedDate == null && task.plannedWeek != monday)
        task,
  ];

  /// Semua tugasnya selesai, tetapi questline-nya belum ditandai selesai.
  bool get isReadyToClose =>
      !questline.isDone && sections.isNotEmpty && current == null;

  /// Sudah beres sebagai fokus minggu.
  bool get isFinished => questline.isDone || isReadyToClose;

  /// Tempat tugas baru: milestone yang sedang berjalan, atau yang terakhir.
  String? get sectionForNew =>
      current?.section?.id ?? questline.sections.lastOrNull?.id;
}

/// Yang menjadi fokus minggu [monday].
List<QuestlineView> focusQuests(List<QuestlineView>? views, DateTime monday) =>
    [
      for (final view in views ?? const <QuestlineView>[])
        if (view.questline.focusWeek == monday) view,
    ];

/// Tenggat terdekat lebih dulu, yang tanpa tenggat di bawah.
List<QuestlineView> questlineViews(
  List<Questline> questlines,
  List<Task> tasks,
) {
  final never = DateTime(9999);
  final sorted = [...questlines.indexed]
    ..sort((a, b) {
      final byDue = (a.$2.dueDate ?? never).compareTo(b.$2.dueDate ?? never);
      return byDue != 0 ? byDue : a.$1.compareTo(b.$1);
    });
  return [for (final (_, questline) in sorted) QuestlineView(questline, tasks)];
}
