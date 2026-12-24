import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/widgets/relic_header.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/theme/relic_colors.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';

void main() {
  Future<void> open(WidgetTester tester, Locale locale) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuth(isSignedIn: true)),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          tasksProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder title(String text) =>
      find.descendant(of: find.byType(RelicHeader), matching: find.text(text));

  testWidgets('keempat tab bisa dipindah', (tester) async {
    await open(tester, const Locale('id'));
    expect(title('Hari Ini'), findsOneWidget);
    for (final tab in ['Weekly', 'Habit', 'Karakter', 'Hari Ini']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(title(tab), findsOneWidget);
    }
  });

  testWidgets('tombol tambah tidak bergeser saat pesan muncul', (tester) async {
    await open(tester, const Locale('id'));
    final button = find.byType(FloatingActionButton);
    // Di Hari Ini tombolnya sudah menambah tugas, jadi dicoba di tab lain.
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    final before = tester.getCenter(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Segera hadir.'), findsOneWidget);
    expect(tester.getCenter(button), before);
  });

  testWidgets('bahasa mengikuti perangkat', (tester) async {
    await open(tester, const Locale('en', 'US'));
    expect(title('Today'), findsOneWidget);
  });

  testWidgets('bahasa lain memakai Bahasa Inggris', (tester) async {
    await open(tester, const Locale('ja'));
    expect(title('Today'), findsOneWidget);
  });

  testWidgets('warna mengikuti mode terang dan gelap', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    Color background() =>
        tester.element(find.byType(RelicHeader)).relic.background;

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await open(tester, const Locale('id'));
    expect(background(), RelicColors.light.background);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(background(), RelicColors.dark.background);
  });

  testWidgets('huruf sangat besar tidak membuat tampilan meluap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const Locale('id'));
    expect(tester.takeException(), isNull);
  });
}
