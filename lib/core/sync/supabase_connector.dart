import 'package:flutter/foundation.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Penghubung PowerSync dengan Supabase: memberi tanda masuk untuk mengunduh,
/// dan mengirim perubahan dari perangkat ke server.
class SupabaseConnector implements Authenticator, MutationUploader {
  SupabaseConnector(this._client, this._userId);

  final SupabaseClient _client;

  /// Pemilik database yang disinkronkan. Pengaman kedua: tanda masuk akun lain
  /// tidak pernah dipakai untuk database ini.
  final String _userId;

  void _checkOwner() {
    if (_client.auth.currentUser?.id != _userId) {
      throw StateError('Akun yang masuk bukan pemilik database ini');
    }
  }

  @override
  Future<String> resolveCredentials(Future<void> abortSignal) async {
    _checkOwner();
    var session = _client.auth.currentSession;
    if (session != null && session.isExpired) {
      session = (await _client.auth.refreshSession()).session;
    }
    if (session == null) throw StateError('Belum masuk');
    return session.accessToken;
  }

  /// Tanda masuk selalu diambil langsung dari Supabase, jadi tidak ada salinan
  /// yang perlu dibuang.
  @override
  void invalidateCredentials() {}

  /// Kalau gagal karena jaringan, kesalahannya diteruskan dan PowerSync
  /// mencoba lagi. Perubahannya tetap aman di perangkat.
  @override
  Future<void> upload(PowerSyncDatabase database, Future<void> _) async {
    while (true) {
      final transaction = await database.getNextCrudTransaction();
      if (transaction == null) return;

      for (final change in transaction.crud) {
        _checkOwner();
        try {
          await _send(change);
        } on PostgrestException catch (error) {
          if (!_isRejected(error)) rethrow;
          // Ditolak permanen. Dilewati, supaya perubahan lain tidak ikut macet.
          debugPrint(
            'Perubahan ${change.op.name} di ${change.table} ditolak server: '
            '${error.code} ${error.message}',
          );
        }
      }
      await transaction.complete();
    }
  }

  Future<void> _send(CrudEntry change) {
    final table = _client.from(change.table);
    return switch (change.op) {
      UpdateType.put => table.upsert({...?change.opData, 'id': change.id}),
      // Hanya kolom yang berubah yang dikirim. Karena itu, dua perangkat yang
      // mengubah kolom berbeda pada tugas yang sama tidak saling menimpa.
      UpdateType.patch => table.update(change.opData!).eq('id', change.id),
      UpdateType.delete => table.delete().eq('id', change.id),
    };
  }

  /// 22: isi tidak sah. 23: melanggar aturan tabel. 42501: bukan miliknya.
  static bool _isRejected(PostgrestException error) {
    final code = error.code ?? '';
    return code.length == 5 &&
        (code.startsWith('22') || code.startsWith('23') || code == '42501');
  }
}
