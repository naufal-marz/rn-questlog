/// Aturan isian akun. Aturan password yang sama juga dipasang di Supabase.
library;

final _letter = RegExp('[A-Za-z]');
final _digit = RegExp('[0-9]');
final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Minimal 8 karakter, berisi huruf dan angka.
bool isValidPassword(String value) =>
    value.length >= 8 && _letter.hasMatch(value) && _digit.hasMatch(value);

bool isValidEmail(String value) => _email.hasMatch(value.trim());
