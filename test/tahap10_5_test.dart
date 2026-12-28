import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/l10n/app_localizations.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/theme/app_theme.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_date_picker.dart';
import 'package:rn_questlog/core/widgets/relic_header.dart';
import 'package:rn_questlog/core/widgets/sync_status_line.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/karakter/xp_motion.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';
import 'package:rn_questlog/game/level.dart';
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

void main() {
  late FakeTasks tasks;
  late FakeXp xp;
  late DevicePreferences device;
  final day = today();
  final monday = mondayOf(day);

  setUp(() {
    tasks = FakeTasks();
    xp = FakeXp();
    device = DevicePreferences();
  });

  Future<GoRouter> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double text = 1,
    bool phone = true,
    List<Category> categories = const [],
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
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          xpRepositoryProvider.overrideWith((ref) => xp),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          questlineRepositoryProvider.overrideWith(
            (ref) => FakeQuestlines(tasks),
          ),
          reviewRepositoryProvider.overrideWith((ref) => FakeReviews()),
          categoriesProvider.overrideWith((ref) => Stream.value(categories)),
          devicePreferencesProvider.overrideWithValue(device),
          currentDayProvider.overrideWith(() => _FixedDay(day)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    return GoRouter.of(tester.element(find.byType(Scaffold).last));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder chip(String label) => find.widgetWithText(RelicChip, label);

  group('pemilih tanggal', () {
    ({DateTime? value})? result;
    var closed = false;

    Future<void> show(
      WidgetTester tester, {
      DateTime? initial,
      String? noneLabel,
      bool asked = false,
      Size size = const Size(390, 844),
      bool phone = true,
      double text = 1,
    }) async {
      closed = false;
      result = null;
      debugPhoneDesign = phone;
      addTearDown(() => debugPhoneDesign = null);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(Brightness.light),
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showRelicDatePicker(
                    context,
                    title: 'Pilih tenggat',
                    initial: initial,
                    noneLabel: noneLabel,
                    asked: asked,
                  );
                  closed = true;
                },
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      );
      await tap(tester, find.text('buka'));
    }

    testWidgets('pilihan cepat menyorot, lalu dipakai', (tester) async {
      await show(tester, noneLabel: 'Tanpa tenggat');
      expect(chip('Jumat ini'), findsNothing);
      await tap(tester, chip('Minggu depan'));
      expect(closed, isFalse);
      expect(find.textContaining('hari lagi'), findsOneWidget);
      await tap(tester, find.text('Pakai tanggal ini'));
      expect(result?.value, addDays(monday, 7));
    });

    testWidgets('Tanpa tenggat langsung berlaku, Batal tidak mengubah', (
      tester,
    ) async {
      await show(tester, noneLabel: 'Tanpa tenggat');
      await tap(tester, chip('Tanpa tenggat'));
      expect(closed, isTrue);
      expect(result, (value: null));

      await show(tester);
      expect(chip('Tanpa tenggat'), findsNothing);
      await tap(tester, find.text('Batal'));
      expect(closed, isTrue);
      expect(result, isNull);
    });

    testWidgets('yang sudah ditawarkan tidak ditanya lagi', (tester) async {
      await show(tester, noneLabel: 'Tanpa hari', asked: true);
      expect(chip('Besok'), findsNothing);
      expect(chip('Tanpa hari'), findsNothing);
      expect(chip('Minggu depan'), findsOneWidget);
    });

    testWidgets('tanggal lama tetap tampil, hari lewat tidak bisa dipilih', (
      tester,
    ) async {
      final old = addDays(day, -40);
      await show(tester, initial: old);
      expect(find.text('40 hari lalu'), findsOneWidget);
      // Semua hari di bulan itu sudah lewat.
      await tester.tap(find.text('1').first);
      await tester.pumpAndSettle();
      expect(find.text('40 hari lalu'), findsOneWidget);
      await tap(tester, find.text('Pakai tanggal ini'));
      expect(result?.value, old);
    });

    testWidgets('komputer: kotak di tengah, ada Jumat ini sebelum Jumat', (
      tester,
    ) async {
      await show(tester, phone: false, size: const Size(1280, 800));
      expect(find.byType(Dialog), findsOneWidget);
      expect(tester.getSize(find.byType(SingleChildScrollView)).width, 448);
      expect(
        chip('Jumat ini'),
        day.weekday < DateTime.friday ? findsOneWidget : findsNothing,
      );
    });

    for (final (name, size) in [
      ('HP kecil', Size(320, 568)),
      ('melintang', Size(740, 360)),
    ]) {
      testWidgets('muat di $name dengan huruf besar', (tester) async {
        await show(tester, size: size, text: 2, noneLabel: 'Tanpa tenggat');
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Pakai tanggal ini'));
        await tester.pumpAndSettle();
        expect(closed, isTrue);
      });
    }
  });

  testWidgets('Detail Tugas: hari dikerjakan bisa "Minggu ini"', (
    tester,
  ) async {
    final id = tasks.seed('Skripsi');
    tasks.tasks[id]!['planned_date'] = day.toIso8601String();
    await open(tester);
    await tap(tester, find.text('Skripsi'));
    await tap(tester, find.text('Hari dikerjakan'));
    await tap(tester, chip('Minggu ini'));
    expect(tasks.all.single.plannedDate, isNull);
    expect(tasks.all.single.plannedWeek, monday);

    await tap(tester, find.text('Hari dikerjakan'));
    expect(tester.widget<RelicChip>(chip('Minggu ini')).selected, isTrue);
    await tap(tester, chip('Tanpa hari'));
    expect(tasks.all.single.plannedWeek, isNull);
  });

  testWidgets('Weekly: minggu lalu tanpa fokus tetap punya panel', (
    tester,
  ) async {
    await open(tester, size: const Size(390, 1600));
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada fokus minggu itu'), findsNothing);
    await tester.fling(find.text('Sen'), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada fokus minggu itu'), findsOneWidget);
    expect(find.text('Belum ada fokus'), findsNothing);
  });

  test('halaman Senin: bentuk tunggal hanya untuk satu tugas', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final id = lookupAppLocalizations(const Locale('id'));
    expect(en.lastWeekClear(1), "Clear it first, so it doesn't pile up.");
    expect(en.lastWeekClear(2), "Clear them first, so they don't pile up.");
    expect(id.lastWeekClear(1), id.lastWeekClear(5));
  });

  group('header mengecil di halaman lain', () {
    final categories = [
      for (var i = 0; i < 20; i++) Category(id: 'k$i', name: 'Kategori $i'),
    ];
    double height(WidgetTester tester) =>
        tester.getSize(find.byType(RelicHeader).last).height;

    testWidgets('mengecil saat digulir, tombol tetap ada', (tester) async {
      final router = await open(tester, categories: categories);
      router.push('/kategori');
      await tester.pumpAndSettle();
      final before = height(tester);
      await tester.drag(find.text('Kategori 3'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(height(tester), before - 30);
      expect(find.byTooltip('Kembali'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('halaman pendek tidak mengecil', (tester) async {
      final router = await open(tester, size: const Size(390, 1400));
      router.push('/kategori');
      await tester.pumpAndSettle();
      final before = height(tester);
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -90),
      );
      await tester.pumpAndSettle();
      expect(height(tester), before);
    });

    testWidgets('panduan langkah juga mengecil', (tester) async {
      for (var i = 0; i < 20; i++) {
        tasks.seed('Tugas $i');
      }
      final router = await open(tester);
      router.push('/rencana-minggu/${toIsoDate(monday)}');
      await tester.pumpAndSettle();
      final before = height(tester);
      await tester.drag(find.text('Tugas 2'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(height(tester), before - 30);
      expect(tester.takeException(), isNull);
    });
  });

  group('kartu bonus Daily Quest', () {
    final card = find.text('Daily Quest selesai!');

    Future<void> earn(WidgetTester tester) async {
      ProviderScope.containerOf(tester.element(find.byType(QuestLogApp)))
          .read(questEarnedProvider.notifier)
          .mark();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> gone(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    }

    testWidgets('muncul sekali sehari, lalu hilang sendiri', (tester) async {
      await open(tester);
      await earn(tester);
      expect(card, findsOneWidget);
      expect(find.text('+30 XP'), findsOneWidget);
      // Ketukan menembusnya.
      expect(
        find.ancestor(of: card, matching: find.byType(IgnorePointer)),
        findsWidgets,
      );
      await gone(tester);
      expect(card, findsNothing);
      // Centang dibatalkan lalu diulang di hari yang sama.
      await earn(tester);
      expect(card, findsNothing);
    });

    testWidgets('tidak muncul dari bonus yang datang lewat sinkronisasi', (
      tester,
    ) async {
      await open(tester);
      await xp.addQuests([
        XpEvent(source: XpSource.dailyQuest, day: day, amount: dailyQuestXp),
      ]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(card, findsNothing);
    });

    testWidgets('sekaligus naik level: cukup popupnya', (tester) async {
      await open(tester);
      // Level 1 dicatat dulu di perangkat ini.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      xp.add(60, day: day);
      await earn(tester);
      await tester.pumpAndSettle();
      expect(find.text('Naik Level!'), findsOneWidget);
      expect(card, findsNothing);
    });
  });

  testWidgets('HP: angka tanggal tetap terlihat saat huruf besar', (
    tester,
  ) async {
    await open(tester, size: const Size(390, 2400), text: 2);
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
    final date = find.textContaining('  ${monday.day}', findRichText: true);
    expect(date, findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('web HP: "Semua tersimpan" disembunyikan, offline tetap', (
    tester,
  ) async {
    Future<void> show(SyncState state) => tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SyncStatusLine(state: state, hideSaved: true, onRefresh: () {}),
        ),
      ),
    );
    await show(SyncState(online: true, pending: 0, loaded: true));
    expect(find.text('Semua tersimpan'), findsNothing);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
    await show(SyncState(online: true, pending: 2, loaded: true));
    expect(find.textContaining('Menyinkronkan'), findsOneWidget);
    await show(SyncState(online: false, pending: 0, loaded: true));
    expect(find.textContaining('Offline'), findsOneWidget);
  });

  testWidgets('angka XP bergerak bersama garisnya, dan berakhir tepat', (
    tester,
  ) async {
    Future<void> show(int total) => tester.pumpWidget(
      MaterialApp(
        home: XpMotion(
          level: LevelProgress.of(total),
          builder: (level, fraction) =>
              Text('$level: ${(fraction * xpToNext(level)).round()}'),
        ),
      ),
    );
    await show(40);
    expect(find.text('1: 40'), findsOneWidget);
    await show(75);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('2: 25'), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('2: 25'), findsOneWidget);
    // Setiap angka di tiap level kembali tepat dari pecahannya.
    for (var total = 0; total < 3000; total++) {
      final level = LevelProgress.of(total);
      final position = xpPosition(level);
      expect(
        ((position - position.floor()) * xpToNext(position.floor())).round(),
        level.current,
      );
    }
  });
}
