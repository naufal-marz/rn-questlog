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
    this.notes,
    this.plannedDate,
    this.plannedWeek,
    this.dueDate,
    this.priority,
    this.difficulty = Difficulty.easy,
    this.categoryId,
  });

  Task.fromRow(Map<String, Object?> row)
    : id = row['id']! as String,
      title = row['title'] as String? ?? '',
      completedAt = row['completed_at'] as String?,
      notes = row['notes'] as String?,
      plannedDate = parseIsoDate(row['planned_date']),
      plannedWeek = parseIsoDate(row['planned_week']),
      dueDate = parseIsoDate(row['due_date']),
      priority = Priority.values.asNameMap()[row['priority']],
      difficulty =
          Difficulty.values.asNameMap()[row['difficulty']] ?? Difficulty.easy,
      categoryId = row['category_id'] as String?;

  final String id;
  final String title;
  final String? completedAt;
  final String? notes;

  /// Hari dikerjakan. Berbeda dari tenggat, [dueDate].
  final DateTime? plannedDate;

  /// Senin di minggu yang direncanakan, kalau harinya belum dipilih.
  final DateTime? plannedWeek;
  final DateTime? dueDate;
  final Priority? priority;
  final Difficulty difficulty;
  final String? categoryId;

  bool get isDone => completedAt != null;
}
