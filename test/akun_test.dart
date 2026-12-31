import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/widgets/relic_header.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/features/akun/account_rules.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';

const _rule = 'Minimal 8 karakter, berisi huruf dan angka.';

void main() {
  test('aturan password', () {
    expect(isValidPassword('abc1234'), isFalse); // 7 karakter
    expect(isValidPassword('abcdefgh'), isFalse); // tanpa angka
    expect(isValidPassword('12345678'), isFalse); // tanpa huruf
    expect(isValidPassword('abcd1234'), isTrue);
    expect(isValidPassword('Abcd 123!'), isTrue);
  });

  Future<void> open(WidgetTester tester, FakeAuth auth) async {
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(412, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          tasksProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.widgetWithText(RelicButton, label);
  Future<void> type(WidgetTester tester, int index, String text) =>
      tester.enterText(find.byType(TextField).at(index), text);

  Future<void> openSignUp(WidgetTester tester, FakeAuth auth) async {
    await open(tester, auth);
    final link = find.widgetWithText(TextButton, 'Daftar');
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.text('Buat Karaktermu'), findsOneWidget);
  }

  testWidgets('masuk, lalu keluar', (tester) async {
    final auth = FakeAuth();
    await open(tester, auth);
    expect(find.text('Selamat datang kembali'), findsOneWidget);

    await type(tester, 0, 'a@contoh.test');
    await type(tester, 1, 'apa saja');
    await tester.ensureVisible(button('Masuk'));
    await tester.pump();
    await tester.tap(button('Masuk'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(RelicHeader, 'Hari Ini'), findsOneWidget);

    await tester.tap(find.text('Karakter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Akun dan Sinkronisasi'));
    await tester.pumpAndSettle();
    expect(find.text('tes@contoh.test'), findsOneWidget);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('password salah: pesan muncul dan isian tidak hilang', (
    tester,
  ) async {
    await open(tester, FakeAuth()..failWith = AuthFailure.wrongCredentials);
    await type(tester, 0, 'a@contoh.test');
    await type(tester, 1, 'salah');
    await tester.ensureVisible(button('Masuk'));
    await tester.pump();
    await tester.tap(button('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(find.text('a@contoh.test'), findsOneWidget);
  });

  testWidgets('tidak ada internet: tombol Coba lagi mengulang', (tester) async {
    final auth = FakeAuth()..failWith = AuthFailure.noConnection;
    await open(tester, auth);
    await type(tester, 0, 'a@contoh.test');
    await type(tester, 1, 'abcd1234');
    await tester.ensureVisible(button('Masuk'));
    await tester.pump();
    await tester.tap(button('Masuk'));
    await tester.pumpAndSettle();
    auth.failWith = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(auth.calls, 2);
    expect(find.widgetWithText(RelicHeader, 'Hari Ini'), findsOneWidget);
  });

  testWidgets('popup password muncul setelah pindah kolom', (tester) async {
    await openSignUp(tester, FakeAuth());
    await type(tester, 2, 'abc');
    await tester.pumpAndSettle();
    expect(find.text(_rule), findsNothing); // masih mengetik

    await tester.tap(find.byType(TextField).at(3));
    await tester.pumpAndSettle();
    expect(find.text(_rule), findsOneWidget);

    await type(tester, 2, 'abcd1234');
    await tester.pumpAndSettle();
    expect(find.text(_rule), findsNothing);
  });

  testWidgets('akun tidak dibuat selama isian belum benar', (tester) async {
    final auth = FakeAuth();
    await openSignUp(tester, auth);
    await type(tester, 0, 'Arka');
    await tester.pump();
    expect(find.text('Arka'), findsNWidgets(2)); // kolom dan kartu karakter
    await type(tester, 1, 'arka@contoh.test');
    await type(tester, 2, 'abcd1234');
    await type(tester, 3, 'abcd9999');
    await tester.ensureVisible(button('Daftar'));
    await tester.pump();
    await tester.tap(button('Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Password belum sama.'), findsOneWidget);
    expect(auth.calls, 0);

    await type(tester, 3, 'abcd1234');
    await tester.ensureVisible(button('Daftar'));
    await tester.pump();
    await tester.tap(button('Daftar'));
    await tester.pumpAndSettle();
    expect(auth.calls, 1);
    expect(auth.characterName, 'Arka');
    // Sesudah mendaftar, Selamat Datang dulu.
    expect(find.text('Halo, Arka!'), findsOneWidget);
    await tester.ensureVisible(find.text('Nanti saja'));
    await tester.tap(find.text('Nanti saja'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(RelicHeader, 'Hari Ini'), findsOneWidget);
  });

  testWidgets('huruf besar di HP kecil tidak meluap', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openSignUp(tester, FakeAuth());
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
