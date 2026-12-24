import 'package:intl/intl.dart';

/// Tanggal tanpa jam, menurut jam perangkat.
DateTime dateOnly(DateTime time) => DateTime(time.year, time.month, time.day);

DateTime today() => dateOnly(DateTime.now());

/// Memakai konstruktor, bukan `Duration`, supaya tetap benar saat jam musim
/// panas berganti di negara lain.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Hari Senin di minggu yang sama. Database hanya menerima Senin.
DateTime mondayOf(DateTime day) => addDays(day, 1 - day.weekday);

/// Bentuk yang disimpan di database, misalnya 2026-12-24.
String toIsoDate(DateTime day) => day.toIso8601String().substring(0, 10);

DateTime? parseIsoDate(Object? text) =>
    text is String ? dateOnly(DateTime.parse(text)) : null;

/// Misalnya "Jum, 25 Des". Tahunnya ditulis kalau bukan tahun ini.
String shortDate(DateTime day, String locale) => DateFormat(
  day.year == DateTime.now().year ? 'EEE, d MMM' : 'EEE, d MMM y',
  locale,
).format(day);
