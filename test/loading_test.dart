import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/loading/loading_dots.dart';
import 'package:rn_questlog/core/widgets/loading/loading_gems.dart';
import 'package:rn_questlog/core/widgets/loading/loading_screen.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';

void main() {
  final gems = find.byType(LoadingGems);
  final screen = find.byType(LoadingScreen);
  final logo = find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName.contains('logo-'),
  );
  final failure = find.text('Belum bisa dimuat');
  const ms = Duration(milliseconds: 1);

  Future<void> open(
    WidgetTester tester, {
    required FakeSync sync,
    required Stream<List<Task>> tasks,
    FakeAuth? auth,
  }) async {
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            auth ?? FakeAuth(isSignedIn: true),
          ),
          syncServiceProvider.overrideWith((ref) => sync),
          tasksProvider.overrideWith((ref) => tasks),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  /// `pumpAndSettle` tidak bisa dipakai selama loading masih bergerak.
  Future<void> wait(WidgetTester tester, int milliseconds) async {
    for (var left = milliseconds; left > 0; left -= 50) {
      await tester.pump(ms * 50);
    }
  }

  List<Task> list() => [Task(id: '1', title: 'Belajar', plannedDate: today())];

  testWidgets('data yang cepat datang tidak menampilkan loading', (
    tester,
  ) async {
    final tasks = StreamController<List<Task>>();
    await open(tester, sync: FakeSync(), tasks: tasks.stream);
    await wait(tester, 200);
    expect(gems, findsNothing);
    tasks.add(list());
    await wait(tester, 100);
    expect(gems, findsNothing);
    expect(find.text('Belajar'), findsOneWidget);
    await wait(tester, 1000);
    expect(gems, findsNothing);
  });

  testWidgets('loading muncul setelah 0,3 detik dan tampil 0,5 detik', (
    tester,
  ) async {
    final tasks = StreamController<List<Task>>();
    await open(tester, sync: FakeSync(), tasks: tasks.stream);
    await wait(tester, 350);
    expect(gems, findsOneWidget);
    expect(find.text('Hari Ini'), findsWidgets); // header dan menu tetap ada
    tasks.add(list());
    await wait(tester, 300);
    expect(gems, findsOneWidget);
    expect(find.text('Belajar'), findsNothing);
    await wait(tester, 300);
    expect(gems, findsNothing);
    expect(find.text('Belajar'), findsOneWidget);
  });

  testWidgets('15 detik tanpa kabar: panel gagal, lalu Coba lagi', (
    tester,
  ) async {
    final sync = FakeSync();
    await open(tester, sync: sync, tasks: const Stream.empty());
    await wait(tester, 14900);
    expect(failure, findsNothing);
    await wait(tester, 200);
    expect(failure, findsOneWidget);
    expect(gems, findsNothing);
    await tester.tap(find.text('Coba lagi'));
    await wait(tester, 400);
    expect(sync.refreshes, 1);
    expect(failure, findsNothing);
    expect(gems, findsOneWidget);
  });

  group('perangkat yang belum punya data akun', () {
    SyncState state({double? progress, bool loaded = false}) =>
        SyncState(online: true, pending: 0, loaded: loaded, progress: progress);

    testWidgets('layar penuh sampai unduhan pertama selesai', (tester) async {
      final sync = FakeSync(loaded: false);
      await open(tester, sync: sync, tasks: Stream.value(const []));
      await wait(tester, 400);
      expect(screen, findsOneWidget);
      // Selama masih maju, 15 detiknya dihitung ulang.
      for (final progress in [0.2, 0.6]) {
        await wait(tester, 10000);
        sync.states.add(state(progress: progress));
        await wait(tester, 50);
      }
      expect(screen, findsOneWidget);
      sync.states.add(state(loaded: true));
      await wait(tester, 800);
      expect(screen, findsNothing);
      expect(find.text('Apa satu hal terpenting hari ini?'), findsOneWidget);
    });

    testWidgets('sejak database dibuka hanya ada satu loading', (tester) async {
      final service = Completer<SyncService>();
      final sync = FakeSync(loaded: false);
      tester.platformDispatcher.localesTestValue = [const Locale('id')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              FakeAuth(isSignedIn: true),
            ),
            syncServiceProvider.overrideWith((ref) => service.future),
            tasksProvider.overrideWith((ref) async* {
              await ref.watch(syncServiceProvider.future);
              yield const <Task>[];
            }),
          ],
          child: const QuestLogApp(),
        ),
      );
      Future<void> step(int count) async {
        for (var i = 0; i < count; i++) {
          await tester.pump(ms * 50);
          expect(gems, findsNothing);
        }
      }

      // Hari Ini yang masih kosong tidak pernah terlihat.
      final cover = tester.widget<FadeTransition>(
        find.ancestor(of: screen, matching: find.byType(FadeTransition)).first,
      );
      expect(cover.opacity.value, 1);
      expect(logo, findsNothing);
      await step(40);
      expect(logo, findsWidgets);
      service.complete(sync);
      await step(20);
      expect(screen, findsOneWidget);
      sync.states.add(state(loaded: true));
      await step(20);
      expect(screen, findsNothing);
      expect(find.text('Apa satu hal terpenting hari ini?'), findsOneWidget);
    });

    testWidgets('unduhan berhenti: panel gagal, dan tab lain bisa dibuka', (
      tester,
    ) async {
      final sync = FakeSync(loaded: false, online: false);
      await open(tester, sync: sync, tasks: Stream.value(const []));
      await wait(tester, 16000);
      expect(screen, findsNothing);
      expect(failure, findsOneWidget);
      await tester.tap(find.text('Karakter'));
      await wait(tester, 500);
      expect(find.text('Akun dan Sinkronisasi'), findsOneWidget);
      // Internet kembali: isinya masuk tanpa perlu menekan apa pun.
      await tester.tap(find.text('Hari Ini').last);
      sync.states.add(state(loaded: true));
      await wait(tester, 800);
      expect(failure, findsNothing);
      expect(find.text('Apa satu hal terpenting hari ini?'), findsOneWidget);
    });
  });

  testWidgets('sedang menyambung tidak disebut offline', (tester) async {
    final sync = FakeSync();
    await open(tester, sync: sync, tasks: Stream.value(list()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karakter'));
    await tester.pumpAndSettle();
    sync.states.add(
      const SyncState(
        online: false,
        connecting: true,
        pending: 0,
        loaded: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Menyinkronkan...'), findsOneWidget);
    expect(find.text('Offline'), findsNothing);
    sync.states.add(const SyncState(online: false, pending: 0, loaded: true));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsWidgets);
  });

  testWidgets('tombol Masuk menampilkan "Sedang memuat"', (tester) async {
    final auth = _SlowAuth();
    await open(
      tester,
      sync: FakeSync(),
      tasks: Stream.value(const []),
      auth: auth,
    );
    await tester.pumpAndSettle();
    final button = find.byType(RelicButton);
    final width = tester.getSize(button).width;
    await tester.enterText(find.byType(TextField).at(0), 'a@contoh.test');
    await tester.enterText(find.byType(TextField).at(1), 'apa saja');
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await wait(tester, 50);
    expect(find.byType(LoadingDots), findsOneWidget);
    expect(find.text('Sedang memuat'), findsOneWidget);
    expect(tester.widget<RelicButton>(button).busyChild, isNotNull);
    expect(tester.getSize(button).width, width);
    auth.answer.complete();
    for (var i = 0; i < 4; i++) {
      await tester.pump(ms * 50);
      expect(find.widgetWithText(FilledButton, 'Masuk'), findsNothing);
    }
    await tester.pumpAndSettle();
    expect(find.text('Hari Ini'), findsWidgets);
  });
}

class _SlowAuth extends FakeAuth {
  final answer = Completer<void>();

  @override
  Future<void> signIn({required String email, required String password}) async {
    await answer.future;
    await super.signIn(email: email, password: password);
  }
}
