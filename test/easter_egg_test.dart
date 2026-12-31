import 'dart:async';
import 'dart:math';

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
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/easter_egg/egg_card.dart';
import 'package:rn_questlog/features/easter_egg/egg_rules.dart';
import 'package:rn_questlog/features/easter_egg/egg_scene.dart';
import 'package:rn_questlog/features/easter_egg/egg_state.dart';
import 'package:rn_questlog/features/easter_egg/egg_title.dart';
import 'package:rn_questlog/features/easter_egg/egg_host.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';
import 'fake_xp.dart';

class FakeTitle implements TitleRepository {
  bool earned = false;
  var saves = 0;
  final _changed = StreamController<bool>.broadcast();

  @override
  Stream<bool> watch() async* {
    yield earned;
    yield* _changed.stream;
  }

  @override
  Future<void> earn(DateTime at) async {
    saves++;
    earned = true;
    _changed.add(true);
  }
}

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

/// Selalu memberi angka yang sama.
class _Always implements Random {
  _Always(this.value);

  final int value;

  @override
  int nextInt(int max) => value;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  // Hari Rabu, supaya tidak ada ajakan mingguan.
  final day = addDays(mondayOf(today()), 2);

  group('Undian', () {
    test('peluang 1 dari 30, dan balon menang', () {
      expect(rollEggs(_Always(0)), (balloon: true, silhouette: true));
      expect(rollEggs(_Always(1)), (balloon: false, silhouette: false));
      const both = (balloon: true, silhouette: true);
      expect(pickEgg(both, hasTitle: false), Egg.balloon);
      expect(pickEgg(both, hasTitle: true), Egg.silhouette);
      expect(
        pickEgg((balloon: true, silhouette: false), hasTitle: true),
        isNull,
      );
      final random = Random(7);
      var balloons = 0;
      for (var i = 0; i < 30000; i++) {
        if (rollEggs(random).balloon) balloons++;
      }
      expect(balloons, inInclusiveRange(850, 1150));
    });

    test('saklar uji hanya berlaku di debug', () {
      expect(forcedRoll('balon', debug: true), (
        balloon: true,
        silhouette: false,
      ));
      expect(forcedRoll('siluet', debug: true), (
        balloon: false,
        silhouette: true,
      ));
      expect(forcedRoll('', debug: true), isNull);
      expect(forcedRoll('balon', debug: false), isNull);
      expect(forcedRoll('siluet', debug: false), isNull);
    });
  });

  group('Jalur balon', () {
    test('mulai di luar pojok kanan atas, berakhir di titik berhenti', () {
      for (final route in BalloonRoute.values) {
        for (final isWide in [false, true]) {
          final width = isWide ? 1280.0 : 390.0;
          final points = route.fit(isWide: isWide, width: width, top: 44);
          expect(points.first.dx, greaterThan(width));
          expect((pathPoint(points, 0) - points.first).distance, lessThan(0.1));
          expect((pathPoint(points, 1) - points.last).distance, lessThan(0.1));
        }
      }
    });

    test('tempat berhenti tidak menutupi judul, tombol, dan baris status', () {
      const button = Rect.fromLTWH(322, 50, 48, 48);
      const title = Rect.fromLTWH(107, 48, 176, 44);
      final rest = restingPoint(
        desired: const Offset(306, 34),
        scale: 0.5,
        screen: 390,
        top: 44,
        bottom: 134,
        obstacles: const [button, title],
      )!;
      final area = Rect.fromCenter(
        center: rest + const Offset(0, 5.5),
        width: 48,
        height: 48,
      );
      expect(area.top, greaterThanOrEqualTo(44));
      expect(area.bottom, lessThanOrEqualTo(134));
      expect(area.overlaps(button), isFalse);
      expect(area.overlaps(title), isFalse);
      // Header yang penuh: tidak ada tempatnya.
      expect(
        restingPoint(
          desired: const Offset(306, 34),
          scale: 0.5,
          screen: 390,
          top: 44,
          bottom: 134,
          obstacles: const [Rect.fromLTWH(0, 0, 390, 200)],
        ),
        isNull,
      );
    });
  });

