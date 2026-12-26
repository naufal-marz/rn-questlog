import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/akun/auth_repository.dart';
import '../config/app_config.dart';
import '../database/schema.dart';
import 'pending_change.dart';
import 'supabase_connector.dart';

/// Keadaan sinkronisasi yang ditampilkan ke pengguna.
class SyncState {
  const SyncState({
    required this.online,
    required this.pending,
    required this.loaded,
    this.changes = const [],
    this.connecting = false,
    this.progress,
  });

  final bool online;

  /// Sambungan belum ada, tetapi belum cukup lama untuk disebut offline.
  final bool connecting;

  bool get offline => !online && !connecting;

  /// Jumlah perubahan yang belum sampai di server.
  final int pending;

  /// Beberapa di antaranya, yang terbaru dulu.
  final List<PendingChange> changes;

  /// Apakah data akun ini sudah pernah terunduh ke perangkat.
  final bool loaded;

  /// Bagian data yang sudah terunduh, 0 sampai 1. Kosong kalau tidak ada
  /// unduhan yang berjalan.
  final double? progress;
}

/// Mengurus database di perangkat dan sinkronisasinya.
class SyncService {
  SyncService(
    this.db, {
    this.connector,
    this.offlineAfter = const Duration(seconds: 5),
  });

  final PowerSyncDatabase db;

  /// Kosong saat tes, supaya tidak menyentuh jaringan.
  final ConnectRequest? connector;

  /// Sambungan yang putus lebih singkat dari ini belum disebut offline.
  final Duration offlineAfter;

  /// Sejak kapan tidak tersambung. Database baru dibuka dalam keadaan belum
  /// tersambung.
  DateTime? _disconnectedAt = DateTime.now();

  Future<void> connect() async {
    if (connector case final connector?) {
      await db.connect(
        connector: connector,
        // Setelah koneksi putus, dicoba lagi setiap 2 detik.
        options: const SyncOptions(retryDelay: Duration(seconds: 2)),
      );
    }
  }

  Stream<SyncState> watchState() {
    late final StreamController<SyncState> controller;
    final subscriptions = <StreamSubscription<Object?>>[];
    Timer? becomesOffline;
    PendingChanges pending = (count: 0, changes: const []);

    void send() {
      final status = db.currentStatus;
      becomesOffline?.cancel();
      var connecting = false;
      if (status.connected) {
        _disconnectedAt = null;
      } else {
        final now = DateTime.now();
        final left = offlineAfter - now.difference(_disconnectedAt ??= now);
        connecting = left > Duration.zero;
        if (connecting) becomesOffline = Timer(left, send);
      }
      controller.add(
        SyncState(
          online: status.connected,
          connecting: connecting,
          pending: pending.count,
          changes: pending.changes,
          loaded: status.hasSynced ?? false,
          progress: status.downloadProgress?.downloadedFraction,
        ),
      );
    }

    controller = StreamController(
      onListen: () {
        subscriptions
          ..add(db.statusStream.listen((_) => send()))
          ..add(
            db
                .watch('SELECT count(*) FROM ps_crud')
                .asyncMap((_) => readPendingChanges(db))
                .listen((changes) {
                  pending = changes;
                  send();
                }),
          );
      },
      onCancel: () async {
        becomesOffline?.cancel();
        await Future.wait([for (final s in subscriptions) s.cancel()]);
      },
    );
    return controller.stream;
  }

  /// Banyaknya baris di antrean kirim. Satu perubahan bisa beberapa baris.
  Future<int> _queued() async => (await db.getUploadQueueStats()).count;

  Future<int> pendingCount() async => (await readPendingChanges(db)).count;

