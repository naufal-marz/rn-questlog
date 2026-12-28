import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';

void main() {
  late FakeAuth auth;
  var opened = 0;

  Future<void> open(WidgetTester tester, FakeSync sync) async {
    auth = FakeAuth(isSignedIn: true);
    opened = 0;
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          openSyncProvider.overrideWithValue((_) async {
            opened++;
            return sync;
          }),
          tasksProvider.overrideWith(
            (ref) => Stream.value([
              Task(id: '1', title: 'Belajar', plannedDate: today()),
            ]),
          ),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapSignOut(WidgetTester tester) async {
    await tester.tap(find.text('Karakter'));
    await tester.pumpAndSettle();
    final account = find.text('Akun dan Sinkronisasi');
    await tester.ensureVisible(account);
    await tester.pumpAndSettle();
    await tester.tap(account);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
  }

  testWidgets('saat online, statusnya hanya ada di Karakter', (tester) async {
    await open(tester, FakeSync());
    expect(find.text('Belajar'), findsOneWidget);
    expect(find.text('Semua tersimpan'), findsNothing);
    await tester.tap(find.text('Karakter'));
    await tester.pumpAndSettle();
    expect(find.text('Semua tersimpan'), findsOneWidget);
  });

  testWidgets('tarik ke bawah saat offline menampilkan pesan', (tester) async {
    final sync = FakeSync(pending: 2, online: false);
    await open(tester, sync);
    expect(find.text('Offline, 2 perubahan menunggu'), findsOneWidget);

    await tester.fling(find.text('Belajar'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(sync.refreshes, 1);
    expect(find.textContaining('Datamu tetap tersimpan'), findsOneWidget);
  });

  testWidgets('keluar tanpa perubahan tertunda: ditanya dulu', (tester) async {
    final sync = FakeSync();
    await open(tester, sync);
    await tapSignOut(tester);
    expect(find.text('Keluar dari akun?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(sync.cleared, isFalse);
    expect(auth.isSignedIn, isTrue);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();
    expect(sync.cleared, isTrue);
    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('keluar saat ada 3 perubahan tertunda', (tester) async {
    final sync = FakeSync(pending: 3, online: false);
    await open(tester, sync);
    await tapSignOut(tester);
    expect(find.text('3 perubahan belum tersimpan di server'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(sync.cleared, isFalse);
    expect(auth.isSignedIn, isTrue);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tetap keluar dan buang perubahan'));
    await tester.pumpAndSettle();
    expect(sync.cleared, isTrue);
    expect(find.text('Selamat datang kembali'), findsOneWidget);
  });

  testWidgets('masuk lagi ke akun yang sama membuka sinkronisasi baru', (
    tester,
  ) async {
    await open(tester, FakeSync());
    expect(opened, 1);
    await tapSignOut(tester);
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'a@contoh.test');
    await tester.enterText(find.byType(TextField).at(1), 'apa saja');
    await tester.ensureVisible(find.widgetWithText(RelicButton, 'Masuk'));
    await tester.pump();
    await tester.tap(find.widgetWithText(RelicButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Belajar'), findsOneWidget);
    expect(opened, 2);
  });

  testWidgets('berganti akun berkali-kali tidak menampilkan data akun lain', (
    tester,
  ) async {
    auth = FakeAuth(isSignedIn: false);
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final owners = <SyncService, String>{};
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          openSyncProvider.overrideWithValue((userId) async {
            final sync = FakeSync();
            owners[sync] = userId;
            return sync;
          }),
          tasksProvider.overrideWith((ref) async* {
            final sync = await ref.watch(syncServiceProvider.future);
            yield [
              Task(
                id: '1',
                title: 'Milik ${owners[sync]}',
                plannedDate: today(),
              ),
            ];
          }),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();

    for (final akun in ['a', 'b', 'a', 'a', 'b', 'a']) {
      await tester.enterText(find.byType(TextField).at(0), '$akun@contoh.test');
      await tester.enterText(find.byType(TextField).at(1), 'apa saja');
      await tester.ensureVisible(find.widgetWithText(RelicButton, 'Masuk'));
      await tester.pump();
      await tester.tap(find.widgetWithText(RelicButton, 'Masuk'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Milik '), findsOneWidget);
      expect(find.text('Milik $akun@contoh.test'), findsOneWidget);
      await tapSignOut(tester);
      await tester.tap(find.text('Keluar').last);
      await tester.pumpAndSettle();
      expect(find.text('Selamat datang kembali'), findsOneWidget);
    }
    expect(owners, hasLength(6));
  });
}
