import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/akun/masuk_screen.dart';
import 'package:rn_questlog/features/awal/first_open.dart';
import 'package:rn_questlog/features/awal/intro_screen.dart';
import 'package:rn_questlog/features/awal/splash.dart';
import 'package:rn_questlog/features/awal/welcome_screen.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

void main() {
  late FakeAuth auth;
  late DevicePreferences device;
  late GoRouter router;

  setUp(() {
    auth = FakeAuth();
    device = DevicePreferences();
  });

  Future<void> open(
    WidgetTester tester, {
    bool intro = true,
    String? preview,
    bool phone = true,
    double text = 1,
    String locale = 'id',
    Brightness brightness = Brightness.light,
    Size size = const Size(390, 844),
  }) async {
    debugPhoneDesign = phone;
    addTearDown(() => debugPhoneDesign = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [Locale(locale)];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => FakeTasks()),
          devicePreferencesProvider.overrideWithValue(device),
          introEnabledProvider.overrideWithValue(intro),
          awalSwitchProvider.overrideWithValue(preview),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    router = GoRouter.of(tester.element(find.byType(Scaffold).last));
  }

  String location() =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final next = find.byIcon(Icons.chevron_right);

  group('Perkenalan', () {
    testWidgets('lima halaman: tombol, geser, titik, dan Kembali', (
      tester,
    ) async {
      await open(tester);
      expect(find.byType(IntroScreen), findsOneWidget);
      expect(find.text('Selesaikan yang penting'), findsOneWidget);
      // Judulnya di tengah layar.
      expect(
        tester.getCenter(find.text('Selesaikan yang penting')).dx,
        closeTo(195, 1),
      );
      await tap(tester, next);
      expect(find.text('Rencanakan minggumu'), findsOneWidget);
      await tester.fling(find.byType(IntroScreen), const Offset(-200, 0), 800);
      await tester.pumpAndSettle();
      expect(find.text('Pecah pekerjaan besar'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Rencanakan minggumu'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Halaman 5 dari 5'));
      await tester.pumpAndSettle();
      expect(find.text('Satu akun, di mana saja'), findsOneWidget);
      expect(find.text('Lewati'), findsNothing);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Sudah punya akun? Masuk'), findsOneWidget);
      expect(introSeen(device), isFalse);
      await tap(tester, find.text('Daftar'));
      expect(location(), '/daftar');
      expect(introSeen(device), isTrue);
    });

    testWidgets('Lewati dihitung sudah dilihat, dan tidak muncul lagi', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Lewati'));
      expect(location(), '/masuk');
      await open(tester);
      expect(find.byType(MasukScreen), findsOneWidget);
    });

    testWidgets('yang sudah masuk tidak melihatnya, juga sesudah keluar', (
      tester,
    ) async {
      auth = FakeAuth(isSignedIn: true);
      await open(tester);
      expect(location(), '/hari-ini');
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(location(), '/masuk');
    });

    testWidgets('saklar uji menampilkannya tanpa mengubah catatan', (
      tester,
    ) async {
      auth = FakeAuth(isSignedIn: true);
      await open(tester, intro: false, preview: 'perkenalan');
      expect(find.byType(IntroScreen), findsOneWidget);
      await tap(tester, find.text('Lewati'));
      expect(location(), '/hari-ini');
      expect(auth.isSignedIn, isTrue);
      expect(introSeen(device), isFalse);
    });

    for (final brightness in Brightness.values) {
      for (final locale in ['id', 'en']) {
        for (final text in [1.0, 1.3, 2.0]) {
          testWidgets('muat: $brightness $locale huruf $text', (tester) async {
            for (final size in const [Size(320, 640), Size(411, 914)]) {
              device = DevicePreferences();
              await open(
                tester,
                brightness: brightness,
                locale: locale,
                text: text,
                size: size,
              );
              for (var page = 0; page < 4; page++) {
                await tester.tap(next);
                await tester.pumpAndSettle();
              }
              expect(tester.takeException(), isNull);
            }
          });
        }
      }
    }

    testWidgets('animasi dimatikan: halaman langsung berganti', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester);
      await tester.tap(next);
      await tester.pump();
      expect(find.text('Rencanakan minggumu'), findsOneWidget);
    });
  });

  group('Selamat Datang', () {
    Future<void> signUp(WidgetTester tester) async {
      await auth.signOut();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold).last),
      );
      container.read(welcomePendingProvider.notifier).set(true);
      await auth.signUp(
        characterName: 'Arka',
        email: 'a@contoh.test',
        password: 'x',
      );
      await tester.pumpAndSettle();
    }

    testWidgets('tampil sekali sesudah mendaftar, lalu Nanti saja', (
      tester,
    ) async {
      await open(tester, intro: false);
      await signUp(tester);
      expect(location(), '/selamat-datang');
      expect(find.text('Halo, Arka!'), findsOneWidget);
      expect(find.text('Level 1 · Novice'), findsOneWidget);
      expect(find.text('Rencanakan hari ini'), findsOneWidget);
      await tap(tester, find.text('Nanti saja'));
      expect(location(), '/hari-ini');
      router.go('/selamat-datang');
      await tester.pumpAndSettle();
      expect(location(), '/hari-ini');
    });

    testWidgets('pilihannya membuka halaman di atas Hari Ini', (tester) async {
      for (final (label, page) in [
        ('Rencanakan hari ini', '/rencana-hari'),
        ('Ambil dari Papan Quest', '/papan-quest'),
      ]) {
        await open(tester, intro: false);
        await signUp(tester);
        await tap(tester, find.text(label));
        expect(location(), page);
      }
    });

    for (final (size, phone) in [
      (const Size(320, 640), true),
      (const Size(411, 914), true),
      (const Size(1280, 800), false),
    ]) {
      for (final text in [1.0, 1.3, 2.0]) {
        testWidgets('nama panjang muat: $size huruf $text', (tester) async {
          auth = FakeAuth(isSignedIn: true)
            ..characterName = 'Nama Karakter Yang Sangat Panjang Sekali';
          await open(
            tester,
            preview: 'selamat',
            intro: false,
            size: size,
            phone: phone,
            text: text,
            brightness: text > 1 ? Brightness.dark : Brightness.light,
          );
          expect(find.byType(WelcomeScreen), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  test('saklar uji tidak berlaku di versi rilis', () {
    expect(awalSwitch('perkenalan', debug: false), isNull);
    expect(awalSwitch('selamat', debug: false), isNull);
    expect(awalSwitch('selamat', debug: true), 'selamat');
    expect(awalSwitch('lain', debug: true), isNull);
  });

  group('Layar pembuka', () {
    Future<void> boot(WidgetTester tester, Future<void> Function() start) =>
        tester.pumpWidget(
          AppBoot(
            themeMode: ThemeMode.light,
            start: start,
            app: () => const Directionality(
              textDirection: TextDirection.ltr,
              child: Text('aplikasi'),
            ),
          ),
        );

    testWidgets('sekitar satu detik, lalu aplikasinya', (tester) async {
      await boot(tester, () async {});
      await tester.pump(const Duration(milliseconds: 500));
      expect(splashShowing.value, isTrue);
      await tester.pumpAndSettle();
      expect(splashShowing.value, isFalse);
      expect(find.text('aplikasi'), findsOneWidget);
    });

    testWidgets('menunggu kalau persiapannya lebih lama', (tester) async {
      await boot(
        tester,
        () => Future<void>.delayed(const Duration(seconds: 3)),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(splashShowing.value, isTrue);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(splashShowing.value, isFalse);
    });

    testWidgets('animasi dimatikan: gambar akhir, sebentar', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await boot(tester, () async {});
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump();
      await tester.pump();
      expect(splashShowing.value, isFalse);
    });
  });
}
