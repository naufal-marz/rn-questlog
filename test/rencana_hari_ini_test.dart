import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:rn_questlog/core/l10n/app_localizations.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_labels.dart';
import 'package:rn_questlog/features/tugas/today_plan.dart';

void main() {
  final day = DateTime(2026, 12, 24);
  final yesterday = DateTime(2026, 12, 23);
  final tomorrow = DateTime(2026, 12, 25);

  Task task(
    String title, {
    DateTime? planned,
    DateTime? due,
    DateTime? done,
    int? focus,
    DateTime? focusDate,
    Priority? priority,
  }) => Task(
    id: title,
    title: title,
    plannedDate: planned,
    dueDate: due,
    completedAt: done?.toUtc().toIso8601String(),
    focusDate: focus == null ? null : focusDate ?? day,
    focusOrder: focus,
    priority: priority,
  );

  ({String focus, String overdue, String others, String done}) split(
    List<Task> tasks,
  ) {
    final plan = TodayPlan.of(tasks, day);
    String titles(List<Task> list) => list.map((t) => t.title).join(' ');
    return (
      focus: titles(plan.focus),
      overdue: titles(plan.overdue),
      others: titles(plan.others),
      done: titles(plan.done),
    );
  }

  test('hanya tugas untuk hari ini yang tampil', () {
    expect(
      split([
        task('hari-ini', planned: day),
        task('tenggat-hari-ini', due: day),
        task('besok', planned: tomorrow),
        task('tenggat-besok', due: tomorrow),
        task('tanpa-hari'),
      ]),
      (focus: '', overdue: '', others: 'hari-ini tenggat-hari-ini', done: ''),
    );
  });

  test('terlambat: tenggat atau hari dikerjakannya sudah lewat', () {
    expect(
      split([
        task('rencana-kemarin', planned: yesterday),
        task('tenggat-lama', planned: day, due: DateTime(2026, 12, 20)),
        task('tenggat-lewat-dipindah', planned: tomorrow, due: yesterday),
        task('tenggat-hari-ini', planned: day, due: day),
        task('sudah-selesai', due: yesterday, done: DateTime(2026, 12, 23, 9)),
      ]),
      (
        focus: '',
        overdue: 'tenggat-lama rencana-kemarin tenggat-lewat-dipindah',
        others: 'tenggat-hari-ini',
        done: '',
      ),
    );
  });

  test(
    'fokus diurutkan, tidak tampil dua kali, dan tetap ada saat selesai',
    () {
      expect(
        split([
          task('dua', planned: day, focus: 2),
          task('satu', planned: yesterday, focus: 1),
          task('tiga', planned: day, focus: 3, done: DateTime(2026, 12, 24, 8)),
          task('kemarin', planned: day, focus: 1, focusDate: yesterday),
          task('pindah', planned: tomorrow, focus: 1),
        ]),
        (focus: 'satu dua tiga', overdue: '', others: 'kemarin', done: ''),
      );
    },
  );

  test('fokus dari dua perangkat tetap paling banyak tiga', () {
    expect(
      split([
        task('a', planned: day, focus: 1),
        task('b', focus: 1),
        task('c', planned: day, focus: 2),
        task('d', focus: 2),
      ]),
      (focus: 'a b c', overdue: '', others: 'd', done: ''),
    );
  });

  test('selesai dihitung menurut jam perangkat', () {
    expect(
      split([
        task('dini-hari', done: DateTime(2026, 12, 24, 0, 1)),
        task('malam', done: DateTime(2026, 12, 24, 23, 59)),
        task('tadi-malam', done: DateTime(2026, 12, 23, 23, 59)),
      ]),
      (focus: '', overdue: '', others: '', done: 'malam dini-hari'),
    );
  });

  test('prioritas tinggi di atas, sisanya sesuai urutan dicatat', () {
    expect(
      split([
        task('biasa-1', planned: day),
        task('rendah', planned: day, priority: Priority.low),
        task('biasa-2', planned: day),
        task('tinggi', planned: day, priority: Priority.high),
      ]).others,
      'tinggi rendah biasa-1 biasa-2',
    );
  });

  test('keterangan tugas', () async {
    await initializeDateFormatting('id');
    final l10n = lookupAppLocalizations(const Locale('id'));
    String info(Task task, {QuestClass? playerClass}) => taskInfo(
      task,
      today: day,
      categories: const [
        Category(id: 'k', defaultKey: 'study', questClass: QuestClass.scholar),
      ],
      playerClass: playerClass,
      l10n: l10n,
    );
    expect(info(const Task(id: '1', title: '')), 'Mudah, 10 XP');
    // XP yang tertulis sudah termasuk bonus class.
    const hard = Task(
      id: '1',
      title: '',
      categoryId: 'k',
      difficulty: Difficulty.hard,
    );
    expect(info(hard), 'Kuliah · sulit, 50 XP');
    expect(
      info(hard, playerClass: QuestClass.scholar),
      'Kuliah · sulit, 60 XP',
    );
    expect(info(hard, playerClass: QuestClass.monk), 'Kuliah · sulit, 50 XP');
    expect(
      info(Task(id: '1', title: '', categoryId: 'k', dueDate: yesterday)),
      'Kuliah · tenggat kemarin',
    );
    expect(
      info(
        Task(
          id: '1',
          title: '',
          subtasksDone: 2,
          subtasksTotal: 5,
          dueDate: DateTime(2026, 12, 27),
        ),
      ),
      'Sub-tugas 2/5 · tenggat Min',
    );
    expect(info(task('', planned: DateTime(2026, 12, 3))), 'Rencana 3 Des');
    expect(info(task('', planned: day, done: day)), 'Selesai');
    // Dua tanggal hanya kalau tenggatnya tidak menjelaskan alasan terlambat.
    expect(
      info(task('', planned: yesterday, due: DateTime(2026, 12, 29))),
      'Rencana kemarin · tenggat Sel',
    );
    expect(
      info(task('', planned: yesterday, due: yesterday)),
      'Tenggat kemarin',
    );
  });
}
