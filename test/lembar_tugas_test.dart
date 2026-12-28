import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_checkbox.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

void main() {
  late FakeTasks tasks;

  setUp(() => tasks = FakeTasks());

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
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
          categoriesProvider.overrideWith(
            (ref) => Stream.value(const [
              Category(id: 'k1', defaultKey: 'study'),
              Category(id: 'k2', defaultKey: 'work'),
              Category(id: 'k3', name: 'Organisasi'),
            ]),
          ),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder chip(String label) => find.widgetWithText(RelicChip, label);
  bool selected(WidgetTester tester, String label) =>
      tester.widget<RelicChip>(chip(label)).selected;
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Tambah Cepat', () {
    final add = find.byTooltip('Tambah');
    final save = find.byType(RelicSquareButton);
    final title = find.byType(TextField);

    testWidgets('hanya judul yang wajib, dan lembar tetap terbuka', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, add);
      expect(tester.widget<RelicSquareButton>(save).onPressed, isNull);
      expect(selected(tester, 'Hari ini'), isTrue);
      expect(selected(tester, 'Tanpa tenggat'), isTrue);
      expect(selected(tester, 'Mudah'), isTrue);

      await tester.enterText(title, 'Pesan tiket');
      await tester.pump();
      await tap(tester, save);
      final task = tasks.all.single;
      expect(task.title, 'Pesan tiket');
      expect(task.plannedDate, today());
      expect(task.dueDate, isNull);
      expect(task.categoryId, isNull);
      expect(find.text('"Pesan tiket" ditambahkan.'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('"Pesan tiket" ditambahkan.')).textAlign,
        TextAlign.center,
      );
      expect(tester.widget<TextField>(title).controller!.text, isEmpty);
      expect(tester.widget<TextField>(title).focusNode!.hasFocus, isTrue);
    });

    testWidgets('pilihan dipertahankan untuk tugas berikutnya', (tester) async {
      await open(tester);
      await tap(tester, add);
      for (final label in ['Besok', 'Kerja', 'Sulit']) {
        await tap(tester, chip(label));
      }
      for (final name in ['Satu', 'Dua']) {
        await tester.enterText(title, name);
        // Tombol selesai di keyboard juga menyimpan.
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }
      expect(tasks.all, hasLength(2));
      for (final task in tasks.all) {
        expect(task.plannedDate, addDays(today(), 1));
        expect(task.categoryId, 'k2');
        expect(task.difficulty, Difficulty.hard);
      }
    });

    testWidgets('mengetuk pilihan aktif mengosongkannya', (tester) async {
      await open(tester);
      await tap(tester, add);
      await tap(tester, chip('Hari ini'));
      await tap(tester, chip('Organisasi'));
      await tap(tester, chip('Organisasi'));
      await tester.enterText(title, 'Kapan-kapan');
      await tester.pump();
      await tap(tester, save);
      expect(tasks.all.single.plannedDate, isNull);
      expect(tasks.all.single.plannedWeek, isNull);
      expect(tasks.all.single.categoryId, isNull);
    });

    testWidgets('tenggat dipilih lewat kalender', (tester) async {
      await open(tester);
      await tap(tester, add);
      await tap(tester, chip('Pilih tanggal').last);
      expect(find.text('Pilih tenggat'), findsOneWidget);
      await tap(tester, find.text('Pakai tanggal ini'));
      expect(selected(tester, 'Tanpa tenggat'), isFalse);
      await tester.enterText(title, 'Laporan');
      await tester.pump();
      await tap(tester, save);
      expect(tasks.all.single.dueDate, today());
    });

    testWidgets('dari Weekly: masuk minggu ini tanpa hari', (tester) async {
      await open(tester);
      await tap(tester, find.text('Weekly'));
      await tap(tester, add);
      expect(selected(tester, 'Hari ini'), isFalse);
      await tester.enterText(title, 'Riset');
      await tester.pump();
      await tap(tester, save);
      expect(tasks.all.single.plannedDate, isNull);
      expect(tasks.all.single.plannedWeek, mondayOf(today()));
    });
  });

  group('Detail Tugas', () {
    Finder field(String text) => find.widgetWithText(TextField, text);
    // Baris di Hari Ini juga punya tombol hapus.
    final deleteInSheet = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byTooltip('Hapus tugas'),
    );

    testWidgets('judul dan sub-tugas bisa diubah di tempatnya', (tester) async {
      final id = tasks.seed('Skripsi', subtasks: ['Cari jurnal']);
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      await tester.enterText(field('Skripsi'), 'Tulis skripsi');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tasks.all.single.title, 'Tulis skripsi');

      await tester.enterText(field('Tambah sub-tugas'), 'Tulis draf');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        [for (final s in tasks.stepsOf(id)) s.title],
        ['Cari jurnal', 'Tulis draf'],
      );
      expect(find.text('0 dari 2'), findsOneWidget);

      await tap(tester, field('Cari jurnal'));
      await tap(tester, find.byTooltip('Hapus sub-tugas'));
      expect([for (final s in tasks.stepsOf(id)) s.title], ['Tulis draf']);
    });

    testWidgets('judul kosong dikembalikan ke isi semula', (tester) async {
      tasks.seed('Skripsi');
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      await tester.enterText(field('Skripsi'), '  ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tasks.all.single.title, 'Skripsi');
      expect(field('Skripsi'), findsOneWidget);
    });

    testWidgets('ketikan tersimpan walau lembar langsung ditutup', (
      tester,
    ) async {
      final id = tasks.seed('Skripsi');
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      await tester.enterText(field('Tambah sub-tugas'), 'Tulis draf');
      await tap(tester, find.byTooltip('Tutup'));
      expect(tasks.stepsOf(id).single.title, 'Tulis draf');
      expect(find.text('Detail tugas'), findsNothing);
    });

    testWidgets('rincian diubah lewat pilihan', (tester) async {
      tasks.seed('Skripsi');
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      Future<void> choose(String row, String option) async {
        await tap(tester, find.text(row));
        await tap(tester, chip(option));
      }

      await choose('Hari dikerjakan', 'Besok');
      // Tenggat langsung membuka pemilih tanggal, yang menyorot hari ini.
      await tap(tester, find.text('Tenggat'));
      await tap(tester, find.text('Pakai tanggal ini'));
      await choose('Prioritas', 'Tinggi');
      await choose('Kesulitan', 'Sulit');
      await choose('Kategori', 'Kuliah');
      await tap(tester, find.text('Catatan'));
      await tester.enterText(
        find.byType(TextField).last,
        'Pakai format kampus',
      );
      await tap(tester, find.text('Selesai'));
      final task = tasks.all.single;
      expect(task.plannedDate, addDays(today(), 1));
      expect(task.dueDate, today());
      expect(task.priority, Priority.high);
      expect(task.difficulty, Difficulty.hard);
      expect(task.categoryId, 'k1');
      expect(task.notes, 'Pakai format kampus');
      expect(find.text('Pakai format kampus'), findsOneWidget);

      await choose('Tenggat', 'Tanpa tenggat');
      expect(tasks.all.single.dueDate, isNull);
    });

    testWidgets('semua sub-tugas selesai: menawarkan menyelesaikan tugas', (
      tester,
    ) async {
      tasks.seed('Skripsi', subtasks: ['a', 'b']);
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      Finder check(String label) =>
          find.byWidgetPredicate((w) => w is RelicCheckbox && w.label == label);
      await tap(tester, check('a'));
      expect(find.byType(AlertDialog), findsNothing);
      await tap(tester, check('b'));
      expect(find.text('Semua sub-tugas selesai'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Tandai selesai'));
      expect(tasks.all.single.isDone, isTrue);
      // Lembarnya tetap terbuka, sama seperti lewat lingkaran centang.
      expect(find.text('Detail tugas'), findsOneWidget);
    });

    testWidgets('sub-tugas bisa digeser urutannya', (tester) async {
      final id = tasks.seed('Skripsi', subtasks: ['a', 'b', 'c']);
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      final finger = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.drag_handle).first),
      );
      await tester.pump(const Duration(milliseconds: 50));
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await finger.up();
      await tester.pumpAndSettle();
      expect([for (final s in tasks.stepsOf(id)) s.title], ['b', 'a', 'c']);
    });

    testWidgets('Simpan menyimpan ketikan terakhir lalu menutup lembar', (
      tester,
    ) async {
      tasks.seed('Skripsi');
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      await tester.enterText(field('Skripsi'), 'Tulis skripsi');
      await tap(tester, find.text('Simpan'));
      expect(tasks.all.single.title, 'Tulis skripsi');
      expect(tasks.all.single.isDone, isFalse);
      expect(find.text('Detail tugas'), findsNothing);
    });

    testWidgets('hapus, lalu Urungkan', (tester) async {
      tasks.seed('Skripsi', subtasks: ['Cari jurnal']);
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      await tester.tap(deleteInSheet);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      // Isinya tidak mendadak kosong selama lembar menutup.
      expect(tasks.all, isEmpty);
      expect(find.text('Detail tugas'), findsOneWidget);
      expect(find.text('Cari jurnal'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tasks.all, isEmpty);
      expect(find.text('Detail tugas'), findsNothing);
      await tap(tester, find.text('Urungkan'));
      expect(tasks.all.single.title, 'Skripsi');
    });

    testWidgets('pesan Urungkan hilang sendiri setelah 5 detik', (
      tester,
    ) async {
      tasks.seed('Skripsi');
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      await tap(tester, deleteInSheet);
      await tester.pump(const Duration(seconds: 4));
      expect(find.text('Urungkan'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Urungkan'), findsNothing);
    });

    testWidgets('dihapus di perangkat lain: lembar dan pilihannya tertutup', (
      tester,
    ) async {
      final id = tasks.seed('Skripsi');
      await open(tester);
      await tap(tester, find.text('Skripsi'));
      await tap(tester, find.text('Prioritas'));
      expect(chip('Tinggi'), findsOneWidget);
      await tasks.delete(id);
      await tester.pumpAndSettle();
      expect(chip('Tinggi'), findsNothing);
      expect(find.text('Detail tugas'), findsNothing);
      expect(find.text('Hari Ini'), findsWidgets);
    });
  });

  testWidgets('huruf sangat besar di HP kecil tidak meluap', (tester) async {
    tasks.seed('Tulis latar belakang skripsi', subtasks: ['Cari lima jurnal']);
    await open(tester);
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Tambah'));
    expect(tester.takeException(), isNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('Tulis latar'), 100);
    await tap(tester, find.textContaining('Tulis latar'));
    expect(tester.takeException(), isNull);
  });
}