  group('Di aplikasi', () {
    late FakeAuth auth;
    late FakeTitle title;
    late FakeXp xp;
    late FakeTasks tasks;
    late GoRouter router;

    setUp(() {
      auth = FakeAuth(isSignedIn: true);
      title = FakeTitle();
      xp = FakeXp();
      tasks = FakeTasks();
    });

    /// Maju beberapa langkah tanpa menunggu animasinya selesai.
    Future<void> pass(WidgetTester tester, [double seconds = 2]) async {
      for (var i = 0; i < seconds * 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> open(
      WidgetTester tester, {
      String egg = 'balon',
      bool phone = true,
      bool still = false,
      double text = 1,
      String locale = 'id',
      Brightness brightness = Brightness.light,
      Size? size,
    }) async {
      debugPhoneDesign = phone;
      addTearDown(() => debugPhoneDesign = null);
      tester.view.physicalSize =
          size ?? (phone ? const Size(390, 932) : const Size(1280, 800));
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.view.padding = FakeViewPadding(top: phone ? 44 : 0);
      tester.platformDispatcher.localesTestValue = [Locale(locale)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: still);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            authRepositoryProvider.overrideWithValue(auth),
            syncServiceProvider.overrideWith((ref) => FakeSync()),
            xpRepositoryProvider.overrideWith((ref) => xp),
            taskRepositoryProvider.overrideWith((ref) => tasks),
            reviewRepositoryProvider.overrideWith((ref) => FakeReviews()),
            devicePreferencesProvider.overrideWithValue(DevicePreferences()),
            currentDayProvider.overrideWith(() => _FixedDay(day)),
            titleRepositoryProvider.overrideWith((ref) => title),
            eggSwitchProvider.overrideWithValue(egg),
          ],
          child: const QuestLogApp(),
        ),
      );
      // Belum sampai gilirannya.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      router = GoRouter.of(tester.element(find.byType(Scaffold).last));
    }

    EggScene? scene(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(EggHost)))
            .read(eggSceneProvider);

