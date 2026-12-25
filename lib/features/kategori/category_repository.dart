import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';
import 'category.dart';

/// Membaca dan mengubah kategori di database perangkat. Yang bisa diubah hanya
/// kategori buatan sendiri.
class CategoryRepository {
  CategoryRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  /// Kategori bawaan lebih dulu, lalu buatan sendiri menurut nama. Kategori
  /// bawaan dibuat server saat mendaftar, jadi bisa kosong sebentar sebelum
  /// data pertama terunduh.
  Stream<List<Category>> watchAll() => _db
      .watch(
        'SELECT * FROM categories ORDER BY CASE default_key '
        "WHEN 'study' THEN 1 WHEN 'work' THEN 2 WHEN 'health' THEN 3 "
        "WHEN 'hobby' THEN 4 ELSE 5 END, name COLLATE NOCASE, id",
      )
      .map((rows) => [for (final row in rows) Category.fromRow(row)]);

  Future<void> add(String name, QuestClass questClass) => _db.execute(
    'INSERT INTO categories (id, user_id, name, class, created_at) '
    'VALUES (uuid(), ?, ?, ?, ?)',
    [
      _userId,
      name.trim(),
      questClass.name,
      DateTime.now().toUtc().toIso8601String(),
    ],
  );

  Future<void> edit(String id, String name, QuestClass questClass) =>
      _db.execute(
        'UPDATE categories SET name = ?, class = ? '
        'WHERE id = ? AND default_key IS NULL',
        [name.trim(), questClass.name, id],
      );

  /// Isinya pindah ke kategori bawaan dengan class yang sama.
  Future<void> delete(String id) => _db.writeTransaction((tx) async {
    final own = await tx.getOptional(
      'SELECT class FROM categories WHERE id = ? AND default_key IS NULL',
      [id],
    );
    if (own == null) return;
    final target = await tx.getOptional(
      'SELECT id FROM categories WHERE class = ? AND default_key IS NOT NULL',
      [own['class']],
    );
    for (final table in ['tasks', 'questlines', 'habits']) {
      await tx.execute(
        'UPDATE $table SET category_id = ? WHERE category_id = ?',
        [target?['id'], id],
      );
    }
    await tx.execute('DELETE FROM categories WHERE id = ?', [id]);
  });
}

final categoryRepositoryProvider = FutureProvider<CategoryRepository>((
  ref,
) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return CategoryRepository(service.db, userId!);
}, retry: (_, _) => null);

final categoriesProvider = StreamProvider.autoDispose<List<Category>>((
  ref,
) async* {
  final repository = await ref.watch(categoryRepositoryProvider.future);
  yield* repository.watchAll();
});
