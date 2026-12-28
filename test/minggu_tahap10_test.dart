import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/minggu/week_board.dart';
import 'package:rn_questlog/features/minggu/week_plan.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_icons.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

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
  /// Rabu minggu ini.
  final monday = mondayOf(today());
  final wednesday = addDays(monday, 2);
  late FakeTasks tasks;
  late FakeQuestlines questlines;

  setUp(() {
    tasks = FakeTasks();
    questlines = FakeQuestlines(tasks);
  });

  /// Tugas dengan hari, minggu, dan tenggat yang diatur sendiri.
  String seed(
    String title, {
    DateTime? day,
    DateTime? week,
    DateTime? due,
    DateTime? done,
    DateTime? missed,
  }) {
    final id = tasks.seed(title);
    tasks.tasks[id]!
      ..['planned_date'] = day?.toIso8601String()
      ..['planned_week'] = week?.toIso8601String()
      ..['due_date'] = due?.toIso8601String()
      ..['completed_at'] = done?.toIso8601String()
      ..['missed_at'] = missed?.toIso8601String();
    return id;
  }

  Task named(String title) => tasks.all.firstWhere((t) => t.title == title);
  List<String> titles(Iterable<Task> list) => [for (final t in list) t.title];

  /// Questline "Skripsi" dengan tujuh tugas di Bab 1.
  Future<String> questline() async {
    final draft = QuestlineDraft()
      ..name = 'Skripsi'
      ..sections = [
        DraftSection('Bab 1')
          ..tasks.addAll([for (var i = 1; i <= 7; i++) DraftTask('Q$i')]),
      ];
    return questlines.create(draft);
  }

  test('pengelompokan pilihan fokus dan isi langkah tiga', () async {
    final id = await questline();
    seed('Telat', due: addDays(monday, -1));
    seed('Minggu ini', due: addDays(monday, 6), week: addDays(monday, 7));
    seed('Depan', due: addDays(monday, 7));
    seed('Selesai', due: monday, done: today());
    seed('Terlewat', due: monday, missed: today());
    seed('Bebas');
    tasks.tasks[named('Q1').id]!['planned_week'] = monday.toIso8601String();

    expect(titles(dueInWeek(tasks.all, monday)), ['Telat', 'Minggu ini']);
    expect(titles(otherChoices(tasks.all, monday)), ['Depan', 'Bebas']);
    expect(titles(spreadTasks(tasks.all, monday)), contains('Q1'));
    expect(titles(spreadTasks(tasks.all, monday)), isNot(contains('Q2')));

    // Tugas questline yang sudah jadi fokus sendiri tidak hilang diam-diam.
    await tasks.setWeekFocus(monday, [named('Q2').id]);
    expect(titles(otherChoices(tasks.all, monday)), contains('Q2'));

    final changes = tickChanges(tasks.all.where((t) => t.questlineId == id), {
      named('Q1').id: false,
      named('Q3').id: true,
      named('Q4').id: false,
    }, monday);
    expect(changes.take, [named('Q3').id]);
    expect(changes.drop, [named('Q1').id]);
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 1600),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(isSignedIn: true)..signedUpAt = DateTime(2020),
          ),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          questlineRepositoryProvider.overrideWith((ref) => questlines),
          reviewRepositoryProvider.overrideWith((ref) => FakeReviews()),
          categoriesProvider.overrideWith((ref) => Stream.value(const [])),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
          currentDayProvider.overrideWith(() => _FixedDay(wednesday)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('langkah dua: centang tugas questline, lalu langkah tiga', (
    tester,
  ) async {
    await questline();
    final otherWeek = addDays(monday, 9);
    tasks.tasks[named('Q1').id]!['planned_date'] = wednesday.toIso8601String();
    tasks.tasks[named('Q2').id]!['planned_week'] = monday.toIso8601String();
    tasks.tasks[named('Q3').id]!['planned_date'] = otherWeek.toIso8601String();
    for (var i = 4; i <= 7; i++) {
      tasks.tasks[named('Q$i').id]!['planned_date'] = null;
    }
    seed('Pajak', due: addDays(monday, 1));
    seed('Cuci');

    await open(tester);
    await tap(tester, find.text('Rencanakan Minggu'));
    expect(find.text('TENGGAT MINGGU INI'), findsOneWidget);
    expect(find.text('TUGAS LAIN'), findsOneWidget);
    expect(find.text('Q1'), findsNothing);

    await tap(tester, find.text('Skripsi: Bab 1'));
    expect(find.text('2 dari 7'), findsOneWidget);
    expect(find.text('Q5'), findsOneWidget);
    expect(find.text('Q6'), findsNothing);
    await tap(tester, find.text('2 tugas lagi'));
    expect(find.text('Q7'), findsOneWidget);

    await tap(tester, find.text('Q2')); // dilepas
    await tap(tester, find.text('Q3')); // pindah dari minggu lain
    await tap(tester, find.text('Q4'));
    expect(find.text('3 dari 7'), findsOneWidget);
    expect(named('Q4').plannedWeek, isNull); // belum tersimpan

    // Melepas questline membuang centang yang belum disimpan.
    await tap(tester, find.text('Skripsi: Bab 1'));
    await tap(tester, find.text('Skripsi: Bab 1'));
    expect(find.text('2 dari 7'), findsOneWidget);
    await tap(tester, find.text('Q2'));
    await tap(tester, find.text('Q3'));
    await tap(tester, find.text('Q4'));
    await tap(tester, find.text('Lanjut'));

    expect(named('Q1').plannedDate, wednesday);
    expect(named('Q2').plannedWeek, isNull);
    expect(named('Q3').plannedDate, isNull);
    expect(named('Q3').plannedWeek, monday);
    expect(named('Q4').plannedWeek, monday);
    expect(named('Q5').plannedWeek, isNull);

    expect(find.text('Kapan mau dikerjakan?'), findsOneWidget);
    for (final title in ['Q1', 'Q3', 'Q4']) {
      expect(find.text(title), findsOneWidget);
    }
    for (final title in ['Q2', 'Q5', 'Q7']) {
      expect(find.text(title), findsNothing);
    }
  });

  testWidgets('langkah dua muat di layar kecil dan huruf besar', (
    tester,
  ) async {
    await questline();
    for (var i = 1; i <= 8; i++) {
      seed('Tugas dengan judul yang agak panjang nomor $i', due: monday);
      seed('Lain $i');
    }
    for (final (size, scale, wide) in [
      (const Size(320, 560), 2.0, false),
      (const Size(1280, 800), 1.0, true),
      (const Size(1000, 480), 2.0, true),
    ]) {
      debugPhoneDesign = !wide;
      addTearDown(() => debugPhoneDesign = null);
      await open(tester, size: size, textScale: scale);
      tester
          .element(find.byType(Scaffold).last)
          .push('/rencana-minggu/${toIsoDate(monday)}');
      await tester.pumpAndSettle();
      if (find.text('Apa yang harus beres?').evaluate().isEmpty) {
        fail('bukan langkah dua');
      }
      final quest = find.text('Skripsi: Bab 1');
      if (quest.evaluate().isNotEmpty) await tap(tester, quest);
      expect(tester.takeException(), isNull, reason: '$size x$scale');
    }
  });

  group('hari lewat di web', () {
    void web() {
      debugPhoneDesign = false;
      addTearDown(() => debugPhoneDesign = null);
    }

    /// Senin berisi selesai, belum, dan terlewat. Selasa satu tugas selesai.
    void seedPast() {
      final tuesday = addDays(monday, 1);
      seed('Terlewat Senin', day: monday, due: monday, missed: today());
      seed('Belum Senin', day: monday, due: monday);
      seed('Beres Senin', day: monday, done: today());
      seed('Beres Selasa', day: tuesday, done: today());
    }

    double yOf(WidgetTester tester, String title) =>
        tester.getTopLeft(find.text(title).first).dy;

    testWidgets('dibuka, diurutkan, diganti, lalu ditutup', (tester) async {
      web();
      seedPast();
      await open(tester, size: const Size(1280, 900));
      expect(find.text('Beres Senin'), findsNothing);
      expect(find.text('1 belum'), findsOneWidget);

      await tap(tester, find.text('1 belum'));
      expect(find.text('1 selesai, 1 belum, 1 terlewat'), findsOneWidget);
      expect(yOf(tester, 'Beres Senin'), lessThan(yOf(tester, 'Belum Senin')));
      expect(
        yOf(tester, 'Belum Senin'),
        lessThan(yOf(tester, 'Terlewat Senin')),
      );

      // Membuka hari lain menutup yang sebelumnya.
      await tap(tester, find.text('1 selesai'));
      expect(find.text('Beres Selasa'), findsOneWidget);
      expect(find.text('Beres Senin'), findsNothing);

      await tap(tester, find.byTooltip('Tutup'));
      expect(find.text('Beres Selasa'), findsNothing);

      await tap(tester, find.text('1 belum'));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Beres Senin'), findsNothing);

      // Ganti minggu menutupnya.
      await tap(tester, find.text('1 belum'));
      await tap(tester, find.byTooltip('Minggu berikutnya'));
      await tap(tester, find.byTooltip('Minggu sebelumnya'));
      expect(find.text('Beres Senin'), findsNothing);
    });

    testWidgets('tugas belum selesai bisa ditarik ke hari ini', (tester) async {
      web();
      seedPast();
      await open(tester, size: const Size(1280, 900));
      await tap(tester, find.text('1 belum'));
      final drag = await tester.startGesture(
        tester.getCenter(find.text('Belum Senin').first),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveTo(
        tester.getCenter(
          find.descendant(
            of: find.byType(WeekBoard),
            matching: find.text('Tambah tugas'),
          ),
        ),
      );
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();
      expect(named('Belum Senin').plannedDate, wednesday);
    });

    testWidgets('jendela sempit, huruf besar, dan animasi mati', (
      tester,
    ) async {
      web();
      seedPast();
      await questline();
      tasks.tasks[named('Q1').id]!['planned_date'] = addDays(
        monday,
        3,
      ).toIso8601String();
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      for (final (width, scale) in [
        (1000.0, 1.0),
        (1024.0, 2.0),
        (1280.0, 2.0),
      ]) {
        await open(tester, size: Size(width, 700), textScale: scale);
        final badges = find.byType(QuestBadge).evaluate().length;
        await tester.ensureVisible(find.text('1 belum'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('1 belum'));
        // Tanpa animasi langsung jadi.
        await tester.pump();
        expect(find.text('Beres Senin'), findsOneWidget, reason: '$width');
        await tester.pumpAndSettle();
        final error = tester.takeException();
        if (error is FlutterError) debugPrint(error.toStringDeep());
        expect(error, isNull, reason: '$width x$scale');
        if (width == 1000) {
          expect(find.byType(QuestBadge).evaluate().length, badges - 1);
        }
      }
    });
  });
}
