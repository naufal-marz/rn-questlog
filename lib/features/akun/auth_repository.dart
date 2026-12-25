import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Alasan daftar atau masuk gagal, sudah disederhanakan untuk ditampilkan.
enum AuthFailure {
  wrongCredentials,
  emailTaken,
  invalidEmail,
  weakPassword,
  noConnection,
  tooManyAttempts,
  unknown,
}

class AuthFailureException implements Exception {
  const AuthFailureException(this.reason);

  final AuthFailure reason;
}

/// Satu-satunya pintu ke urusan akun. Layar tidak memanggil Supabase langsung.
abstract class AuthRepository {
  bool get isSignedIn;
  String? get userId;
  String? get email;
  String? get characterName;

  /// Memberi kabar setiap kali pengguna masuk atau keluar.
  Stream<void> get changes;

  /// Kapan akunnya dibuat. `null` kalau tidak diketahui.
  DateTime? get signedUpAt;

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String characterName,
    required String email,
    required String password,
  });

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth);

  final GoTrueClient _auth;

  @override
  bool get isSignedIn => _auth.currentSession != null;

  @override
  String? get userId => _auth.currentUser?.id;

  @override
  String? get email => _auth.currentUser?.email;

  @override
  String? get characterName =>
      _auth.currentUser?.userMetadata?['character_name'] as String?;

  @override
  DateTime? get signedUpAt =>
      DateTime.tryParse(_auth.currentUser?.createdAt ?? '')?.toLocal();

  @override
  Stream<void> get changes =>
      _auth.onAuthStateChange
      // Gagal memperbarui sesi saat offline bukan berarti pengguna keluar.
      .handleError((Object _) {});

  @override
  Future<void> signIn({required String email, required String password}) =>
      _run(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<void> signUp({
    required String characterName,
    required String email,
    required String password,
  }) => _run(
    () => _auth.signUp(
      email: email,
      password: password,
      data: {'character_name': characterName},
    ),
  );

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut().timeout(const Duration(seconds: 3));
    } on TimeoutException {
      // Sama seperti di bawah.
    } on AuthException {
      // Sesi di perangkat sudah dihapus. Server tidak terjangkau tidak apa-apa.
    }
  }

  Future<void> _run(Future<Object?> Function() action) async {
    try {
      await action().timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthFailureException(AuthFailure.noConnection);
    } on AuthException catch (error) {
      throw AuthFailureException(_reasonFor(error));
    }
  }

  static AuthFailure _reasonFor(AuthException error) {
    if (error is AuthRetryableFetchException) return AuthFailure.noConnection;
    return switch (error.code) {
      'invalid_credentials' => AuthFailure.wrongCredentials,
      'user_already_exists' || 'email_exists' => AuthFailure.emailTaken,
      'email_address_invalid' ||
      'validation_failed' => AuthFailure.invalidEmail,
      'weak_password' => AuthFailure.weakPassword,
      'over_request_rate_limit' => AuthFailure.tooManyAttempts,
      _ => AuthFailure.unknown,
    };
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(Supabase.instance.client.auth),
);
