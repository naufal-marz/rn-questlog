import 'dart:async';

import 'package:rn_questlog/features/akun/auth_repository.dart';

/// Pengganti Supabase untuk tes: tidak memakai jaringan.
class FakeAuth implements AuthRepository {
  FakeAuth({this.isSignedIn = false});

  @override
  bool isSignedIn;
  @override
  String? get userId => isSignedIn ? _userId : null;
  String _userId = 'akun-tes';
  @override
  String? email = 'tes@contoh.test';
  @override
  String? characterName;

  /// Kalau diisi, percobaan berikutnya gagal dengan alasan ini.
  AuthFailure? failWith;

  /// Baru mendaftar hari ini, jadi Rencanakan Hari Ini tidak terbuka sendiri.
  @override
  DateTime? signedUpAt = DateTime.now();
  int calls = 0;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  void _set(bool value) {
    isSignedIn = value;
    _changes.add(null);
  }

  Future<void> _attempt() async {
    calls++;
    if (failWith case final reason?) throw AuthFailureException(reason);
    _set(true);
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    _userId = email;
    return _attempt();
  }

  @override
  Future<void> signUp({
    required String characterName,
    required String email,
    required String password,
  }) {
    this.characterName = characterName;
    return _attempt();
  }

  @override
  Future<void> signOut() async => _set(false);
}
