import 'dart:math' as math;

import '../../core/l10n/app_localizations.dart';
import '../../core/time/dates.dart';

/// Tiga pengingat. Urutannya ikut membentuk ID notifikasi, jadi jangan diubah.
enum ReminderKind { plan, quest, review }

/// Berapa hari ke depan yang dijadwalkan.
const reminderDays = 14;

/// Sakelar dan jam satu pengingat.
class ReminderTime {
  const ReminderTime(this.minutes, {this.on = false});

  /// Menit sejak tengah malam.
  final int minutes;
  final bool on;

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  ReminderTime copyWith({bool? on, int? minutes}) =>
      ReminderTime(minutes ?? this.minutes, on: on ?? this.on);

  @override
  bool operator ==(Object other) =>
      other is ReminderTime && other.on == on && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(on, minutes);
}

/// Semuanya mati sampai pengguna menyalakannya.
const defaultReminders = {
  ReminderKind.plan: ReminderTime(7 * 60),
  ReminderKind.quest: ReminderTime(20 * 60),
  ReminderKind.review: ReminderTime(18 * 60),
};

/// Satu notifikasi yang akan muncul.
class Reminder {
  const Reminder({
    required this.id,
    required this.kind,
    required this.when,
    required this.title,
    required this.body,
  });

  final int id;
  final ReminderKind kind;

  /// Menurut jam HP.
  final DateTime when;
  final String title;
  final String body;

  /// Ikut dibawa notifikasinya, supaya tahu halaman mana yang dibuka.
  String get payload => '${kind.name}:${toIsoDate(when)}';

  @override
  String toString() => '$id $payload ${when.hour}:${when.minute} $body';
}

/// ID yang sama untuk hari dan jenis yang sama, jadi menjadwalkan ulang tidak
/// menggandakan apa pun.
int reminderId(DateTime day, ReminderKind kind) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay *
        10 +
    kind.index;

class ReminderPlan {
  const ReminderPlan({this.upcoming = const [], this.keep = const {}});

  /// Yang perlu dijadwalkan, urut waktu.
  final List<Reminder> upcoming;

  /// Yang jamnya baru saja tiba hari ini dan belum selesai. Kalau Android
  /// sedang menundanya, jangan sampai ikut dibatalkan.
  final Set<int> keep;
}

/// Isi yang dipilih acak untuk tiap kemunculan. Acaknya dibentuk dari ID, jadi
/// menjadwalkan ulang tidak menggantinya.
int randomBody(int id, int count) => math.Random(id).nextInt(count);

/// Jadwal [reminderDays] hari ke depan, mulai dari hari [now]. Yang pekerjaannya
/// sudah selesai dilewati.
ReminderPlan planReminders({
  required DateTime now,
  required Map<ReminderKind, ReminderTime> settings,
  required AppLocalizations texts,
  required bool Function(DateTime day) planMade,
  required bool Function(DateTime day) questDone,

  /// Juga benar kalau minggu itu belum bisa direview.
  required bool Function(DateTime sunday) reviewDone,
  int Function(int id, int count) pick = randomBody,
}) {
  final upcoming = <Reminder>[];
  final keep = <int>{};
  final soon = now.add(const Duration(seconds: 5));
  for (var i = 0; i < reminderDays; i++) {
    final day = addDays(dateOnly(now), i);
    for (final kind in ReminderKind.values) {
      final time = settings[kind]!;
      if (!time.on) continue;
      if (kind == ReminderKind.review && day.weekday != DateTime.sunday) {
        continue;
      }
      final done = switch (kind) {
        ReminderKind.plan => planMade(day),
        ReminderKind.quest => questDone(day),
        ReminderKind.review => reviewDone(day),
      };
      if (done) continue;
      final id = reminderId(day, kind);
      final when = DateTime(
        day.year,
        day.month,
        day.day,
        time.hour,
        time.minute,
      );
      if (!when.isAfter(soon)) {
        keep.add(id);
        continue;
      }
      final (title, bodies) = switch (kind) {
        ReminderKind.plan => (
          texts.planReminderTitle,
          [
            texts.planReminderBody1,
            texts.planReminderBody2,
            texts.planReminderBody3,
          ],
        ),
        ReminderKind.quest => (
          texts.questReminderTitle,
          [texts.questReminderBody],
        ),
        ReminderKind.review => (
          texts.reviewReminderTitle,
          [
            texts.reviewReminderBody1,
            texts.reviewReminderBody2,
            texts.reviewReminderBody3,
          ],
        ),
      };
      upcoming.add(
        Reminder(
          id: id,
          kind: kind,
          when: when,
          title: title,
          body: bodies[pick(id, bodies.length)],
        ),
      );
    }
  }
  upcoming.sort((a, b) => a.when.compareTo(b.when));
  return ReminderPlan(upcoming: upcoming, keep: keep);
}
