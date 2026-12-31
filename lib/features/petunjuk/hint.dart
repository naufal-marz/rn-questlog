import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';

/// Tujuh petunjuk pertama kali. [id] yang disimpan di `profiles.seen_hints`.
/// Urutannya juga urutan giliran kalau lebih dari satu siap bersamaan.
enum Hint {
  missed('missed'),
  dailyQuest('daily_quest'),
  questline('questline'),
  habit('habit'),
  questClass('class'),
  swipeDelete('swipe_delete'),
  dragDrop('drag_drop');

  const Hint(this.id);

  final String id;
}

/// Petunjuk yang sudah dilihat akun ini.
class HintRepository {
  HintRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  /// Kosong (`null`) selama profilnya belum sampai di perangkat.
  Stream<Set<Hint>?> watch() => _db
      .watch('SELECT seen_hints FROM profiles')
      .map((rows) => rows.isEmpty ? null : _parse(rows.first['seen_hints']));

  static Set<Hint> _parse(Object? value) {
    final names = (value as String?)?.split(',') ?? const <String>[];
    return {
      for (final hint in Hint.values)
        if (names.contains(hint.id)) hint,
    };
  }

  /// Menambahkan [hint] ke daftar yang terbaru di perangkat, jadi catatan dari
  /// perangkat lain yang sudah tersinkron tidak hilang.
  Future<void> mark(Hint hint) => _db.writeTransaction((tx) async {
    final row = await tx.getOptional(
      'SELECT seen_hints FROM profiles WHERE id = ?',
      [_userId],
    );
    if (row == null) return;
    final value = row['seen_hints'] as String?;
    final names = value?.split(',') ?? <String>[];
    if (names.contains(hint.id)) return;
    await tx.execute('UPDATE profiles SET seen_hints = ? WHERE id = ?', [
      [...names, hint.id].join(','),
      _userId,
    ]);
  });

  /// Semua petunjuk muncul lagi. Kosong, bukan teks kosong, karena server
  /// menolak teks kosong.
  Future<void> replay() => _db.execute(
    'UPDATE profiles SET seen_hints = NULL WHERE id = ?',
    [_userId],
  );
}

final hintRepositoryProvider = FutureProvider<HintRepository>((ref) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return HintRepository(service.db, userId!);
}, retry: (_, _) => null);

final seenHintsProvider = StreamProvider<Set<Hint>?>((ref) async* {
  final repository = await ref.watch(hintRepositoryProvider.future);
  yield* repository.watch();
}, retry: (_, _) => null);

/// Mencatat [hint] sebagai sudah dilihat, misalnya karena pengguna sudah
/// melakukan sendiri yang mau dijelaskan.
Future<void> markHint(Future<HintRepository> repository, Hint hint) async {
  try {
    await (await repository).mark(hint);
  } on Object catch (error) {
    // Paling buruk petunjuknya muncul sekali lagi.
    debugPrint('Petunjuk ${hint.id}: $error');
  }
}
