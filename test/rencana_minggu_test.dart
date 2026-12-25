import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/minggu/week_plan.dart';
import 'package:rn_questlog/features/tugas/task.dart';

/// Hari ini dianggap Rabu, 23 Desember 2026.
void main() {
  final today = DateTime(2026, 12, 23);
  final monday = DateTime(2026, 12, 21);
  final nextWeek = DateTime(2026, 12, 28);

  Task task(
    String id, {
    int? day,
    DateTime? week,
    DateTime? focusWeek,
    DateTime? done,
    DateTime? due,
    Priority? priority,
  }) => Task(
    id: id,
    title: id,
    plannedDate: day == null ? null : addDays(monday, day),
    plannedWeek: week,
    focusWeek: focusWeek,
    dueDate: due,
    priority: priority,
    completedAt: done?.toUtc().toIso8601String(),
  );
  List<String> ids(Iterable<Task> tasks) => [for (final t in tasks) t.id];

  test('tugas masuk ke harinya, dan yang selesai tetap di sana', () {
    final plan = WeekPlan.of(
      [
        task('senin', day: 0, done: DateTime(2026, 12, 22, 9)),
        task('selasa', day: 1),
        task('jumat', day: 4),
        task('jumat penting', day: 4, priority: Priority.high),
        task('tanpa rencana', done: DateTime(2026, 12, 21, 9)),
        task('minggu depan', day: 7),
      ],
      monday,
      today,
    );
    expect(ids(plan.days[0].done), ['senin', 'tanpa rencana']);
    expect(ids(plan.days[1].open), ['selasa']);
    expect(ids(plan.days[4].open), ['jumat penting', 'jumat']);
    expect(plan.days[6].all, isEmpty);
  });

  test('hari ini sama dengan layar Hari Ini, termasuk yang terlambat', () {
    final plan = WeekPlan.of(
      [
        task('hari ini', day: 2),
        task('kemarin', day: 1),
        task('tenggat hari ini', due: today),
      ],
      monday,
      today,
    );
    expect(ids(plan.days[2].open).toSet(), {
      'hari ini',
      'kemarin',
      'tenggat hari ini',
    });
  });

  test(
    'belum dijadwalkan hanya berisi tugas minggu itu yang belum punya hari',
    () {
      final tasks = [
        task('bebas'),
        task('minggu ini', week: monday),
        task('minggu lalu', week: DateTime(2026, 12, 14)),
        task('minggu depan', week: nextWeek),
        task('punya hari', day: 3),
        task('selesai', week: monday, done: today),
      ];
      expect(ids(WeekPlan.of(tasks, monday, today).unscheduled), [
        'minggu ini',
      ]);
      expect(ids(WeekPlan.of(tasks, nextWeek, today).unscheduled), [
        'minggu depan',
      ]);
    },
  );

  test('review baru terbuka di hari ke-7 setelah daftar', () {
    final signedUp = DateTime(2027, 1, 1, 23, 50);
    expect(reviewOpensOn(signedUp), DateTime(2027, 1, 8));
    expect(reviewLocked(signedUp, DateTime(2027, 1, 7)), isTrue);
    expect(reviewLocked(signedUp, DateTime(2027, 1, 8)), isFalse);
    expect(reviewLocked(null, today), isFalse);
  });

  test('sisa minggu lalu, dan yang tertunda di akhir minggu', () {
    final tasks = [
      task('minggu lalu', day: -3),
      task('minggu lalu tanpa hari', week: DateTime(2026, 12, 14)),
      task('minggu ini', day: 5),
      task('minggu depan', day: 7),
      task('bebas'),
      task('selesai', day: -3, done: today),
    ];
    expect(ids(leftoversBefore(tasks, monday)), [
      'minggu lalu',
      'minggu lalu tanpa hari',
    ]);
    expect(ids(leftoversBefore(tasks, nextWeek)), [
      'minggu lalu',
      'minggu lalu tanpa hari',
      'minggu ini',
    ]);
  });

  test('pilihan fokus: fokus lama, tugas minggu itu, lalu yang bebas', () {
    final tasks = [
      task('bebas'),
      task('bebas bertenggat', due: DateTime(2026, 12, 30)),
      task('minggu ini', day: 3),
      task('fokus', focusWeek: monday, done: today),
      task('minggu depan', day: 8),
      task('selesai', day: 1, done: today),
    ];
    expect(ids(focusChoices(tasks, monday)), [
      'fokus',
      'minggu ini',
      'bebas bertenggat',
      'bebas',
    ]);
  });

  test('yang selesai minggu itu dihitung dari hari selesainya', () {
    final tasks = [
      task('telat', day: -3, done: DateTime(2026, 12, 21, 1)),
      task('minggu malam', day: 6, done: DateTime(2026, 12, 27, 23, 59)),
      task('senin depan', day: 6, done: DateTime(2026, 12, 28, 0, 1)),
    ];
    expect(ids(finishedIn(tasks, monday)), ['minggu malam', 'telat']);
  });

  test('review untuk minggu ini, dan setiap Senin untuk minggu lalu', () {
    expect(reviewWeekFor(monday, today), monday);
    expect(reviewWeekFor(nextWeek, today), isNull);
    expect(reviewWeekFor(addDays(monday, -7), today), isNull);
    // Senin, 28 Desember.
    expect(reviewWeekFor(nextWeek, nextWeek), monday);
    expect(reviewWeekFor(monday, nextWeek), monday);
    expect(reviewWeekFor(addDays(nextWeek, 7), nextWeek), isNull);
  });

  test('rentang tanggal dalam dua bahasa', () async {
    await initializeDateFormatting();
    expect(weekRange(monday, 'id'), '21 – 27 Desember');
    expect(weekRange(monday, 'en'), 'December 21 – 27');
    expect(weekRange(nextWeek, 'id'), '28 Des – 3 Jan');
    expect(weekRange(nextWeek, 'en'), 'Dec 28 – Jan 3');
  });
}
