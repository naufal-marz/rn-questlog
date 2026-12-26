import 'dart:async';

import 'package:powersync/powersync.dart';
import 'package:rn_questlog/core/sync/pending_change.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';

/// Pengganti layanan sinkronisasi untuk tes tampilan: tanpa database.
class FakeSync implements SyncService {
  FakeSync({
    this.pending = 0,
    this.changes = const [],
    this.online = true,
    this.loaded = true,
  });

  int pending;
  List<PendingChange> changes;
  bool online;
  bool loaded;
  bool cleared = false;
  int refreshes = 0;

  /// Kabar berikutnya setelah keadaan awal.
  final states = StreamController<SyncState>.broadcast();

  @override
  Stream<SyncState> watchState() async* {
    yield SyncState(
      online: online,
      pending: pending,
      changes: changes,
      loaded: loaded,
    );
    yield* states.stream;
  }

  @override
  Future<bool> refresh() async {
    refreshes++;
    return online;
  }

  @override
  Future<int> pendingCount() async => pending;

  @override
  Future<int> pendingBeforeSignOut() async => pending;

  @override
  Future<void> clear() async => cleared = true;

  @override
  Future<void> close() async {}

  @override
  Future<void> connect() async {}

  @override
  ConnectRequest? get connector => null;

  @override
  Duration get offlineAfter => Duration.zero;

  @override
  PowerSyncDatabase get db => throw UnimplementedError();
}
