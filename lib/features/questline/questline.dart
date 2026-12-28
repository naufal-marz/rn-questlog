import '../../core/time/dates.dart';
import '../tugas/task.dart';

/// Nama pilihannya sama dengan yang disimpan di database.
enum QuestShape {
  /// Milestone berurutan, lalu tugas kecil.
  staged,

  /// Kelompok bebas tanpa urutan.
  list,
}

/// Milestone di bentuk bertahap, atau kelompok di bentuk daftar.
class QuestlineSection {
  const QuestlineSection({required this.id, required this.name});

  final String id;
  final String name;
}

/// Kumpulan tugas dengan satu tujuan.
class Questline {
  const Questline({
    required this.id,
    required this.name,
    required this.shape,
    this.goal,
    this.categoryId,
    this.dueDate,
    this.focusWeek,
    this.completedAt,
    this.icon,
    this.sections = const [],
  });

  Questline.fromRow(Map<String, Object?> row, this.sections)
    : id = row['id']! as String,
      name = row['name'] as String? ?? '',
      shape = QuestShape.values.asNameMap()[row['shape']] ?? QuestShape.list,
      goal = row['goal'] as String?,
      categoryId = row['category_id'] as String?,
      dueDate = parseIsoDate(row['due_date']),
      focusWeek = parseIsoDate(row['focus_week']),
      completedAt = row['completed_at'] as String?,
      icon = row['icon'] as String?;

  final String id;
  final String name;
  final QuestShape shape;
  final String? goal;
  final String? categoryId;
  final DateTime? dueDate;

  /// Senin di minggu saat questline ini menjadi fokus minggu.
  final DateTime? focusWeek;
  final String? completedAt;

  /// Nama ikon pilihan pengguna. Kosong berarti ikon bawaan.
  final String? icon;
  final List<QuestlineSection> sections;

  bool get isDone => completedAt != null;
  bool get isStaged => shape == QuestShape.staged;
}

/// Isian Buat Questline sebelum disimpan.
class QuestlineDraft {
  String name = '';
  String goal = '';
  String? categoryId;

  /// Kosong berarti ikon bawaan.
  String? icon;
  QuestShape shape = QuestShape.staged;
  DateTime? dueDate;
  List<DraftSection> sections = [];

  bool get isEmpty =>
      name.trim().isEmpty && goal.trim().isEmpty && sections.isEmpty;
}

class DraftSection {
  DraftSection(this.name);

  String name;
  final tasks = <DraftTask>[];
}

class DraftTask {
  DraftTask(this.title);

  String title;
  Difficulty difficulty = Difficulty.easy;
  DateTime? dueDate;
}