  /// Menyambung ulang dan mengambil data terbaru sekarang juga. Hasilnya
  /// `false` kalau server tidak terjangkau.
  Future<bool> refresh() async {
    final before = db.currentStatus.lastSyncedAt;
    // Kalau sudah diketahui offline, pengguna tidak perlu menunggu lama.
    final limit = Duration(seconds: db.currentStatus.connected ? 5 : 2);
    final synced = db.statusStream.firstWhere((status) {
      final last = status.lastSyncedAt;
      return status.connected &&
          last != null &&
          (before == null || last.isAfter(before));
    });
    try {
      await connect();
      await synced.timeout(limit);
      return true;
    } on TimeoutException {
      return false;
    }
  }

  /// Jumlah perubahan yang akan hilang kalau keluar sekarang. Saat online,
  /// pengiriman yang sedang berjalan diberi waktu sebentar untuk selesai.
  Future<int> pendingBeforeSignOut() async {
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (await _queued() > 0 &&
        db.currentStatus.connected &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    return pendingCount();
  }

  /// Menghapus semua data akun ini dari perangkat. Data di server tetap ada.
  Future<void> clear() => db.disconnectAndClear();

  Future<void> close() => db.close();
}

/// Satu kali masuk. Masuk lagi ke akun yang sama tetap dihitung sesi baru,
/// supaya sinkronisasinya dibuka ulang. `restored` berarti pengguna sudah masuk
/// sejak aplikasi dibuka.
typedef Session = ({String userId, int number, bool restored});

/// Sesi yang sedang berjalan, atau `null` kalau belum masuk.
///
/// Sengaja mendengarkan sendiri, bukan lewat `StreamProvider`. Riverpod menjeda
/// `StreamProvider` saat layarnya tidak tampil, sehingga pergantian akun bisa
/// terlambat diketahui dan data akun sebelumnya ikut tampil.
class SessionNotifier extends Notifier<Session?> {
  var _number = 0;

  @override
  Session? build() {
    final auth = ref.watch(authRepositoryProvider);
    final subscription = auth.changes.listen((_) => _update(auth.userId));
    ref.onDispose(subscription.cancel);
    return _start(auth.userId, restored: true);
  }

  void _update(String? userId) {
    // Kabar lain, misalnya tanda masuk diperbarui, tidak memulai sesi baru.
    if (userId != state?.userId) state = _start(userId);
  }

  Session? _start(String? userId, {bool restored = false}) => userId == null
      ? null
      : (userId: userId, number: ++_number, restored: restored);
}

final sessionProvider = NotifierProvider<SessionNotifier, Session?>(
  SessionNotifier.new,
);

/// Membuka database satu akun dan mulai menyinkronkannya. Setiap akun punya
/// file sendiri, supaya datanya tidak pernah tercampur walau dipakai bergantian
/// di perangkat yang sama. Diganti dengan tiruan saat tes.
final openSyncProvider = Provider<Future<SyncService> Function(String userId)>(
  (ref) => (userId) async {
    final name = 'questlog-$userId.db';
    final path = kIsWeb
        ? name
        : p.join((await getApplicationSupportDirectory()).path, name);
    final db = PowerSyncDatabase(schema: appSchema, path: path);
    await db.initialize();

    final connector = SupabaseConnector(Supabase.instance.client, userId);
    final service = SyncService(
      db,
      connector: ConnectRequest(
        endpoint: AppConfig.powerSyncUrl,
        authenticator: connector,
        uploader: connector,
      ),
    );
    await service.connect();
    return service;
  },
);

/// Layanan sinkronisasi untuk akun yang sedang masuk.
final syncServiceProvider = FutureProvider<SyncService>((ref) async {
  final session = ref.watch(sessionProvider);
  if (session == null) throw StateError('Belum masuk');

  final service = await ref.watch(openSyncProvider)(session.userId);
  ref.onDispose(service.close);
  return service;
}, retry: (_, _) => null);

final syncStateProvider = StreamProvider.autoDispose<SyncState>((ref) async* {
  final service = await ref.watch(syncServiceProvider.future);
  yield* service.watchState();
});