    testWidgets('tanpa undian, tidak ada yang berjalan', (tester) async {
      await open(tester, egg: '');
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      expect(scene(tester), isNull);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('balon terbang, menunggu, lalu pergi sendiri', (tester) async {
      await open(tester);
      expect(scene(tester), isNull);
      await pass(tester);
      final balloon = scene(tester)!;
      expect(balloon.egg, Egg.balloon);
      expect(balloon.tab, 0);
      await pass(tester, balloonFlight);
      // Berhenti di header, di bawah baris status, di luar tombol cari.
      final centre = balloon.balloonCentre;
      expect(centre.dy, greaterThan(44));
      expect(centre.dy, lessThan(175));
      expect(tester.getRect(find.byTooltip('Cari')).contains(centre), isFalse);
      await pass(tester, balloonWait + balloonLeave);
      expect(scene(tester), isNull);
      expect(title.saves, 0);
      // Sekali per buka aplikasi.
      await pass(tester, 3);
      expect(scene(tester), isNull);
    });

    testWidgets('diketuk: gelar tersimpan dan kartunya terbuka', (
      tester,
    ) async {
      await open(tester);
      await pass(tester);
      await pass(tester, balloonFlight);
      await tester.tapAt(scene(tester)!.balloonCentre);
      await pass(tester, 1);
      expect(find.byType(EggCard), findsOneWidget);
      expect(find.text('Balon Peta Tersesat'), findsOneWidget);
      expect(find.text('Gelar: Sahabat Peta'), findsOneWidget);
      expect(find.text('Ketuk di mana saja untuk menutup'), findsOneWidget);
      expect(title.saves, 1);
      expect(scene(tester), isNull);
      await tester.tap(find.text('Balon Peta Tersesat'));
      await tester.pumpAndSettle();
      expect(find.byType(EggCard), findsNothing);
    });

    testWidgets('balon yang berhenti di header bisa diketuk', (tester) async {
      await open(tester, size: const Size(600, 932));
      await pass(tester);
      await pass(tester, balloonFlight);
      final centre = scene(tester)!.balloonCentre;
      expect(centre.dy, lessThan(134));
      await tester.tapAt(centre);
      await pass(tester, 1);
      expect(title.saves, 1);
    });

    testWidgets('tombol di atasnya selalu menang', (tester) async {
      await open(tester);
      await pass(tester);
      await pass(tester, balloonFlight);
      await tester.tap(find.byTooltip('Cari'));
      await pass(tester, 1);
      expect(
        router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/cari',
      );
      expect(title.saves, 0);
      // Halaman berganti: balonnya pergi.
      expect(scene(tester), isNull);
    });

    testWidgets('gelar sudah didapat: balon tidak muncul lagi', (tester) async {
      title.earned = true;
      await open(tester);
      await pass(tester, 4);
      expect(scene(tester), isNull);
    });

    testWidgets('akun lain dinilai dari gelarnya sendiri', (tester) async {
      await open(tester);
      await pass(tester);
      expect(scene(tester), isNotNull);
      await auth.signOut();
      await pass(tester, 1);
      expect(scene(tester), isNull);
    });

    testWidgets('menunggu selama ada di halaman lain atau lembar terbuka', (
      tester,
    ) async {
      await open(tester);
      router.go('/buat-questline');
      await pass(tester, 4);
      expect(scene(tester), isNull);
      router.go('/habit');
      await pass(tester);
      expect(scene(tester)!.tab, 2);
    });

    testWidgets('pindah tab saat tampil: pergi', (tester) async {
      await open(tester);
      await pass(tester);
      expect(scene(tester), isNotNull);
      router.go('/habit');
      await pass(tester, 1);
      expect(scene(tester), isNull);
    });

    testWidgets('animasi dimatikan: tidak muncul', (tester) async {
      await open(tester, still: true);
      await pass(tester, 4);
      expect(scene(tester), isNull);
    });

    for (final phone in [true, false]) {
      final where = phone ? 'HP' : 'web lebar';

      testWidgets('siluet muncul di $where, lalu bersembunyi', (tester) async {
        await open(tester, egg: 'siluet', phone: phone);
        await pass(tester);
        final silhouette = scene(tester)!;
        expect(silhouette.egg, Egg.silhouette);
        expect(silhouette.base.dx, closeTo(phone ? 308 : 148, 1));
        await pass(tester, silhouetteTime + 0.5);
        expect(scene(tester), isNull);
      });

      testWidgets('siluet yang disentuh langsung bersembunyi, $where', (
        tester,
      ) async {
        await open(tester, egg: 'siluet', phone: phone);
        await pass(tester);
        await pass(tester, 1.2);
        await tester.tapAt(scene(tester)!.base - const Offset(0, 20));
        await pass(tester, 1);
        expect(scene(tester), isNull);
      });
    }

    testWidgets('siluet tampil di tab lain yang tempatnya kosong', (
      tester,
    ) async {
      for (final (i, path) in ['/weekly', '/habit'].indexed) {
        await open(tester, egg: 'siluet', size: const Size(390, 1100));
        router.go(path);
        await pass(tester);
        expect(scene(tester)?.tab, i + 1, reason: path);
        await pass(tester, silhouetteTime + 0.5);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('siluet menunggu sampai tempatnya kosong', (tester) async {
      for (var i = 0; i < 20; i++) {
        tasks.seed('Tugas $i', day: day);
      }
      await open(tester, egg: 'siluet', size: const Size(390, 1100));
      await pass(tester, 4);
      expect(scene(tester), isNull);
    });

    testWidgets('balon tampil di tiap tab', (tester) async {
      for (final (i, path) in ['/weekly', '/habit', '/karakter'].indexed) {
        title = FakeTitle();
        await open(tester);
        router.go(path);
        await pass(tester);
        expect(scene(tester)?.tab, i + 1, reason: path);
        await pass(tester, balloonFlight);
        expect(tester.takeException(), isNull);
      }
    });

    for (final (i, path) in ['/weekly', '/habit', '/karakter'].indexed) {
      testWidgets('balon di web lebar, $path', (tester) async {
        await open(tester, phone: false);
        router.go(path);
        await pass(tester);
        expect(scene(tester)?.tab, i + 1);
        await pass(tester, balloonFlight);
        await tester.tapAt(scene(tester)!.balloonCentre);
        await pass(tester, 1);
        expect(title.saves, 1);
      });
    }

    testWidgets('balon di web lebar: rumusan Klik', (tester) async {
      await open(tester, phone: false);
      await pass(tester);
      await pass(tester, balloonFlight);
      await tester.tapAt(scene(tester)!.balloonCentre);
      await pass(tester, 1);
      expect(title.saves, 1);
    });

    for (final (locale, name) in [
      ('id', 'Sahabat Peta'),
      ('en', 'Friend of Maps'),
    ]) {
      for (final brightness in Brightness.values) {
        for (final text in [1.0, 1.3, 2.0]) {
          testWidgets(
            'gelar dan kartu muat: $locale, ${brightness.name}, huruf $text',
            (tester) async {
              await open(
                tester,
                locale: locale,
                brightness: brightness,
                text: text,
                size: const Size(360, 740),
              );
              await pass(tester);
              await pass(tester, balloonFlight);
              final balloon = scene(tester);
              if (balloon != null) {
                await tester.tapAt(balloon.balloonCentre);
              } else {
                title.earned = true;
              }
              await pass(tester, 1);
              if (find.byType(EggCard).evaluate().isNotEmpty) {
                await tester.tapAt(const Offset(8, 60));
                await tester.pumpAndSettle();
              }
              router.go('/karakter');
              await tester.pumpAndSettle();
              expect(find.byType(EggTitle), findsOneWidget);
              expect(find.text(name), findsOneWidget);
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }

    testWidgets('tanpa gelar, Karakter tidak menyisakan apa pun', (
      tester,
    ) async {
      await open(tester, egg: '');
      router.go('/karakter');
      await tester.pumpAndSettle();
      expect(find.byType(EggTitle), findsNothing);
      expect(find.text('Sahabat Peta'), findsNothing);
    });

    testWidgets('gelar di Karakter web, dan muncul begitu tersinkron', (
      tester,
    ) async {
      await open(tester, egg: '', phone: false);
      router.go('/karakter');
      await tester.pumpAndSettle();
      expect(find.byType(EggTitle), findsNothing);
      await title.earn(DateTime.now());
      await tester.pumpAndSettle();
      expect(find.byType(EggTitle), findsOneWidget);
    });
  });
}
