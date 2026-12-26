import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/hari/daily_log_repository.dart';
import 'package:rn_questlog/features/karakter/level_emblem.dart';
import 'package:rn_questlog/features/karakter/level_row.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';
import 'package:rn_questlog/game/xp.dart';

import 'fake_auth.dart';
import 'fake_questlines.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';
import 'fake_xp.dart';

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

class _NoLog implements DailyLogRepository {
  @override
  Future<bool> open(DateTime day, {required bool plan}) async => false;
}

/// Membaca daftarnya butuh waktu, dan perubahannya bisa tidak dikabarkan.
class _LateTasks extends FakeTasks {
  var quiet = false;

  @override
  void write(void Function() change) => quiet ? change() : super.write(change);

  @override
  Stream<List<Task>> watchAll() async* {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    yield* super.watchAll();
  }
}

void main() {
  late FakeXp xp;
  late FakeTasks tasks;
  late FakeReviews reviews;
  late FakeSync sync;
  late DevicePreferences device;
  late GoRouter router;
  // Hari Rabu, supaya tidak ada ajakan mingguan.
  final day = addDays(mondayOf(today()), 2);

  setUp(() {
    xp = FakeXp();
    tasks = FakeTasks();
    reviews = FakeReviews();
    sync = FakeSync();
    device = DevicePreferences();
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double text = 1,
    bool phone = true,
    DateTime? on,
  }) async {
    debugPhoneDesign = phone;
    addTearDown(() => debugPhoneDesign = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(isSignedIn: true)..signedUpAt = DateTime(2020),
          ),
          syncServiceProvider.overrideWith((ref) => sync),
          xpRepositoryProvider.overrideWith((ref) => xp),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          reviewRepositoryProvider.overrideWith((ref) => reviews),
          questlineRepositoryProvider.overrideWith(
            (ref) => FakeQuestlines(tasks),
          ),
          dailyLogRepositoryProvider.overrideWith((ref) => _NoLog()),
          categoriesProvider.overrideWith((ref) => Stream.value(const [])),
          devicePreferencesProvider.overrideWithValue(device),
          currentDayProvider.overrideWith(() => _FixedDay(on ?? day)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    router = GoRouter.of(tester.element(find.byType(Scaffold).last));
  }

  /// Popupnya menunggu sebentar setelah XP berubah.
  Future<void> wait(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Finder inRow(String text) =>
      find.descendant(of: find.byType(LevelRow), matching: find.text(text));
  final popup = find.text('Naik Level!');

  group('baris level', () {
    testWidgets('mengikuti riwayat XP', (tester) async {
      await open(tester);
      expect(inRow('0'), findsOneWidget);
      expect(inRow('1'), findsOneWidget);
      expect(inRow('Novice'), findsOneWidget);
      expect(inRow('0/3'), findsOneWidget);

      for (final n in [1, 2, 3, 4]) {
        xp.add(10, day: day);
        await tester.pumpAndSettle();
        expect(inRow('${n.clamp(0, 3)}/3'), findsOneWidget);
      }
      await xp.addQuests([
        for (final n in [0, 1])
          XpEvent(
            source: XpSource.dailyQuest,
            day: addDays(day, -n),
            amount: dailyQuestXp,
          ),
      ]);
      await tester.pumpAndSettle();
      // Dua hari Api semangat, dan 100 XP berarti level 2.
      expect(inRow('2'), findsNWidgets(2));

      xp.choose(QuestClass.druid);
      await tester.pumpAndSettle();
      expect(inRow('Druid'), findsOneWidget);
      await wait(tester);
    });

    testWidgets('di HP memudar saat digulir', (tester) async {
      for (var i = 0; i < 20; i++) {
        tasks.seed('Tugas $i', day: day);
      }
      await open(tester);
      double opacity() => tester
          .widget<Opacity>(
            find
                .descendant(
                  of: find.byType(LevelRow),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      expect(opacity(), 1);
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -60),
      );
      await tester.pump();
      expect(opacity(), lessThan(1));
    });
  });

  group('popup Naik Level', () {
    testWidgets('sekali untuk tiap level di perangkat ini', (tester) async {
      await open(tester);
      await wait(tester);
      expect(popup, findsNothing);

      xp.add(50, day: day);
      // Animasi coret tugasnya sempat terlihat dulu.
      await tester.pump(const Duration(milliseconds: 500));
      expect(popup, findsNothing);
      await wait(tester);
      expect(popup, findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(tester.widget<LevelEmblem>(find.byType(LevelEmblem)).level, 2);
      expect(find.text('Kerja kerasmu terbayar, Arka.'), findsOneWidget);
      await tester.tap(find.widgetWithText(RelicButton, 'Lanjut'));
      await tester.pumpAndSettle();
      expect(popup, findsNothing);

      // Centangnya dibatalkan, lalu dicentang lagi.
      xp.events.clear();
      xp.add(10, day: day);
      await wait(tester);
      xp.add(50, day: day);
      await wait(tester);
      expect(popup, findsNothing);

      // Juga setelah aplikasinya dibuka lagi.
      await open(tester);
      await wait(tester);
      expect(popup, findsNothing);
    });

    testWidgets('perangkat baru: level lama tidak dirayakan lagi', (
      tester,
    ) async {
      xp.add(950, day: addDays(day, -3));
      await open(tester);
      await wait(tester);
      expect(popup, findsNothing);
      xp.add(500, day: day);
      await wait(tester);
      expect(find.text('Level 5'), findsOneWidget);
    });

    testWidgets('menunggu unduhan pertama selesai', (tester) async {
      sync = FakeSync(loaded: false);
      await open(tester);
      xp.add(950, day: day);
      await wait(tester);
      sync.states.add(const SyncState(online: true, pending: 0, loaded: true));
      await wait(tester);
      expect(popup, findsNothing);
    });

    testWidgets('juga tampil di halaman lain', (tester) async {
      await open(tester);
      await wait(tester);
      router.go('/review-minggu/${toIsoDate(addDays(day, -9))}');
      await tester.pumpAndSettle();
      xp.add(50, day: day);
      await wait(tester);
      expect(popup, findsOneWidget);
    });
  });

  testWidgets('bonus Daily Quest dilengkapi setelah dua perangkat bertemu', (
    tester,
  ) async {
    await open(tester);
    for (var i = 0; i < 3; i++) {
      xp.add(5, day: day);
    }
    await wait(tester);
    expect(
      xp.events.where((event) => event.source == XpSource.dailyQuest),
      hasLength(1),
    );
  });

  testWidgets('Review Minggu: angka seminggu, XP tiap tugas, dan bonusnya', (
    tester,
  ) async {
    final lastWeek = addDays(mondayOf(day), -7);
    final id = tasks.seed('Laporan', day: lastWeek);
    tasks.tasks[id]!['completed_at'] = lastWeek
        .add(const Duration(hours: 9))
        .toIso8601String();
    tasks.tasks[id]!['earned_xp'] = 25;
    xp
      ..add(25, day: lastWeek)
      ..add(300, day: day);
    await open(tester);
    router.go('/review-minggu/${toIsoDate(lastWeek)}');
    await tester.pumpAndSettle();
    expect(find.text('25'), findsOneWidget);
    expect(find.text('XP didapat'), findsOneWidget);
    expect(find.textContaining('+25 XP'), findsOneWidget);
    await tester.tap(find.widgetWithText(RelicButton, 'Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Review selesai'), findsOneWidget);
    expect(find.text('+50 XP'), findsOneWidget);
    await wait(tester);
  });

  testWidgets('Rencanakan Hari Ini menunggu unduhan pertama, kecuali offline', (
    tester,
  ) async {
    sync = FakeSync(loaded: false);
    await open(tester);
    router.go('/rencana-hari');
    await tester.pumpAndSettle();
    final next = find.widgetWithText(RelicButton, 'Lanjut');
    expect(tester.widget<RelicButton>(next).onPressed, isNull);

    // Sisa kemarin baru datang bersama unduhannya.
    tasks.seed('Tertinggal', day: addDays(day, -1));
    sync.states.add(const SyncState(online: true, pending: 0, loaded: true));
    await tester.pumpAndSettle();
    expect(find.text('Bereskan sisa kemarin'), findsOneWidget);
    expect(find.text('Tertinggal'), findsOneWidget);
    expect(tester.widget<RelicButton>(next).onPressed, isNotNull);

    tasks.tasks.clear();
    sync = FakeSync(loaded: false, online: false);
    await open(tester);
    router.go('/rencana-hari');
    await tester.pumpAndSettle();
    expect(find.text('Apa yang dikerjakan hari ini?'), findsOneWidget);
    expect(tester.widget<RelicButton>(next).onPressed, isNotNull);
  });

  testWidgets('Rencanakan Hari Ini tidak memakai daftar dari sebelum unduhan', (
    tester,
  ) async {
    for (final early in [true, false]) {
      final late = tasks = _LateTasks();
      sync = FakeSync(loaded: false);
      await open(tester);
      if (early) router.go('/rencana-hari');
      await tester.pumpAndSettle();

      // Datanya sudah ada, tetapi daftarnya belum mengabarkan perubahan.
      late
        ..quiet = true
        ..seed('Tertinggal', day: addDays(day, -1));
      sync.states.add(const SyncState(online: true, pending: 0, loaded: true));
      await tester.pump();
      if (!early) router.go('/rencana-hari');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('Bereskan sisa kemarin'), findsOneWidget);
      expect(find.text('Tertinggal'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Rencanakan Hari Ini memilih ulang langkahnya kalau unduhannya '
      'baru selesai setelah dianggap offline', (tester) async {
    for (final touched in [false, true]) {
      tasks = FakeTasks()..seed('Buku', day: addDays(day, 3));
      sync = FakeSync(loaded: false, online: false);
      await open(tester);
      router.go('/rencana-hari');
      await tester.pumpAndSettle();
      expect(find.text('Apa yang dikerjakan hari ini?'), findsOneWidget);
      if (touched) {
        await tester.tap(find.text('Buku'));
        await tester.pumpAndSettle();
      }

      tasks.seed('Tertinggal', day: addDays(day, -1));
      sync.states.add(const SyncState(online: true, pending: 0, loaded: true));
      await tester.pumpAndSettle();
      // Yang sudah mulai memilih tidak dipindahkan.
      expect(
        find.text('Bereskan sisa kemarin'),
        touched ? findsNothing : findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('muat di layar kecil dan huruf besar', (tester) async {
    for (final (size, phone) in const [
      (Size(320, 568), true),
      (Size(1000, 640), false),
    ]) {
      for (final text in [1.0, 2.0]) {
        xp = FakeXp();
        device = DevicePreferences();
        await open(tester, size: size, text: text, phone: phone);
        await wait(tester);
        xp.add(18950, day: day);
        await wait(tester);
        expect(popup, findsOneWidget);
        expect(tester.takeException(), isNull, reason: '$size $text');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
