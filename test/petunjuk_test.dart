import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/navigation/router.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/swipe_to_delete.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/habit/habit_repository.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/petunjuk/hint.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_habits.dart';
import 'fake_questlines.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';
import 'fake_xp.dart';

class FakeHints implements HintRepository {
  /// Kosong berarti profilnya belum sampai.
  Set<Hint>? seen = {};
  final _changed = StreamController<void>.broadcast();

  /// Semua sudah dilihat kecuali [hint].
  void only(Hint hint) {
    seen = {...Hint.values}..remove(hint);
    _changed.add(null);
  }

  @override
  Stream<Set<Hint>?> watch() async* {
    yield seen == null ? null : {...seen!};
    yield* _changed.stream.map((_) => seen == null ? null : {...seen!});
  }

  @override
  Future<void> mark(Hint hint) async {
    seen?.add(hint);
    _changed.add(null);
  }

  @override
  Future<void> replay() async {
    seen = {};
    _changed.add(null);
  }
}

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

void main() {
  // Hari Rabu, supaya tidak ada ajakan mingguan.
  final day = addDays(mondayOf(today()), 2);
  late FakeTasks tasks;
  late FakeHints hints;
  late FakeXp xp;

  setUp(() {
    tasks = FakeTasks();
    hints = FakeHints();
    xp = FakeXp();
  });

  /// Cukup lama untuk menunggu layarnya tenang.
  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    String language = 'id',
    double textScale = 1,
    Brightness brightness = Brightness.light,
    bool still = false,
  }) async {
    final monday = mondayOf(day);
    final reviews = FakeReviews()
      ..reviewed[monday] = day
      ..reviewed[addDays(monday, -7)] = day;
    // Jendela lebar dipakai sebagai versi web.
    debugPhoneDesign = size.width < 1000;
    addTearDown(() => debugPhoneDesign = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final platform = tester.platformDispatcher;
    platform
      ..localesTestValue = [Locale(language)]
      ..textScaleFactorTestValue = textScale
      ..platformBrightnessTestValue = brightness
      ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        disableAnimations: still,
      );
    addTearDown(platform.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuth(isSignedIn: true)),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          xpRepositoryProvider.overrideWith((ref) => xp),
          habitRepositoryProvider.overrideWith((ref) => FakeHabits()),
          reviewRepositoryProvider.overrideWith((ref) => reviews),
          questlineRepositoryProvider.overrideWith(
            (ref) => FakeQuestlines(tasks),
          ),
          categoriesProvider.overrideWith((ref) => Stream.value(const [])),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
          currentDayProvider.overrideWith(() => _FixedDay(day)),
          hintRepositoryProvider.overrideWith((ref) => hints),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> go(WidgetTester tester, String path) async {
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
        .read(routerProvider)
        .go(path);
    await tester.pumpAndSettle();
  }

  final ok = find.text('Mengerti');
  testWidgets('Daily Quest setelah satu tugas selesai, sekali saja', (
    tester,
  ) async {
    hints.only(Hint.dailyQuest);
    tasks.seed('Belajar', day: day);
    tasks.seed('Mencuci', day: day);
    await open(tester);
    await wait(tester);
    expect(ok, findsNothing);

    xp.add(10, day: day);
    await tester.pumpAndSettle();
    await wait(tester);
    expect(find.text('1 dari 3 tugas'), findsOneWidget);
    expect(find.text('+30 XP'), findsOneWidget);

    await tester.tap(ok);
    await wait(tester);
    expect(hints.seen, contains(Hint.dailyQuest));
    expect(ok, findsNothing);
  });

  testWidgets('mengetuk yang redup, Kembali, dan Esc dihitung dilihat', (
    tester,
  ) async {
    hints.only(Hint.questline);
    await open(tester);
    await go(tester, '/weekly');
    Future<void> show() async {
      hints.only(Hint.questline);
      await wait(tester);
      expect(ok, findsOneWidget);
    }

    await wait(tester);
    expect(ok, findsNothing); // subtab Minggu
    await tester.tap(find.text('Questline').first);
    await show();
    await tester.tapAt(const Offset(10, 830));
    await wait(tester);
    expect(hints.seen, contains(Hint.questline));
    expect(ok, findsNothing);
    // Halamannya tidak ikut terpakai.
    expect(
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
          .read(routerProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path,
      '/weekly',
    );

    await show();
    await tester.binding.handlePopRoute();
    await wait(tester);
    expect(hints.seen, contains(Hint.questline));

    await show();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await wait(tester);
    expect(hints.seen, contains(Hint.questline));
    expect(ok, findsNothing);
  });

  testWidgets('tidak muncul sebelum profilnya sampai', (tester) async {
    hints.seen = null;
    await open(tester);
    await go(tester, '/habit');
    await wait(tester);
    expect(ok, findsNothing);
  });

  testWidgets('tidak muncul di atas popup, lalu muncul sesudahnya', (
    tester,
  ) async {
    hints.only(Hint.habit);
    await open(tester);
    await go(tester, '/habit');
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(Scaffold).first),
        builder: (_) => const AlertDialog(title: Text('popup')),
      ),
    );
    await tester.pumpAndSettle();
    await wait(tester);
    expect(ok, findsNothing);
    Navigator.of(tester.element(find.text('popup'))).pop();
    await tester.pumpAndSettle();
    await wait(tester);
    expect(find.text('Tiga jenis habit'), findsOneWidget);
  });

  testWidgets('geser untuk hapus di kunjungan sesudah Daily Quest', (
    tester,
  ) async {
    hints.seen = {...Hint.values}
      ..removeAll([Hint.dailyQuest, Hint.swipeDelete]);
    tasks.seed('Belajar', day: day);
    tasks.seed('Mencuci', day: day);
    await open(tester);
    xp.add(10, day: day);
    await tester.pumpAndSettle();
    await wait(tester);
    await tester.tap(ok);
    await wait(tester);
    // Masih kunjungan yang sama.
    expect(ok, findsNothing);
    await go(tester, '/weekly');
    await go(tester, '/hari-ini');
    await wait(tester);
    expect(find.text('Geser untuk hapus'), findsOneWidget);
    await tester.tap(ok);
    await wait(tester);
    expect(hints.seen, contains(Hint.swipeDelete));
  });

  testWidgets('sudah pernah menggeser: dicatat tanpa petunjuk', (tester) async {
    hints.seen = {};
    tasks.seed('Belajar', day: day);
    await open(tester);
    await tester.drag(find.byType(SwipeToDelete).first, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(hints.seen, contains(Hint.swipeDelete));
  });

  testWidgets('tarik dan lepas di HP: saat membuka harinya', (tester) async {
    hints.only(Hint.dragDrop);
    tasks.seed('Sunting bab', day: addDays(day, 1));
    await open(tester);
    await go(tester, '/weekly');
    await wait(tester);
    expect(ok, findsNothing);
    await tester.tap(find.text('Sunting bab'));
    await wait(tester);
    expect(find.text('Pindahkan tugas'), findsOneWidget);
    expect(find.textContaining('Tekan dan tahan'), findsOneWidget);
    await tester.tap(ok);
    await wait(tester);
    expect(hints.seen, contains(Hint.dragDrop));
  });

  testWidgets('tarik dan lepas di web: saat membuka Weekly', (tester) async {
    hints.only(Hint.dragDrop);
    tasks.seed('Sunting bab', day: addDays(day, 1));
    await open(tester, size: const Size(1280, 800));
    await go(tester, '/weekly');
    await wait(tester);
    expect(find.textContaining('Seret tugas ke hari lain'), findsOneWidget);
    expect(find.textContaining('Tekan dan tahan'), findsNothing);
  });

  testWidgets('Terlewat di Rencanakan Hari Ini', (tester) async {
    hints.only(Hint.missed);
    final id = tasks.seed('Laporan', day: addDays(day, -1));
    tasks.write(
      () => tasks.tasks[id]!['due_date'] = toIsoDate(addDays(day, -1)),
    );
    await open(tester);
    await go(tester, '/hari-ini');
    unawaited(
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
          .read(routerProvider)
          .push<void>('/rencana-hari'),
    );
    await tester.pumpAndSettle();
    await wait(tester);
    expect(find.text('Tugas Terlewat'), findsOneWidget);
    expect(find.text('Berubah pikiran? Matikan saja.'), findsOneWidget);
    await tester.tap(ok);
    await wait(tester);
    expect(hints.seen, contains(Hint.missed));
  });

  testWidgets('Class di atas lembar Pilih Class, lalu Ulangi', (tester) async {
    hints.only(Hint.questClass);
    await open(tester);
    await go(tester, '/karakter');
    await wait(tester);
    expect(ok, findsNothing);
    await tester.scrollUntilVisible(find.text('Pilih Class'), 200);
    await tester.tap(find.text('Pilih Class'));
    await tester.pumpAndSettle();
    await wait(tester);
    expect(find.textContaining('bonus XP 20%'), findsOneWidget);
    await tester.tap(ok);
    await wait(tester);
    expect(hints.seen, contains(Hint.questClass));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Petunjuk'), 200);
    await tester.ensureVisible(find.text('Petunjuk'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Petunjuk'));
    await tester.pumpAndSettle();
    expect(hints.seen, isEmpty);
    expect(find.text('Petunjuk akan muncul lagi.'), findsOneWidget);
  });

  // Semua panel di layar sempit dan lebar, dua bahasa, dua tema, teks besar.
  for (final (name, size, language, scale, brightness, still) in [
    ('HP', const Size(390, 844), 'id', 1.0, Brightness.light, false),
    ('HP gelap', const Size(390, 844), 'en', 1.3, Brightness.dark, false),
    (
      'HP kecil teks 2x',
      const Size(320, 640),
      'id',
      2.0,
      Brightness.light,
      true,
    ),
    ('web', const Size(1280, 800), 'en', 1.0, Brightness.light, false),
    (
      'web gelap teks 2x',
      const Size(1024, 700),
      'id',
      2.0,
      Brightness.dark,
      true,
    ),
  ]) {
    testWidgets('tata letak $name', (tester) async {
      final button = find.text(language == 'id' ? 'Mengerti' : 'Got it');
      hints.seen = {Hint.swipeDelete};
      tasks.seed('Sunting bab', day: addDays(day, 1));
      final late = tasks.seed('Laporan', day: addDays(day, -1));
      tasks.write(
        () => tasks.tasks[late]!['due_date'] = toIsoDate(addDays(day, -1)),
      );
      await open(
        tester,
        size: size,
        language: language,
        textScale: scale,
        brightness: brightness,
        still: still,
      );
      Future<void> close(Hint hint) async {
        await wait(tester);
        expect(button, findsOneWidget, reason: hint.id);
        expect(tester.takeException(), isNull, reason: hint.id);
        final screen = Offset.zero & size;
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(screen.contains(tester.getCenter(button)), isTrue);
        await tester.tap(button);
        await wait(tester);
        expect(hints.seen, contains(hint));
      }

      await go(tester, '/habit');
      await close(Hint.habit);
      await go(tester, '/weekly');
      if (size.width > 900) await close(Hint.dragDrop);
      await tester.tap(find.text('Questline').first);
      await close(Hint.questline);
    });
  }

  group('Catatan di profil', () {
    late Directory folder;
    late PowerSyncDatabase db;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('petunjuk');
      db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
      await db.initialize();
    });

    tearDown(() async {
      await db.close();
      await folder.delete(recursive: true);
    });

    Future<Object?> stored() async =>
        (await db.get('SELECT seen_hints FROM profiles'))['seen_hints'];

    test('ditambah tanpa kembar, yang dari perangkat lain tetap ada', () async {
      final repository = HintRepository(db, 'p');
      // Profilnya belum sampai: tidak ada yang dicatat.
      expect(await repository.watch().first, isNull);
      await repository.mark(Hint.habit);

      await db.execute("INSERT INTO profiles (id) VALUES ('p')");
      expect(await repository.watch().first, isEmpty);
      await repository.mark(Hint.habit);
      await repository.mark(Hint.habit);
      expect(await stored(), 'habit');

      // Datang dari perangkat lain.
      await db.execute("UPDATE profiles SET seen_hints = 'habit,class'");
      await repository.mark(Hint.dailyQuest);
      expect(await stored(), 'habit,class,daily_quest');
      expect(await repository.watch().first, {
        Hint.habit,
        Hint.questClass,
        Hint.dailyQuest,
      });

      // Kosong, bukan teks kosong, supaya diterima server.
      await repository.replay();
      expect(await stored(), isNull);
    });
  });
}
