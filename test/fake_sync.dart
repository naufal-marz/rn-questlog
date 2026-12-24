import 'dart:async';

import 'package:powersync/powersync.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';

/// Pengganti layanan sinkronisasi untuk tes tampilan: tanpa database.
class FakeSync implements SyncService {
  FakeSync({this.pending = 0, this.online = true});

  int pending;
  bool online;
  bool cleared = false;
  int refreshes = 0;

  @override
  Stream<SyncState> watchState() =>
      Stream.value(SyncState(online: online, pending: pending, loaded: true));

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
  PowerSyncDatabase get db => throw UnimplementedError();
}
