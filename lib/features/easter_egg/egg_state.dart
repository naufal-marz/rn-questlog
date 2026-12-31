import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';
import 'egg_rules.dart';
import 'egg_scene.dart';

/// Pengacak undian. Kosong berarti tidak ada undian, misalnya di tes. Diisi
/// di main.dart.
final eggRandomProvider = Provider<Random?>((ref) => null);

/// Isi saklar uji TINGLE.
final eggSwitchProvider = Provider<String>(
  (ref) => const String.fromEnvironment('TINGLE'),
);

/// Undian kali ini: sekali setiap aplikasi dibuka.
final eggRollProvider = Provider<EggRoll?>((ref) {
  final forced = forcedRoll(ref.watch(eggSwitchProvider), debug: kDebugMode);
  if (forced != null) return forced;
  final random = ref.watch(eggRandomProvider);
  return random == null ? null : rollEggs(random);
});

/// Gelar "Sahabat Peta" di profil akun.
class TitleRepository {
  TitleRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  Stream<bool> watch() => _db
      .watch('SELECT map_friend_at FROM profiles')
      .map((rows) => rows.firstOrNull?['map_friend_at'] != null);

  /// Waktu yang pertama tidak ditimpa. Server menjaganya juga.
  Future<void> earn(DateTime at) => _db.execute(
    'UPDATE profiles SET map_friend_at = ? '
    'WHERE id = ? AND map_friend_at IS NULL',
    [at.toUtc().toIso8601String(), _userId],
  );
}

final titleRepositoryProvider = FutureProvider<TitleRepository>((ref) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return TitleRepository(service.db, userId!);
}, retry: (_, _) => null);

/// Apakah akun ini sudah punya gelarnya.
final mapFriendProvider = StreamProvider<bool>((ref) async* {
  final repository = await ref.watch(titleRepositoryProvider.future);
  yield* repository.watch();
}, retry: (_, _) => null);

class EggSceneHolder extends Notifier<EggScene?> {
  @override
  EggScene? build() => null;

  void show(EggScene? scene) => state = scene;
}

/// Easter egg yang sedang tampil.
final eggSceneProvider = NotifierProvider<EggSceneHolder, EggScene?>(
  EggSceneHolder.new,
);
