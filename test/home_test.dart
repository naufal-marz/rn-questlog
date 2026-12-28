import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/navigation/router.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/akun/daftar_screen.dart';
import 'package:rn_questlog/features/akun/masuk_screen.dart';
import 'package:rn_questlog/features/akun/widgets/home_logo.dart';
import 'package:rn_questlog/features/home/home_screen.dart';
import 'package:rn_questlog/features/intro/picture_sync.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/hari_ini_screen.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_questlines.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

/// Tahap 10.5 bagian B: halaman home web dan alamatnya.
void main() {
  Future<FakeAuth> open(
    WidgetTester tester, {
    bool signedIn = false,
    bool web = true,
    String language = 'id',
    Size size = const Size(1280, 800),
    double text = 1,
    bool still = false,
  }) async {
    debugPhoneDesign = !web;
    addTearDown(() => debugPhoneDesign = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [Locale(language)];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    if (still) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    final auth = FakeAuth(isSignedIn: signedIn);
    final tasks = FakeTasks();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          questlineRepositoryProvider.overrideWith(
            (ref) => FakeQuestlines(tasks),
          ),
          categoriesProvider.overrideWith(
            (ref) =>
                Stream.value(const [Category(id: 'k1', defaultKey: 'study')]),
          ),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    return auth;
  }

  Future<void> go(WidgetTester tester, String location) async {
    ProviderScope.containerOf(tester.element(find.byType(QuestLogApp)))
        .read(routerProvider)
        .go(location);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('alamat', () {
    testWidgets('web belum masuk: home; Android tetap Masuk', (tester) async {
      await open(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Android belum masuk tidak pernah melihat home', (
      tester,
    ) async {
      await open(tester, web: false, size: const Size(390, 800));
      expect(find.byType(MasukScreen), findsOneWidget);
      await go(tester, '/');
      expect(find.byType(MasukScreen), findsOneWidget);
      await go(tester, '/tidak-ada');
      expect(find.byType(MasukScreen), findsOneWidget);
      // Logonya ada, tetapi hanya gambar.
      expect(find.byTooltip('Ke halaman home'), findsNothing);
    });

    testWidgets('sudah masuk: "/" dan alamat ngawur ke Hari Ini', (
      tester,
    ) async {
      await open(tester, signedIn: true);
      expect(find.byType(HariIniScreen), findsOneWidget);
      await go(tester, '/weekly');
      await go(tester, '/');
      expect(find.byType(HariIniScreen), findsOneWidget);
      await go(tester, '/weekly');
      await go(tester, '/tidak-ada');
      expect(find.byType(HariIniScreen), findsOneWidget);
      expect(find.textContaining('Not Found'), findsNothing);
    });

    testWidgets('belum masuk: alamat dalam dan ngawur ke home', (tester) async {
      await open(tester);
      for (final location in ['/weekly', '/questline/x', '/tidak/ada']) {
        await go(tester, '/masuk');
        await go(tester, location);
        expect(find.byType(HomeScreen), findsOneWidget, reason: location);
      }
    });

    testWidgets('setelah keluar kembali ke home', (tester) async {
      final auth = await open(tester, signedIn: true);
      await auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('questline yang tidak ada ditutup, bukan halaman kosong', (
      tester,
    ) async {
      await open(tester, signedIn: true);
      await go(tester, '/questline/tidak-ada');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Menu questline'), findsNothing);
      expect(find.text('Weekly'), findsWidgets);
    });

    testWidgets('habit yang tidak ada ditutup', (tester) async {
      await open(tester, signedIn: true);
      await go(tester, '/habit/tidak-ada');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Menu habit'), findsNothing);
    });
  });

  group('tombol', () {
    testWidgets('Mulai gratis, Masuk, Daftar, dan logo', (tester) async {
      await open(tester);
      await tap(tester, find.text('Mulai gratis').first);
      expect(find.byType(DaftarScreen), findsOneWidget);
      // Daftar di komputer tanpa logo: lewat Masuk dulu.
      await tap(tester, find.widgetWithText(TextButton, 'Masuk'));
      await tap(tester, find.byType(HomeLogo));
      expect(find.byType(HomeScreen), findsOneWidget);

      await tap(tester, find.widgetWithText(TextButton, 'Masuk').first);
      expect(find.byType(MasukScreen), findsOneWidget);
      await tap(tester, find.text('Daftar').last);
      expect(find.byType(DaftarScreen), findsOneWidget);
      await tap(tester, find.widgetWithText(TextButton, 'Masuk'));
      expect(find.byType(MasukScreen), findsOneWidget);
    });

    testWidgets('Fitur dan Tentang menggulir ke bagiannya', (tester) async {
      await open(tester);
      final section = find.text('Dari rencana sampai naik level');
      expect(tester.getTopLeft(section).dy, greaterThan(800));
      await tap(tester, find.text('Fitur'));
      expect(tester.getTopLeft(section).dy, inInclusiveRange(0, 120));

      final position = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      position.position.jumpTo(0);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Tentang'));
      expect(
        find.text('Siap memulai petualanganmu?').hitTestable(),
        findsOneWidget,
      );
    });
  });

  group('tampilan', () {
    for (final size in const [
      Size(320, 640),
      Size(360, 740),
      Size(768, 1024),
      Size(900, 700),
      Size(1280, 800),
      Size(1920, 1080),
    ]) {
      for (final language in ['id', 'en']) {
        testWidgets(
          '${size.width.toInt()} $language: tidak meluap sampai bawah',
          (tester) async {
            for (final text in [1.0, 2.0]) {
              await open(tester, size: size, language: language, text: text);
              final position = tester
                  .state<ScrollableState>(find.byType(Scrollable).first)
                  .position;
              while (position.pixels < position.maxScrollExtent) {
                position.jumpTo(
                  (position.pixels + size.height / 2).clamp(
                    0,
                    position.maxScrollExtent,
                  ),
                );
                await tester.pumpAndSettle();
              }
              expect(tester.takeException(), isNull, reason: 'huruf $text');
              await tester.pumpWidget(const SizedBox());
            }
          },
        );
      }
    }

    Iterable<double> opacities(WidgetTester tester) => tester
        .widgetList<Opacity>(
          find.descendant(
            of: find.byType(SyncPicture),
            matching: find.byType(Opacity),
          ),
        )
        .map((widget) => widget.opacity);

    testWidgets('bagian yang belum terlihat baru bergerak saat digulir', (
      tester,
    ) async {
      await open(tester);
      expect(opacities(tester), everyElement(0));
      // Teksnya tetap terbaca sejak awal.
      expect(
        find.bySemanticsLabel(RegExp('Satu akun, di mana saja')),
        findsOneWidget,
      );
      await tester.ensureVisible(find.byType(SyncPicture));
      await tester.pumpAndSettle();
      expect(opacities(tester), everyElement(1));
    });

    testWidgets('animasi dimatikan: semuanya langsung tampil', (tester) async {
      await open(tester, still: true);
      expect(opacities(tester), everyElement(1));
    });

    testWidgets('gambar aplikasi mengikuti bahasa dan tema perangkat', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await open(tester, language: 'en');
      final images = tester
          .widgetList<Image>(find.byType(Image))
          .map((image) => image.image)
          .whereType<AssetImage>()
          .map((asset) => asset.assetName);
      expect(images, contains('assets/images/home-en-gelap.webp'));
    });
  });
}
