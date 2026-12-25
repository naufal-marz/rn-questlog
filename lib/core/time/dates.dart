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

/// Jumlah hari dari [from] sampai [to], tidak terpengaruh pergantian jam.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Bentuk yang disimpan di database, misalnya 2026-12-24.
String toIsoDate(DateTime day) => day.toIso8601String().substring(0, 10);

DateTime? parseIsoDate(Object? text) =>
    text is String ? dateOnly(DateTime.parse(text)) : null;

/// Misalnya "Jum, 25 Des". Tahunnya ditulis kalau bukan tahun ini.
String shortDate(DateTime day, String locale) => DateFormat(
  day.year == DateTime.now().year ? 'EEE, d MMM' : 'EEE, d MMM y',
  locale,
).format(day);

/// Misalnya "Minggu, 27 Desember".
String longDay(DateTime day, String locale) =>
    DateFormat.MMMMEEEEd(locale).format(day);

/// Rentang tujuh hari sejak [monday], misalnya "21 – 27 Desember" atau
/// "28 Des – 3 Jan".
String weekRange(DateTime monday, String locale) {
  final sunday = addDays(monday, 6);
  final english = locale.startsWith('en');
  if (monday.month == sunday.month) {
    final month = DateFormat.MMMM(locale).format(monday);
    final days = '${monday.day} – ${sunday.day}';
    return english ? '$month $days' : '$days $month';
  }
  final day = DateFormat.MMMd(locale);
  return '${day.format(monday)} – ${day.format(sunday)}';
}
