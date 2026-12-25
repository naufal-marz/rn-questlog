import '../../core/l10n/app_localizations.dart';

/// Class yang mendapat bonus XP dari sebuah kategori. Namanya sama dengan yang
/// disimpan di database, dan sama di semua bahasa.
enum QuestClass {
  scholar('Scholar'),
  warrior('Warrior'),
  monk('Monk'),
  druid('Druid');

  const QuestClass(this.label);

  final String label;
}

class Category {
  const Category({
    required this.id,
    this.name,
    this.defaultKey,
    this.questClass,
  });

  Category.fromRow(Map<String, Object?> row)
    : id = row['id']! as String,
      name = row['name'] as String?,
      defaultKey = row['default_key'] as String?,
      questClass = QuestClass.values.asNameMap()[row['class']];

  final String id;

  /// Hanya diisi untuk kategori buatan sendiri.
  final String? name;

  /// Hanya diisi untuk kategori bawaan.
  final String? defaultKey;
  final QuestClass? questClass;

  bool get isDefault => defaultKey != null;

  /// Nama kategori bawaan mengikuti bahasa perangkat.
  String label(AppLocalizations l10n) => switch (defaultKey) {
    'study' => l10n.categoryStudy,
    'work' => l10n.categoryWork,
    'health' => l10n.categorySelf,
    'hobby' => l10n.categoryHobby,
    _ => name ?? '',
  };
}
