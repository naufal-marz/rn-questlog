/// Satu tugas, seperti yang ditampilkan di layar.
class Task {
  const Task({required this.id, required this.title, this.completedAt});

  Task.fromRow(Map<String, Object?> row)
    : id = row['id']! as String,
      title = row['title'] as String? ?? '',
      completedAt = row['completed_at'] as String?;

  final String id;
  final String title;
  final String? completedAt;

  bool get isDone => completedAt != null;
}
