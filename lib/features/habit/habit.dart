import '../../core/time/dates.dart';

/// Tipe habit menentukan tombolnya. Namanya sama dengan yang disimpan di
/// database: Latihan, Ikrar, dan Godaan.
enum HabitType {
  training,
  vow,
  temptation;

  bool get hasPlus => this != temptation;
  bool get hasMinus => this != training;

  /// Mendapat bonus XP di streak ke-7 dan ke-30.
  bool get hasBonus => this != training;
}

/// Catatan satu hari: + atau -.
enum HabitMark { plus, minus }

const everyDay = {1, 2, 3, 4, 5, 6, 7};

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
    required this.start,
    this.categoryId,
    this.days = everyDay,
  });

  Habit.fromRow(Map<String, Object?> row)
    : id = row['id']! as String,
      name = row['name'] as String? ?? '',
      icon = row['icon'] as String? ?? '',
      type = HabitType.values.asNameMap()[row['type']] ?? HabitType.training,
      categoryId = row['category_id'] as String?,
      start = parseIsoDate(row['start_date']) ?? today(),
      days = _daysFrom(row['schedule_days'] as String?);

  final String id;
  final String name;

  /// Kunci di `habitIcons`.
  final String icon;
  final HabitType type;
  final String? categoryId;

  /// Tanggal mulai dihitung.
  final DateTime start;

  /// Hari jadwalnya, 1 (Senin) sampai 7 (Minggu). Selain Ikrar selalu setiap
  /// hari.
  final Set<int> days;

  bool get isDaily => days.length == 7;

  Habit scheduled(Set<int> days) => Habit(
    id: id,
    name: name,
    icon: icon,
    type: type,
    start: start,
    categoryId: categoryId,
    days: days,
  );

  static Set<int> _daysFrom(String? text) {
    final days = {
      for (final part in (text ?? '').split(',')) ?int.tryParse(part),
    };
    return days.isEmpty ? everyDay : days;
  }
}

/// Isian Tambah dan Ubah Habit.
class HabitDraft {
  HabitDraft({
    this.name = '',
    this.icon = 'star',
    this.type = HabitType.training,
    this.categoryId,
    this.days = everyDay,
  });

  HabitDraft.of(Habit habit)
    : name = habit.name,
      icon = habit.icon,
      type = habit.type,
      categoryId = habit.categoryId,
      days = habit.days;

  String name;
  String icon;
  HabitType type;
  String? categoryId;
  Set<int> days;

  /// Yang disimpan di database, misalnya `1,3,5`. Hanya untuk Ikrar.
  String? get schedule =>
      type == HabitType.vow ? (days.toList()..sort()).join(',') : null;

  bool get isValid =>
      name.trim().isNotEmpty && categoryId != null && days.isNotEmpty;
}
