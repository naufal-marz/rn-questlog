import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_checkbox.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/tugas/focus_panel.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';
import 'package:rn_questlog/features/tugas/task_row.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

void main() {
  late FakeTasks tasks;

  setUp(() => tasks = FakeTasks());

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuth(isSignedIn: true)),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          categoriesProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder box(String title) =>
      find.byWidgetPredicate((w) => w is RelicCheckbox && w.label == title);
  Finder inFocus(String title) =>
      find.descendant(of: find.byType(FocusPanel), matching: find.text(title));

  testWidgets('kosong: menawarkan satu tugas lewat Tambah Cepat', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Apa satu hal terpenting hari ini?'), findsOneWidget);
    await tap(tester, find.text('Tulis satu tugas...'));
    await tester.enterText(find.byType(TextField), 'Pesan tiket');
    await tester.pump();
    await tap(tester, find.byType(RelicSquareButton));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('TUGAS LAIN'), findsOneWidget);
    expect(find.text('Pesan tiket'), findsOneWidget);
    expect(find.text('Apa satu hal terpenting hari ini?'), findsNothing);
  });

  testWidgets('centang memindahkan tugas ke Selesai yang terlipat', (
    tester,
  ) async {
    tasks
      ..seed('Balas email', day: addDays(today(), -1))
      ..seed('Pesan tiket')
      ..seed('Besok saja', day: addDays(today(), 1));
    await open(tester);
    expect(find.text('TERLAMBAT'), findsOneWidget);
    expect(find.text('Rencana kemarin'), findsOneWidget);
    expect(find.text('Besok saja'), findsNothing);

    await tap(tester, box('Balas email'));
    expect(find.text('TERLAMBAT'), findsNothing);
    expect(find.text('Balas email'), findsNothing);
    await tap(tester, find.text('Selesai (1)'));
    expect(find.text('Balas email'), findsOneWidget);

    await tap(tester, box('Pesan tiket'));
    expect(find.text('Semua tugas hari ini selesai'), findsOneWidget);
    await tap(tester, box('Pesan tiket'));
    expect(find.text('TUGAS LAIN'), findsOneWidget);
  });

  testWidgets('memilih fokus: nomor sesuai ketukan, paling banyak tiga', (
    tester,
  ) async {
    for (final title in ['A1', 'B2', 'C3', 'D4']) {
      tasks.seed(title);
    }
    await open(tester);
    await tap(tester, find.text('Pilih fokus'));
    expect(find.text('0 dari 3 dipilih'), findsOneWidget);
    for (final title in ['C3', 'A1', 'D4']) {
      await tap(tester, find.text(title));
    }
    expect(find.text('3 dari 3 dipilih'), findsOneWidget);
    await tap(tester, find.text('B2'));
    expect(find.text('3 dari 3 dipilih'), findsOneWidget);
    // Melepas satu memberi tempat, dan nomor lainnya merapat.
    await tap(tester, find.text('C3'));
    await tap(tester, find.text('B2'));
    await tap(tester, find.text('Mulai hari ini'));

    expect(inFocus('0 / 3'), findsOneWidget);
    expect(
      [for (final t in tasks.all) t.focusOrder],
      [1, 3, null, 2], // A1, B2, C3, D4
    );
    await tap(tester, box('A1'));
    expect(inFocus('1 / 3'), findsOneWidget);
    expect(inFocus('A1'), findsOneWidget);
    expect(find.textContaining('Selesai ('), findsNothing);

    // Dibuka lagi: pilihan sebelumnya masih ada. Kembali tidak menyimpan.
    await tap(tester, find.byTooltip('Pilih fokus'));
    expect(find.text('3 dari 3 dipilih'), findsOneWidget);
    await tap(tester, find.text('D4'));
    await tap(tester, find.text('Kembali'));
    expect(inFocus('1 / 3'), findsOneWidget);
  });

  testWidgets('tugas yang dipilih lalu dihapus di perangkat lain', (
    tester,
  ) async {
    final id = tasks.seed('A1');
    tasks.seed('B2');
    await open(tester);
    await tap(tester, find.text('Pilih fokus'));
    await tap(tester, find.text('A1'));
    await tap(tester, find.text('B2'));
    await tasks.delete(id);
    await tester.pumpAndSettle();
    expect(find.text('1 dari 3 dipilih'), findsOneWidget);
    await tap(tester, find.text('Mulai hari ini'));
    expect(inFocus('0 / 1'), findsOneWidget);
  });

  Future<void> wait(WidgetTester tester, int ms) async {
    for (var t = 0; t < ms; t += 20) {
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  testWidgets('tugas tercoret di tempatnya dulu, baru pindah ke Selesai', (
    tester,
  ) async {
    tasks
      ..seed('A1')
      ..seed('B2')
      ..seed('C3');
    await open(tester);
    final below = tester.getTopLeft(find.text('C3')).dy;

    await tester.tap(box('B2'));
    await wait(tester, 700);
    // Datanya sudah tersimpan, barisnya belum bergeser.
    expect(tasks.all[1].isDone, isTrue);
    expect(find.text('B2'), findsOneWidget);
    expect(tester.getTopLeft(find.text('C3')).dy, below);
    expect(find.textContaining('Selesai ('), findsNothing);

    await wait(tester, 400);
    final moving = tester.getTopLeft(find.text('C3')).dy;
    expect(moving, lessThan(below));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('C3')).dy, lessThan(moving));
    expect(find.text('B2'), findsNothing);
    expect(find.text('Selesai (1)'), findsOneWidget);
  });

  testWidgets('panel yang habis melipat tanpa lompatan', (tester) async {
    final id = tasks.seed('A1');
    tasks
      ..seed('B2')
      ..seed('C3');
    await tasks.setFocus(today(), [id]);
    await tasks.setDone('t2', done: true);
    await open(tester);
    double top() => tester.getTopLeft(find.textContaining('Selesai (')).dy;

    await tester.tap(box('B2'));
    await wait(tester, 900);
    var last = top();
    var biggest = 0.0;
    for (var i = 0; i < 40; i++) {
      // Bingkai pertama saat mulai melipat lama, seperti di HP yang sibuk.
      await tester.pump(Duration(milliseconds: i == 0 ? 200 : 16));
      final now = top();
      if ((last - now).abs() > biggest) biggest = (last - now).abs();
      last = now;
    }
    expect(find.text('TUGAS LAIN'), findsNothing);
    expect(biggest, lessThan(12));
  });

  testWidgets('centang yang dibatalkan sebelum melipat tetap di tempat', (
    tester,
  ) async {
    tasks
      ..seed('A1')
      ..seed('B2');
    await open(tester);
    await tester.tap(box('A1'));
    await wait(tester, 500);
    await tester.tap(box('A1'));
    await tester.pumpAndSettle();
    expect(tasks.all.first.isDone, isFalse);
    expect(find.text('A1'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('A1')).dy,
      lessThan(tester.getTopLeft(find.text('B2')).dy),
    );
    expect(find.textContaining('Selesai ('), findsNothing);
  });

  testWidgets('tanpa animasi, tugas langsung pindah', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tasks
      ..seed('A1')
      ..seed('B2');
    await open(tester);
    await tester.tap(box('A1'));
    await tester.pump();
    await tester.pump();
    expect(find.text('A1'), findsNothing);
    expect(find.text('Selesai (1)'), findsOneWidget);
  });

  testWidgets('hapus dari baris, lalu Urungkan', (tester) async {
    final id = tasks.seed('A1');
    tasks
      ..seed('B2')
      ..seed('C3');
    await tasks.setFocus(today(), [id]);
    await open(tester);
    Finder trash(String title) => find.descendant(
      of: find.ancestor(of: find.text(title), matching: find.byType(TaskRow)),
      matching: find.byTooltip('Hapus tugas'),
    );
    await tap(tester, trash('B2'));
    expect([for (final task in tasks.all) task.title], ['A1', 'C3']);
    expect(find.text('B2'), findsNothing);
    await tap(tester, find.text('Urungkan'));
    expect(find.text('B2'), findsOneWidget);

    // Fokus terakhir dihapus: panelnya menawarkan memilih lagi.
    await tap(tester, trash('A1'));
    expect(inFocus('Pilih fokus'), findsOneWidget);
    expect(find.text('A1'), findsNothing);
  });

  testWidgets('huruf sangat besar di HP kecil tidak meluap', (tester) async {
    final id = tasks.seed('Tulis latar belakang skripsi bab satu');
    tasks.seed('Kirim laporan', day: addDays(today(), -1));
    await tasks.setFocus(today(), [id]);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, size: const Size(320, 640));
    expect(tester.takeException(), isNull);
    await tap(tester, find.byTooltip('Pilih fokus'));
    expect(tester.takeException(), isNull);
  });
}
