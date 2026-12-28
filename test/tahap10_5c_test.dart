import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/navigation/router.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/widgets/loading/loading_dots.dart';
import 'package:rn_questlog/core/widgets/relic_header.dart';
import 'package:rn_questlog/core/widgets/relic_panel.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/akun/daftar_screen.dart';
import 'package:rn_questlog/features/akun/masuk_screen.dart';
import 'package:rn_questlog/features/akun/widgets/home_logo.dart';
import 'package:rn_questlog/features/home/home_screen.dart';
import 'package:rn_questlog/features/karakter/level_emblem.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';

/// Server yang baru menjawab setelah [done] diselesaikan.
class _SlowAuth extends FakeAuth {
  final done = Completer<void>();

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls++;
    await done.future;
  }
}

/// Tahap 10.5 bagian C: tampilan Masuk dan Daftar.
void main() {
  Future<FakeAuth> open(
    WidgetTester tester, {
    String page = '/masuk',
    bool web = true,
    bool dark = false,
    String language = 'id',
    Size size = const Size(1280, 800),
    double text = 1,
    FakeAuth? auth,
  }) async {
    debugPhoneDesign = !web;
    addTearDown(() => debugPhoneDesign = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final platform = tester.platformDispatcher;
    platform.localesTestValue = [Locale(language)];
    platform.textScaleFactorTestValue = text;
    platform.platformBrightnessTestValue = dark
        ? Brightness.dark
        : Brightness.light;
    addTearDown(platform.clearLocalesTestValue);
    addTearDown(platform.clearTextScaleFactorTestValue);
    addTearDown(platform.clearPlatformBrightnessTestValue);
    final fake = auth ?? FakeAuth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(fake),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    ProviderScope.containerOf(tester.element(find.byType(QuestLogApp)))
        .read(routerProvider)
        .go(page);
    await tester.pumpAndSettle();
    return fake;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, int field, String text) async {
    await tester.enterText(find.byType(TextField).at(field), text);
    await tester.pumpAndSettle();
  }

  group('tanpa luapan', () {
    const sizes = [
      Size(320, 640),
      Size(360, 740),
      Size(390, 844),
      Size(600, 900),
      Size(1000, 700),
      Size(1280, 600),
      Size(1280, 800),
      Size(1920, 1080),
    ];
    for (final page in ['/masuk', '/daftar']) {
      for (final text in const [1.0, 1.3, 2.0]) {
        testWidgets('$page huruf $text', (tester) async {
          await open(tester, page: page, text: text);
          for (final size in sizes) {
            tester.view.physicalSize = size;
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: '$size');
          }
        });
      }
      for (final language in ['id', 'en']) {
        testWidgets('$page gelap $language, lebar dan sempit', (tester) async {
          await open(tester, page: page, dark: true, language: language);
          expect(tester.takeException(), isNull);
          tester.view.physicalSize = const Size(360, 740);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('susunan', () {
    testWidgets('komputer: panel di kanan, di tengah', (tester) async {
      await open(tester);
      final panel = tester.getRect(find.byType(RelicPanel));
      expect(panel.left, 684);
      expect(panel.width, 480);
      expect(panel.center.dy, closeTo(400, 1));
      expect(panel.height, greaterThanOrEqualTo(564));
      expect(find.byType(RelicHeader), findsNothing);
      expect(tester.getCenter(find.byType(HomeLogo)).dx, closeTo(282, 1));
    });

    testWidgets('komputer Daftar: emblem, tanpa logo dan tombol kembali', (
      tester,
    ) async {
      await open(tester, page: '/daftar');
      final emblem = tester.getRect(find.byType(LevelEmblem));
      expect(emblem.width, 236);
      expect(emblem.center.dx, closeTo(282, 1));
      expect(find.byType(HomeLogo), findsNothing);
      expect(find.byType(RelicRoundButton), findsNothing);
      expect(
        find.text('Isi data di bawah untuk mulai bertualang.'),
        findsOneWidget,
      );
    });

    testWidgets('HP Daftar: kepala, tombol kembali, dan kartu', (tester) async {
      await open(
        tester,
        page: '/daftar',
        web: false,
        size: const Size(390, 844),
      );
      expect(find.byType(RelicHeader), findsOneWidget);
      expect(tester.getSize(find.byType(LevelEmblem)).width, 77);
      expect(tester.getRect(find.byType(RelicPanel)).left, 16);
      expect(tester.getRect(find.byType(RelicPanel)).width, 358);
    });

    testWidgets('jendela sedang: kolomnya paling lebar 400', (tester) async {
      await open(tester, size: const Size(900, 800));
      // Termasuk sinar di sekeliling tombol.
      expect(tester.getSize(find.byType(AutofillGroup)).width, 406);
    });

    testWidgets('isian tetap saat jendela menyempit', (tester) async {
      await open(tester, page: '/daftar');
      await type(tester, 0, 'Arka');
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.text('Arka'), findsNWidgets(2));
    });
  });

  testWidgets('nama di Daftar ikut saat diketik', (tester) async {
    await open(tester, page: '/daftar', language: 'id');
    await type(tester, 0, 'Arka Pradipta');
    // Di kolomnya dan di bawah emblem.
    expect(find.text('Arka Pradipta'), findsNWidgets(2));
    await type(tester, 0, 'x' * 80);
    expect(tester.takeException(), isNull);
  });

  testWidgets('password salah memunculkan popup', (tester) async {
    await open(
      tester,
      auth: FakeAuth()..failWith = AuthFailure.wrongCredentials,
    );
    await type(tester, 0, 'a@contoh.test');
    await type(tester, 1, 'salah123');
    await tap(tester, find.text('Masuk'));
    expect(find.textContaining('salah'), findsWidgets);
    expect(find.byType(MasukScreen), findsOneWidget);
  });

  testWidgets('aturan password di Daftar mendorong kolom di bawahnya', (
    tester,
  ) async {
    await open(tester, page: '/daftar');
    final before = tester.getTopLeft(find.byType(TextField).at(3)).dy;
    await type(tester, 2, '123456');
    await tap(tester, find.byType(TextField).at(3));
    expect(
      find.text('Minimal 8 karakter, berisi huruf dan angka.'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byType(TextField).at(3)).dy,
      greaterThan(before),
    );
  });

  testWidgets('offline: kotak dengan Coba lagi', (tester) async {
    final auth = await open(
      tester,
      auth: FakeAuth()..failWith = AuthFailure.noConnection,
    );
    await type(tester, 0, 'a@contoh.test');
    await type(tester, 1, 'rahasia123');
    await tap(tester, find.text('Masuk'));
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    await tap(tester, find.text('Coba lagi'));
    expect(auth.calls, 2);
  });

  testWidgets('tombol memuat: titik-titik, tidak bisa ditekan dua kali', (
    tester,
  ) async {
    final auth = _SlowAuth();
    await open(tester, auth: auth);
    await type(tester, 0, 'a@contoh.test');
    await type(tester, 1, 'rahasia123');
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.byType(LoadingDots), findsOneWidget);
    expect(find.text('Masuk'), findsNothing);
    await tester.tap(find.byType(LoadingDots));
    await tester.pump();
    expect(auth.calls, 1);
    final faded = tester.widgetList<Opacity>(
      find.ancestor(
        of: find.byType(LoadingDots),
        matching: find.byType(Opacity),
      ),
    );
    expect(faded.every((o) => o.opacity == 1), isTrue);
    auth.done.complete();
    await tester.pump();
  });

  testWidgets('Enter di kolom terakhir mengirim', (tester) async {
    final auth = await open(tester);
    await type(tester, 0, 'a@contoh.test');
    await type(tester, 1, 'rahasia123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(auth.calls, 1);
  });

  testWidgets('web: logo membuka home', (tester) async {
    for (final size in const [Size(1280, 800), Size(390, 844)]) {
      await open(tester, size: size);
      await tap(tester, find.byType(HomeLogo));
      expect(find.byType(HomeScreen), findsOneWidget, reason: '$size');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Android: logo hanya gambar, Daftar dan kembali jalan', (
    tester,
  ) async {
    await open(tester, web: false, size: const Size(390, 844));
    expect(tester.getSize(find.byType(AspectRatio)).width, 300);
    expect(find.byTooltip('Ke halaman home'), findsNothing);
    await tester.tap(find.byType(HomeLogo));
    await tester.pumpAndSettle();
    expect(find.byType(MasukScreen), findsOneWidget);
    await tap(tester, find.text('Daftar'));
    expect(find.byType(DaftarScreen), findsOneWidget);
    await tap(tester, find.byTooltip('Kembali'));
    expect(find.byType(MasukScreen), findsOneWidget);
  });
}
