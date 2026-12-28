import '../../core/time/dates.dart';

/// Nama pilihannya sama dengan yang disimpan di database.
enum Priority { low, medium, high }

enum Difficulty { easy, medium, hard }

/// Satu tugas, seperti yang ditampilkan di layar.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.completedAt,
    this.missedAt,
    this.notes,
    this.plannedDate,
    this.plannedWeek,
    this.dueDate,
    this.priority,
    this.difficulty = Difficulty.easy,
    this.categoryId,
    this.focusDate,
    this.focusOrder,
    this.focusWeek,
    this.moves = 0,
    this.questlineId,
    this.sectionId,
    this.position = 0,
    this.questlineName,
    this.questlineIcon,
    this.inStages = false,
    this.subtasksDone = 0,
    this.subtasksTotal = 0,
    this.earnedXp,
  });

  Task.fromRow(Map<String, Object?> row)
    : id = row['id']! as String,
      title = row['title'] as String? ?? '',
      completedAt = row['completed_at'] as String?,
      missedAt = row['missed_at'] as String?,
      notes = row['notes'] as String?,
      plannedDate = parseIsoDate(row['planned_date']),
      plannedWeek = parseIsoDate(row['planned_week']),
      dueDate = parseIsoDate(row['due_date']),
      priority = Priority.values.asNameMap()[row['priority']],
      difficulty =
          Difficulty.values.asNameMap()[row['difficulty']] ?? Difficulty.easy,
      categoryId = row['category_id'] as String?,
      focusDate = parseIsoDate(row['focus_date']),
      focusOrder = row['focus_order'] as int?,
      focusWeek = parseIsoDate(row['focus_week']),
      moves = row['reschedule_count'] as int? ?? 0,
      questlineId = row['questline_id'] as String?,
      sectionId = row['section_id'] as String?,
      position = row['position'] as int? ?? 0,
      questlineName = row['questline_name'] as String?,
      questlineIcon = row['questline_icon'] as String?,
      inStages = row['questline_shape'] == 'staged',
      subtasksDone = row['subtasks_done'] as int? ?? 0,
      subtasksTotal = row['subtasks_total'] as int? ?? 0,
      earnedXp = row['earned_xp'] as int?;

  final String id;
  final String title;
  final String? completedAt;

  /// Waktu tugas dibiarkan terlewat.
  final String? missedAt;
  final String? notes;

  /// Hari dikerjakan. Berbeda dari tenggat, [dueDate].
  final DateTime? plannedDate;

  /// Senin di minggu yang direncanakan, kalau harinya belum dipilih.
  final DateTime? plannedWeek;
  final DateTime? dueDate;
  final Priority? priority;
  final Difficulty difficulty;
  final String? categoryId;

  /// Hari saat tugas ini menjadi fokus, dan urutannya (1 sampai 3).
  final DateTime? focusDate;
  final int? focusOrder;

  /// Senin di minggu saat tugas ini menjadi fokus minggu.
  final DateTime? focusWeek;

  /// Berapa kali dipindah ke hari atau minggu yang lebih akhir.
  final int moves;

  final String? questlineId;

  /// Milestone atau kelompok di dalam questline-nya.
  final String? sectionId;

  /// Urutan di dalam milestone atau kelompoknya.
  final int position;

  /// Hanya terisi kalau tugasnya dibaca sebagai daftar, seperti hitungan
  /// sub-tugas di bawah.
  final String? questlineName;
  final String? questlineIcon;

  /// Bagian dari questline bertahap.
  final bool inStages;

  final int subtasksDone;
  final int subtasksTotal;

  /// XP yang didapat, 0 kalau batas harian sudah tercapai. Kosong kalau belum
  /// selesai, atau selesai sebelum ada XP.
  final int? earnedXp;

  bool get isDone => completedAt != null;

  /// Tugas yang sudah selesai tidak dianggap terlewat, walaupun perangkat lain
  /// sempat menandainya.
  bool get isMissed => missedAt != null && !isDone;

  /// Aturan bersama: masih menunggu dikerjakan. Yang selesai dan yang
  /// terlewat tidak diminta lagi.
  bool get isOpen => !isDone && !isMissed;

  /// Pilihan Terlewat hanya ada mulai sehari setelah tenggatnya.
  bool canBeMissed(DateTime today) =>
      isOpen && (dueDate?.isBefore(today) ?? false);

  /// Masih menunggu di questline bertahap, belum dikirim ke minggu mana pun.
  /// Tugas seperti ini tidak ikut memenuhi Belum dijadwalkan.
  bool get waitsInQuestline =>
      inStages && plannedDate == null && plannedWeek == null;

  /// Hari diselesaikannya menurut jam perangkat. Yang tersimpan adalah UTC.
  DateTime? get completedDay => switch (DateTime.tryParse(completedAt ?? '')) {
    final time? => dateOnly(time.toLocal()),
    null => null,
  };
}
