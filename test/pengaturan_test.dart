import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/config/app_config.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/l10n/app_localizations.dart';
import 'package:rn_questlog/core/navigation/side_menu.dart';
import 'package:rn_questlog/core/sync/pending_change.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/theme/app_theme.dart';
import 'package:rn_questlog/core/theme/relic_colors.dart';
import 'package:rn_questlog/core/theme/theme_choice.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/karakter/character_stats.dart';
import 'package:rn_questlog/features/karakter/karakter_screen.dart';
import 'package:rn_questlog/features/karakter/level_emblem.dart';
import 'package:rn_questlog/features/karakter/web_address.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';
import 'package:rn_questlog/game/xp.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';
import 'fake_xp.dart';

const _phone = Size(390, 844);
const _web = Size(1440, 900);

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

void main() {
  // Hari Rabu, supaya tidak ada ajakan mingguan.
  final day = addDays(mondayOf(today()), 2);
  late FakeXp xp;
  late FakeSync sync;
  late DevicePreferences device;
  late GoRouter router;

  setUp(() {
    xp = FakeXp();
    sync = FakeSync();
    device = DevicePreferences();
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = _phone,
    double text = 1,
    String path = '/karakter',
  }) async {
    debugPhoneDesign = size.width < 1000;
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
          authRepositoryProvider.overrideWithValue(FakeAuth(isSignedIn: true)),
          syncServiceProvider.overrideWith((ref) => sync),
          xpRepositoryProvider.overrideWith((ref) => xp),
          taskRepositoryProvider.overrideWith((ref) => FakeTasks()),
          categoriesProvider.overrideWith(
            (ref) => Stream.value(const [
              Category(
                id: 'k',
                defaultKey: 'study',
                questClass: QuestClass.scholar,
              ),
            ]),
          ),
          devicePreferencesProvider.overrideWithValue(device),
          currentDayProvider.overrideWith(() => _FixedDay(day)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    router = GoRouter.of(tester.element(find.byType(Scaffold).last))..go(path);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Di tengah, supaya tidak tertutup tepi header.
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> wait(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  RelicButton button(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(RelicButton, label));

  group('Karakter', () {
    testWidgets('angka dari riwayat XP', (tester) async {
      for (var i = 0; i < 3; i++) {
        xp.add(10, day: day);
      }
      // Rekor 4 hari yang sudah lewat, dan Api yang sekarang 1 hari.
      await xp.addQuests([
        for (final ago in [0, 5, 6, 7, 8])
          XpEvent(
            source: XpSource.dailyQuest,
            day: addDays(day, -ago),
            amount: 0,
          ),
      ]);
      await open(tester);
      final stats = tester
          .widget<CharacterStats>(find.byType(CharacterStats))
          .game;
      expect((stats.streak, stats.bestStreak, stats.doneInAll), (1, 4, 3));
      expect(find.text('Arka'), findsWidgets);
      expect(find.text('1 kategori'), findsOneWidget);
      expect(find.text('Terbuka di level 5'), findsOneWidget);
    });

    testWidgets('di komputer, isi Pengaturan terbuka di dalam kotaknya', (
      tester,
    ) async {
      await open(tester, size: _web);
      final back = find.byTooltip('Kembali');
      for (final (row, inside) in [
        ('Pilih Class', find.text('+20%')),
        ('Tampilan', find.text('Ikuti perangkat')),
        ('Akun dan Sinkronisasi', find.text('tes@contoh.test')),
        ('Kategori', find.text('Tambah kategori')),
      ]) {
        await tap(tester, find.text(row));
        expect(inside, findsOneWidget, reason: row);
        expect(find.byType(CharacterStats), findsOneWidget);
        await tap(tester, back);
        expect(find.text('Tentang Aplikasi'), findsOneWidget);
      }

      // Alamatnya juga bisa dibuka langsung.
      router.go('/kategori');
      await tester.pumpAndSettle();
      expect(find.text('Tambah kategori'), findsOneWidget);
      await tap(tester, back);
      expect(find.text('Tentang Aplikasi'), findsOneWidget);
    });

    testWidgets('kotak kiri bawah memakai nama dari profil', (tester) async {
      await open(tester, size: _web);
      expect(
        find.descendant(of: find.byType(SideMenu), matching: find.text('Arka')),
        findsOneWidget,
      );
    });
  });

  testWidgets('tombol Keluar di halaman Karakter', (tester) async {
    for (final size in [_phone, const Size(500, 900), _web]) {
      sync = FakeSync();
      await open(tester, size: size);
      await tap(tester, find.text('Keluar'));
      expect(find.text('Keluar dari akun?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(sync.cleared, isFalse, reason: '$size');

      await tap(tester, find.text('Keluar'));
      await tester.tap(find.text('Keluar').last);
      await tester.pumpAndSettle();
      expect(sync.cleared, isTrue, reason: '$size');
      // Sesudah keluar: di web ke halaman home, di HP ke Masuk.
      expect(
        find.text(
          size == _web
              ? 'Siap memulai petualanganmu?'
              : 'Selamat datang kembali',
        ),
        findsOneWidget,
      );
    }
  });

  group('garis XP', () {
    LevelEmblem emblem(WidgetTester tester) =>
        tester.widget(find.byType(LevelEmblem).first);

    /// Posisi garisnya di tiap 50 milidetik.
    Future<List<double>> frames(WidgetTester tester) async {
      final all = <double>[];
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        all.add(emblem(tester).level + emblem(tester).fraction);
      }
      return all;
    }

    void expectSmooth(
      List<double> all, {
      required double from,
      required double to,
    }) {
      expect(all.first, closeTo(from, 0.02));
      expect(all.last, closeTo(to, 0.001));
      final between = all.where(
        (at) => (at - from).abs() > 0.01 && (at - to).abs() > 0.01,
      );
      expect(between.length, greaterThan(5));
    }

    testWidgets('bergerak saat naik, naik level, dan mundur', (tester) async {
      xp.add(60, day: addDays(day, -1)); // Level 2, 10 dari 200.
      await open(tester, size: _web);
      expect(emblem(tester).fraction, closeTo(0.05, 0.001));

      xp.add(100, day: day);
      expectSmooth(await frames(tester), from: 2.05, to: 2.55);

      // Penuh dulu, lalu mulai dari nol di level 3.
      xp.add(105, day: day);
      final up = await frames(tester);
      expectSmooth(up, from: 2.55, to: 3.05);
      expect(up.any((at) => at > 2.8 && at < 3), isTrue);
      await wait(tester);
      await tester.tap(find.widgetWithText(RelicButton, 'Lanjut'));
      await tester.pumpAndSettle();

      xp.events.removeLast();
      await xp.addQuests([]);
      expectSmooth(await frames(tester), from: 3.05, to: 2.55);
    });

    testWidgets('di HP diputar saat Karakter dibuka, satu kali', (
      tester,
    ) async {
      xp.add(60, day: addDays(day, -1));
      await open(tester, path: '/hari-ini');
      expect(find.byType(LevelEmblem), findsNothing);
      for (final (from, to) in [(2.05, 2.3), (2.3, 2.55)]) {
        xp.add(50, day: day);
        await wait(tester);
        await tester.tap(find.text('Karakter'));
        await tester.pump();
        expectSmooth(await frames(tester), from: from, to: to);
        router.go('/hari-ini');
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Karakter'));
      await tester.pump();
      expect((await frames(tester)).toSet(), hasLength(1));
    });

    testWidgets('langsung pindah kalau animasi dimatikan', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      xp.add(60, day: addDays(day, -1));
      await open(tester, size: _web);
      xp.add(100, day: day);
      await tester.pump();
      await tester.pump();
      expect(emblem(tester).fraction, closeTo(0.55, 0.001));
    });
  });

  group('Pilih Class', () {
    testWidgets('sebelum level 5 hanya bisa dilihat', (tester) async {
      xp.add(100, day: day);
      await open(tester);
      await wait(tester);
      await tap(tester, find.text('Pilih Class'));
      await tap(tester, find.text('Druid'));
      expect(button(tester, 'Terbuka di level 5').onPressed, isNull);
      expect(xp.profile.questClass, isNull);
    });

    testWidgets('dipilih, lalu diganti', (tester) async {
      xp.add(1000, day: day);
      await open(tester);
      await wait(tester);
      await tap(tester, find.text('Pilih Class'));
      await tap(tester, find.text('Monk'));
      // Pembaca layar hanya menyebut satu kartu yang dipilih.
      expect(find.bySemanticsLabel(RegExp('Dipilih')), findsOneWidget);
      await tap(tester, find.widgetWithText(RelicButton, 'Jadi Monk'));
      expect(xp.profile.questClass, QuestClass.monk);
      expect(find.text('+20%'), findsNothing);

      // Levelnya turun: class-nya tetap, dan masih bisa diganti.
      xp.events.clear();
      xp.add(100, day: day);
      await wait(tester);
      await tap(tester, find.text('Pilih Class'));
      expect(button(tester, 'Class-mu sekarang').onPressed, isNull);
      await tap(tester, find.text('Druid'));
      await tap(tester, find.widgetWithText(RelicButton, 'Jadi Druid'));
      expect(xp.profile.questClass, QuestClass.druid);
    });

    testWidgets('ditawarkan di popup level 5, sekali', (tester) async {
      for (final size in [_phone, _web]) {
        for (final choose in [true, false]) {
          xp = FakeXp()..add(900, day: day);
          device = DevicePreferences();
          await open(tester, size: size);
          await wait(tester);
          xp.add(200, day: day);
          await wait(tester);
          expect(find.text('Terbuka: pilihan class'), findsOneWidget);
          await tap(
            tester,
            choose
                ? find.widgetWithText(RelicButton, 'Pilih Class')
                : find.text('Nanti saja'),
          );
          expect(find.text('Naik Level!'), findsNothing);
          expect(find.text('+20%'), choose ? findsOneWidget : findsNothing);
          if (choose) {
            await tester.tapAt(const Offset(5, 5));
            await tester.pumpAndSettle();
          }

          // Level 6 kembali ke tombol biasa.
          xp.add(600, day: day);
          await wait(tester);
          expect(find.text('Terbuka: pilihan class'), findsNothing);
          await tap(tester, find.widgetWithText(RelicButton, 'Lanjut'));
        }
      }
    });

    testWidgets('yang sudah punya class tidak ditawari lagi', (tester) async {
      xp
        ..profile = (name: 'Arka', questClass: QuestClass.monk)
        ..add(900, day: day);
      await open(tester);
      await wait(tester);
      xp.add(200, day: day);
      await wait(tester);
      expect(find.widgetWithText(RelicButton, 'Lanjut'), findsOneWidget);
      expect(find.text('Terbuka: pilihan class'), findsNothing);
      await tap(tester, find.widgetWithText(RelicButton, 'Lanjut'));
    });
  });

  testWidgets('Tampilan langsung berubah dan diingat perangkat', (
    tester,
  ) async {
    await open(tester);
    double darkness() =>
        tester.element(find.byType(KarakterScreen)).relic.darkness;
    expect(darkness(), 0);
    await tap(tester, find.text('Tampilan'));
    await tap(tester, find.text('Gelap'));
    expect(darkness(), 1);
    expect(find.text('Terang'), findsOneWidget);

    await open(tester);
    expect(darkness(), 1);
    expect(find.text('Gelap'), findsOneWidget);
    expect(
      ProviderScope.containerOf(tester.element(find.byType(KarakterScreen)))
          .read(themeChoiceProvider),
      ThemeMode.dark,
    );
  });

  testWidgets('Akun: daftar yang menunggu dikirim, dalam kalimat biasa', (
    tester,
  ) async {
    sync = FakeSync(
      pending: 7,
      online: false,
      changes: const [
        PendingChange('tasks', ChangeKind.added, name: 'Beli token'),
        PendingChange('tasks', ChangeKind.done, name: 'Laporan'),
        PendingChange('habit_logs', ChangeKind.added, name: 'Membaca'),
        PendingChange('questlines', ChangeKind.removed),
        PendingChange('profiles', ChangeKind.edited, value: 'monk'),
      ],
    );
    await open(tester, path: '/akun');
    expect(find.text('Offline, 7 perubahan menunggu'), findsOneWidget);
    expect(find.text('Tugas baru: Beli token'), findsOneWidget);
    expect(find.textContaining('Monk'), findsOneWidget);
    expect(find.text('dan 2 lainnya'), findsOneWidget);

    sync.states.add(const SyncState(online: true, pending: 0, loaded: true));
    await tester.pumpAndSettle();
    expect(find.text('Semua tersimpan'), findsOneWidget);
    expect(find.text('Menunggu dikirim'), findsNothing);
  });

  testWidgets('Lanjutkan di web: tekan alamatnya untuk menyalin', (
    tester,
  ) async {
    const device = MethodChannel('rn_questlog/device');
    const address = 'rn-questlog-staging.web.app';
    final messenger = tester.binding.defaultBinaryMessenger;
    String? copied;
    final notices = <Object?>[];
    messenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      })
      ..setMockMethodCallHandler(device, (call) async {
        notices.add((call.method, call.arguments));
        return null;
      });
    addTearDown(
      () => messenger
        ..setMockMethodCallHandler(SystemChannels.platform, null)
        ..setMockMethodCallHandler(device, null),
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (width, text) in [(393.0, 1.0), (320.0, 1.0), (320.0, 2.0)]) {
      copied = null;
      notices.clear();
      tester.view.physicalSize = Size(width, 700);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(Brightness.light),
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: text,
            maxScaleFactor: text,
            child: child!,
          ),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: ContinueOnWeb(url: 'https://$address'),
            ),
          ),
        ),
      );
      final line = tester.renderObject<RenderParagraph>(find.text(address));
      expect(line.size.height, lessThan(14.5 * text * 1.25 * 1.5));
      expect(line.didExceedMaxLines, isFalse);
      expect(find.byIcon(Icons.copy_outlined), findsNothing);
      await tester.tap(find.text(address));
      await tester.pumpAndSettle();
      expect(copied, 'https://$address');
      expect(notices, [('copied', 'Alamatnya sudah disalin.')]);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  test('nomor versi sama dengan pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(RegExp('^version: ${AppConfig.version}\\+', multiLine: true)),
    );
  });

  testWidgets('muat di layar kecil dan huruf besar', (tester) async {
    for (final size in const [
      Size(320, 568),
      Size(1000, 640),
      Size(1920, 1080),
    ]) {
      for (final text in [1.0, 2.0]) {
        xp = FakeXp()..add(1000, day: day);
        for (final path in ['/karakter', '/akun', '/tentang', '/kategori']) {
          await open(tester, size: size, text: text, path: path);
          expect(tester.takeException(), isNull, reason: '$size $text $path');
        }
        router.go('/karakter');
        await tester.pumpAndSettle();
        for (final row in ['Pilih Class', 'Tampilan']) {
          expect(find.text(row), findsWidgets, reason: '$size $text $row');
          await tap(tester, find.text(row).last);
          expect(tester.takeException(), isNull, reason: '$size $text $row');
          if (size.width < 1000) {
            await tester.tapAt(const Offset(5, 5));
            await tester.pumpAndSettle();
          } else {
            await tap(tester, find.byTooltip('Kembali'));
          }
        }
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
