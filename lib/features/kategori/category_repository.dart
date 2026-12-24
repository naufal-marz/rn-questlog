import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/sync/sync_service.dart';
import 'category.dart';

/// Kategori bawaan lebih dulu, lalu buatan sendiri menurut nama. Kategori
/// bawaan dibuat server saat mendaftar, jadi bisa kosong sebentar sebelum
/// data pertama terunduh.
final categoriesProvider = StreamProvider.autoDispose<List<Category>>((
  ref,
) async* {
  final service = await ref.watch(syncServiceProvider.future);
  yield* service.db
      .watch(
        'SELECT * FROM categories ORDER BY CASE default_key '
        "WHEN 'study' THEN 1 WHEN 'work' THEN 2 WHEN 'health' THEN 3 "
        "WHEN 'hobby' THEN 4 ELSE 5 END, name COLLATE NOCASE, id",
      )
      .map((rows) => [for (final row in rows) Category.fromRow(row)]);
});
