import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_checkbox.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/hari/day_choices.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/minggu/week_plan.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/questline/questline_view.dart';
import 'package:rn_questlog/features/tugas/missed_switch.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';
import 'package:rn_questlog/features/tugas/today_plan.dart';

import 'fake_auth.dart';
import 'fake_questlines.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

void main() {
  /// Rabu minggu ini, supaya hasilnya sama di hari apa pun tesnya jalan.
  final monday = mondayOf(today());
  final wednesday = addDays(monday, 2);
  final tuesday = addDays(monday, 1);

  group('aturan', () {
    Task task(
      String id, {
      bool missed = false,
      bool done = false,
      DateTime? planned,
      DateTime? due,
      DateTime? focusWeek,
      String? questline,
      int position = 0,
    }) => Task(
      id: id,
      title: id,
      missedAt: missed ? '2026-01-01T00:00:00Z' : null,
      completedAt: done ? '2026-01-01T00:00:00Z' : null,
      plannedDate: planned,
      dueDate: due,
      focusDate: wednesday,
      focusOrder: 1,
      focusWeek: focusWeek,
      questlineId: questline,
      position: position,
    );

    test('pilihan Terlewat hanya mulai sehari setelah tenggat', () {
      expect(task('a', due: tuesday).canBeMissed(wednesday), isTrue);
      expect(task('a', due: wednesday).canBeMissed(wednesday), isFalse);
      expect(task('a', planned: tuesday).canBeMissed(wednesday), isFalse);
      expect(task('a', due: tuesday, done: true).canBeMissed(wednesday), false);
      expect(
        task('a', due: tuesday, missed: true).canBeMissed(wednesday),
        false,
      );
    });

    test('hilang dari Hari Ini dan semua perencanaan', () {
      final list = [
        task('hilang', missed: true, planned: tuesday, due: tuesday),
      ];
      final plan = TodayPlan.of(list, wednesday);
      expect(plan.isEmpty, isTrue);
      expect(plan.focus, isEmpty);
      expect(list.single.lateSince(wednesday), isNull);
      expect(yesterdayLeftovers(list, wednesday), isEmpty);
      expect(DayChoices.of(list, wednesday).isEmpty, isTrue);
      expect(leftoversBefore(list, addDays(monday, 7)), isEmpty);
      expect(pendingInReview(list, monday, wednesday), isEmpty);
      expect(focusChoices(list, monday), isEmpty);
    });

    test('Weekly: di hari rencana, kalau tidak ada di hari tenggat', () {
      final list = [
        task('rencana', missed: true, planned: monday, due: tuesday),
        task('tenggat', missed: true, due: tuesday),
        task('fokus', missed: true, due: tuesday, focusWeek: monday),
      ];
      final week = WeekPlan.of(list, monday, wednesday);
      expect([for (final t in week.days[0].missed) t.id], ['rencana']);
      expect([for (final t in week.days[1].missed) t.id], ['tenggat', 'fokus']);
      expect(week.days[1].open, isEmpty);
      expect(week.unscheduled, isEmpty);
      // Tetap di Fokus Minggu dan dihitung belum selesai.
      expect(week.focus.single.id, 'fokus');
      expect(week.focusDone, 0);
    });

    test('Weekly hari ini: tetap tampil, bukan sebagai yang belum selesai', () {
      final week = WeekPlan.of(
        [task('a', missed: true, planned: wednesday, due: tuesday)],
        monday,
        wednesday,
      );
      expect(week.days[2].open, isEmpty);
      expect(week.days[2].missed.single.id, 'a');
    });

    test('questline: dilompati, persennya jujur, dan bisa ditutup', () {
      const questline = Questline(
        id: 'q',
        name: 'Skripsi',
        shape: QuestShape.staged,
        sections: [],
      );
      final tasks = [
        for (var i = 0; i < 8; i++)
          task('s$i', done: true, questline: 'q', position: i),
        task('x', missed: true, due: tuesday, questline: 'q', position: 8),
      ];
      final view = QuestlineView(questline, tasks);
      expect((view.done, view.total, view.missed), (8, 9, 1));
      expect(view.percent, 89);
      expect(view.next, isNull);
      expect(view.nearestDue, isNull);
      expect(view.toSend(monday), isEmpty);
      expect(view.current, isNull);
      expect(view.isReadyToClose, isTrue);
    });
  });

  group('database', () {
    late Directory folder;
    late PowerSyncDatabase db;
    late TaskRepository tasks;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('questlog-tes');
      db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
      await db.initialize();
      tasks = TaskRepository(db, '3f0c8a52-6d1b-4b7e-9a57-0f4f4f1f2a11');
    });

    tearDown(() async {
      await db.close();
      await folder.delete(recursive: true);
    });

    Future<Object?> missedAt(String id) async => (await db.get(
      'SELECT missed_at FROM tasks WHERE id = ?',
      [id],
    ))['missed_at'];

    test('ditandai, dibuka lagi, dan yang selesai tidak bisa', () async {
      final id = await tasks.add('Laporan', dueDate: addDays(today(), -2));
      await tasks.setMissed(id, missed: true);
      expect(await missedAt(id), isNotNull);
      await tasks.setMissed(id, missed: false);
      expect(await missedAt(id), isNull);
      await tasks.setDone(id, done: true);
      await tasks.setMissed(id, missed: true);
      expect(await missedAt(id), isNull);
      expect(await db.getAll('SELECT * FROM xp_events'), isNotEmpty);
    });

    test('tenggat ke hari ini atau sesudahnya membatalkan Terlewat', () async {
      final id = await tasks.add('Laporan', dueDate: addDays(today(), -2));
      await tasks.setMissed(id, missed: true);
      await tasks.setDueDate(id, addDays(today(), -1));
      expect(await missedAt(id), isNotNull);
      await tasks.setDueDate(id, today());
      expect(await missedAt(id), isNull);
      await tasks.setMissed(id, missed: true);
      await tasks.setDueDate(id, null);
      expect(await missedAt(id), isNull);
    });

    test('settle menandai, dan tidak menambah XP', () async {
      final id = await tasks.add('Laporan', dueDate: addDays(today(), -2));
      await tasks.settle(monday, missed: [id]);
      expect(await missedAt(id), isNotNull);
      expect(await db.getAll('SELECT * FROM xp_events'), isEmpty);
    });

    test('memilih fokus minggu tidak melepas yang terlewat', () async {
      final missed = await tasks.add('Lama', dueDate: addDays(today(), -2));
      final open = await tasks.add('Baru');
      await tasks.setWeekFocus(monday, [missed, open]);
      await tasks.setMissed(missed, missed: true);
      await tasks.setWeekFocus(monday, const []);
      final rows = await db.getAll(
        'SELECT id FROM tasks WHERE focus_week IS NOT NULL',
      );
      expect([for (final row in rows) row['id']], [missed]);
    });
  });

  group('layar', () {
    late FakeTasks tasks;
    late FakeReviews reviews;

    setUp(() {
      tasks = FakeTasks();
      reviews = FakeReviews();
    });

    Future<void> open(
      WidgetTester tester, {
      required String path,
      Size size = const Size(390, 1400),
      Locale locale = const Locale('id'),
      bool phone = true,
      double text = 1,
    }) async {
      debugPhoneDesign = phone;
      addTearDown(() => debugPhoneDesign = null);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      reviews.reviewed[addDays(monday, -7)] = wednesday;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              FakeAuth(isSignedIn: true)..signedUpAt = DateTime(2020),
            ),
            syncServiceProvider.overrideWith((ref) => FakeSync()),
            taskRepositoryProvider.overrideWith((ref) => tasks),
            reviewRepositoryProvider.overrideWith((ref) => reviews),
            questlineRepositoryProvider.overrideWith(
              (ref) => FakeQuestlines(tasks),
            ),
            categoriesProvider.overrideWith((ref) => Stream.value(const [])),
            devicePreferencesProvider.overrideWithValue(DevicePreferences()),
            currentDayProvider.overrideWith(() => _FixedDay(wednesday)),
          ],
          child: const QuestLogApp(),
        ),
      );
      await tester.pumpAndSettle();
      if (path != '/hari-ini') {
        GoRouter.of(tester.element(find.byType(Scaffold).first)).push(path);
        await tester.pumpAndSettle();
      }
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      await Scrollable.ensureVisible(finder.evaluate().first, alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    /// Tenggatnya kemarin.
    Future<String> overdue(String title) async {
      final id = tasks.seed(title, day: tuesday);
      await tasks.setDueDate(id, tuesday);
      return id;
    }

    RelicCheckbox box(WidgetTester tester, String title) => tester.widget(
      find
          .byWidgetPredicate((w) => w is RelicCheckbox && w.label == title)
          .first,
    );
    Task read(String id) => tasks.all.firstWhere((task) => task.id == id);
    RelicChip chip(WidgetTester tester, String label) =>
        tester.widget(find.widgetWithText(RelicChip, label));

    testWidgets('Rencanakan Hari Ini: sakelar meredupkan jadwal', (
      tester,
    ) async {
      final id = await overdue('Laporan');
      // Hanya lewat hari rencana: tanpa sakelar.
      tasks.seed('Cuci motor', day: tuesday);
      await open(tester, path: '/rencana-hari');
      expect(find.byType(MissedSwitch), findsOneWidget);
      await tap(tester, find.widgetWithText(RelicChip, 'Hari ini').first);
      await tap(tester, find.byType(MissedSwitch));
      final chips = find.widgetWithText(RelicChip, 'Hari ini');
      expect(tester.widget<RelicChip>(chips.first).onTap, isNull);
      expect(tester.widget<RelicChip>(chips.first).selected, isFalse);
      expect(
        tester
            .widget<RelicChip>(find.widgetWithText(RelicChip, 'Hapus').first)
            .onTap,
        isNotNull,
      );
      expect(find.textContaining('erlewat, kemarin'), findsOneWidget);
      // Belum tersimpan sebelum Lanjut.
      expect(read(id).isMissed, isFalse);
      await tap(tester, find.text('Lanjut'));
      expect(read(id).isMissed, isTrue);
      expect(read(id).plannedDate, tuesday);
    });

    testWidgets('Review Minggu: sakelar dan catatannya', (tester) async {
      final id = await overdue('Laporan');
      await open(
        tester,
        path: '/review-minggu/${toIsoDate(monday)}',
        locale: const Locale('en'),
      );
      await tap(tester, find.text('Next'));
      expect(
        find.text("Missed: stays on record, won't ask again."),
        findsOneWidget,
      );
      await tap(tester, find.byType(MissedSwitch));
      expect(chip(tester, 'Keep for later').onTap, isNull);
      expect(chip(tester, 'Delete').onTap, isNotNull);
      await tap(tester, find.text('Next'));
      expect(read(id).isMissed, isTrue);
    });

    testWidgets('Rencanakan Minggu tidak punya sakelar', (tester) async {
      final id = tasks.seed('Laporan', day: addDays(monday, -3));
      await tasks.setDueDate(id, addDays(monday, -3));
      await open(tester, path: '/rencana-minggu/${toIsoDate(monday)}');
      expect(find.text('Laporan'), findsOneWidget);
      expect(find.byType(MissedSwitch), findsNothing);
    });

    testWidgets('Detail Tugas: tandai lalu buka lagi', (tester) async {
      final id = await overdue('Laporan');
      await open(tester, path: '/hari-ini');
      await tap(tester, find.text('Laporan'));
      expect(find.text('Sudah tidak bisa dikumpulkan?'), findsOneWidget);
      await tap(tester, find.text('Biarkan terlewat'));
      expect(read(id).isMissed, isTrue);
      expect(find.text('Dibiarkan terlewat'), findsOneWidget);
      expect(box(tester, 'Laporan').missed, isTrue);
      await tap(tester, find.text('Buka lagi'));
      expect(read(id).isMissed, isFalse);
    });

    testWidgets('Detail Tugas hari tenggat tidak menawarkan', (tester) async {
      final id = tasks.seed('Laporan', day: wednesday);
      await tasks.setDueDate(id, wednesday);
      await open(tester, path: '/hari-ini');
      await tap(tester, find.text('Laporan'));
      expect(find.text('Biarkan terlewat'), findsNothing);
    });

    testWidgets('Hari Ini tidak menampilkannya', (tester) async {
      await tasks.setMissed(await overdue('Laporan'), missed: true);
      await open(tester, path: '/hari-ini');
      expect(find.text('Laporan'), findsNothing);
    });

    testWidgets('Cari: bagian dan filter Terlewat', (tester) async {
      await tasks.setMissed(await overdue('Laporan lab'), missed: true);
      tasks.seed('Laporan kas', day: wednesday);
      await open(tester, path: '/cari');
      await tester.enterText(find.byType(TextField), 'laporan');
      await tester.pumpAndSettle();
      expect(find.text('TERLEWAT'), findsOneWidget);
      expect(box(tester, 'Laporan lab').missed, isTrue);
      await tap(tester, find.widgetWithText(RelicChip, 'Status'));
      await tap(tester, find.text('Terlewat').last);
      expect(find.text('Laporan lab', findRichText: true), findsOneWidget);
      expect(find.text('Laporan kas', findRichText: true), findsNothing);
    });

    testWidgets('Weekly HP: ringkasan, fokus, dan tidak bisa dicentang', (
      tester,
    ) async {
      final id = await overdue('Laporan');
      await tasks.setWeekFocus(monday, [id]);
      await tasks.setMissed(id, missed: true);
      await open(tester, path: '/hari-ini');
      await tester.tap(find.text('Weekly').last);
      await tester.pumpAndSettle();
      expect(find.text('1 terlewat'), findsOneWidget);
      expect(find.text('Terlewat'), findsOneWidget);
      expect(box(tester, 'Laporan').missed, isTrue);
      await tap(tester, find.byType(RelicCheckbox).first);
      expect(read(id).isDone, isFalse);
    });

    testWidgets('Weekly web: hari yang lewat diberi tanda', (tester) async {
      await tasks.setMissed(await overdue('Laporan'), missed: true);
      await open(
        tester,
        path: '/hari-ini',
        phone: false,
        size: const Size(1280, 900),
      );
      await tester.tap(find.text('Weekly').last);
      await tester.pumpAndSettle();
      expect(find.text('1 terlewat'), findsOneWidget);
      expect(find.text('0 belum'), findsNothing);
      expect(find.text('1 belum'), findsNothing);
    });

    testWidgets('Questline: jumlahnya disebut', (tester) async {
      await open(tester, path: '/hari-ini');
      final questlines = FakeQuestlines(tasks);
      final quest = await questlines.create(
        QuestlineDraft()
          ..name = 'Skripsi'
          ..shape = QuestShape.list,
      );
      final id = await overdue('Laporan');
      await tasks.setQuestline(id, questlineId: quest);
      await tasks.setMissed(id, missed: true);
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push('/questline/$quest');
      await tester.pumpAndSettle();
      expect(
        find.textContaining('1 terlewat', findRichText: true),
        findsOneWidget,
      );
      expect(box(tester, 'Laporan').missed, isTrue);
    });

    testWidgets('huruf besar di HP kecil tidak meluap', (tester) async {
      await overdue('Kumpulkan laporan praktikum basis data');
      await open(
        tester,
        path: '/rencana-hari',
        size: const Size(320, 640),
        text: 1.6,
      );
      await tap(tester, find.byType(MissedSwitch));
      expect(tester.takeException(), isNull);
    });
  });
}
