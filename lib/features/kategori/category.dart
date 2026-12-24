import '../../core/l10n/app_localizations.dart';

class Category {
  const Category({required this.id, this.name, this.defaultKey});

  Category.fromRow(Map<String, Object?> row)
    : id = row['id']! as String,
      name = row['name'] as String?,
      defaultKey = row['default_key'] as String?;

  final String id;

  /// Hanya diisi untuk kategori buatan sendiri.
  final String? name;

  /// Hanya diisi untuk kategori bawaan.
  final String? defaultKey;

  /// Nama kategori bawaan mengikuti bahasa perangkat.
  String label(AppLocalizations l10n) => switch (defaultKey) {
    'study' => l10n.categoryStudy,
    'work' => l10n.categoryWork,
    'health' => l10n.categorySelf,
    'hobby' => l10n.categoryHobby,
    _ => name ?? '',
  };
}
