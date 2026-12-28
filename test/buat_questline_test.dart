import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_checkbox.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_questlines.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

void main() {
  late FakeTasks tasks;
  late FakeQuestlines questlines;

  setUp(() {
    tasks = FakeTasks();
    questlines = FakeQuestlines(tasks);
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 1600),
    Locale locale = const Locale('id'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuth(isSignedIn: true)),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          questlineRepositoryProvider.overrideWith((ref) => questlines),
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
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questline'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      // Masih di bawah layar, jadi belum dibuat.
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
    }
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Finder footer(String label) => find.widgetWithText(RelicButton, label);

  bool canPress(WidgetTester tester, String label) =>
      tester.widget<RelicButton>(footer(label)).onPressed != null;

  Finder box(String title) => find.byWidgetPredicate(
    (widget) => widget is RelicCheckbox && widget.label == title,
  );

  /// Skripsi: Bab 1 berisi dua tugas, Sidang masih kosong.
  Future<String> seed({QuestShape shape = QuestShape.staged}) =>
      questlines.create(
        QuestlineDraft()
          ..name = 'Skripsi'
          ..shape = shape
          ..sections = [
            DraftSection('Bab 1')
              ..tasks.addAll([DraftTask('Judul'), DraftTask('Jurnal')]),
            DraftSection('Sidang'),
          ],
      );

  testWidgets('membuat questline bertahap sampai halaman detailnya', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Punya pekerjaan besar?'), findsOneWidget);
    await tap(tester, find.text('Buat Questline'));

    expect(canPress(tester, 'Lanjut'), isFalse);
    await tester.enterText(find.byType(TextField).first, 'Skripsi');
    await tester.enterText(find.byType(TextField).last, 'Lulus sidang');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Kuliah'));
    await tap(tester, footer('Lanjut'));

    // Memilih tanggal mewajibkan tanggalnya diisi.
    await tap(tester, find.text('Pilih tanggal'));
    expect(canPress(tester, 'Lanjut'), isFalse);
    await tap(tester, find.byTooltip('Bulan berikutnya'));
    await tap(tester, find.text('15'));
    expect(canPress(tester, 'Lanjut'), isTrue);
    await tap(tester, footer('Lanjut'));

    expect(canPress(tester, 'Lanjut'), isFalse);
    await tap(tester, find.text('Tulis milestone pertama'));
    await tester.enterText(find.byType(TextField).last, 'Bab 1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(canPress(tester, 'Lanjut'), isFalse);
    // Yang masih diketik ikut dihitung dan ikut tersimpan.
    await tester.enterText(find.byType(TextField).last, 'Bab 2');
    await tester.pumpAndSettle();
    expect(canPress(tester, 'Lanjut'), isTrue);
    await tap(tester, footer('Lanjut'));

    await tap(tester, find.text('Tambah tugas'));
    await tester.enterText(find.byType(TextField).last, 'Cari jurnal');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(RelicChip, 'Mudah'));
    await tap(tester, find.text('Sulit'));
    await tap(tester, find.text('Tulis tugas berikutnya'));
    await tester.enterText(find.byType(TextField).last, 'Tulis latar');
    await tap(tester, footer('Buat questline'));

    final questline = questlines.all.single;
    expect(questline.name, 'Skripsi');
    expect(questline.goal, 'Lulus sidang');
    expect(questline.categoryId, 'k1');
    expect(questline.dueDate!.day, 15);
    expect([for (final s in questline.sections) s.name], ['Bab 1', 'Bab 2']);
    expect(
      [for (final task in tasks.all) (task.title, task.difficulty)],
      [('Cari jurnal', Difficulty.hard), ('Tulis latar', Difficulty.easy)],
    );
    // Halaman detailnya langsung terbuka, dan Kembali menuju Weekly.
    expect(find.text('LANGKAH BERIKUTNYA'), findsOneWidget);
    await tap(tester, find.byTooltip('Kembali'));
    expect(find.text('0 dari 2 tugas'), findsOneWidget);
  });

  testWidgets('Batal bertanya dulu kalau sudah ada isinya', (tester) async {
    await open(tester);
    await tap(tester, find.text('Buat Questline'));
    await tap(tester, find.text('Batal'));
    expect(find.text('Punya pekerjaan besar?'), findsOneWidget);

    await tap(tester, find.text('Buat Questline'));
    await tester.enterText(find.byType(TextField).first, 'Skripsi');
    await tap(tester, find.text('Batal'));
    await tap(tester, find.text('Lanjut mengisi'));
    expect(find.text('Skripsi'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Buang'));
    expect(find.text('Punya pekerjaan besar?'), findsOneWidget);
    expect(questlines.all, isEmpty);
  });

  testWidgets('dari langkah berikutnya sampai questline tuntas', (
    tester,
  ) async {
    await seed();
    await open(tester);
    expect(find.textContaining('Judul'), findsOneWidget);
    await tap(tester, find.text('Skripsi'));

    await tap(tester, find.text('Kirim 2 tugas ke minggu ini'));
    expect([
      for (final task in tasks.all) task.plannedWeek,
    ], everyElement(mondayOf(today())));
    expect(find.textContaining('Kirim'), findsNothing);

    await tap(tester, box('Judul'));
    await tap(tester, box('Jurnal'));
    expect(find.text('Bab 1 selesai!'), findsOneWidget);
    expect(find.text('Sekarang isi tugas untuk Sidang.'), findsOneWidget);

    // Tugas baru langsung masuk ke milestone yang diajak.
    await tap(tester, footer('Tambah tugas'));
    await tester.enterText(find.byType(TextField).last, 'Latihan');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    final added = tasks.all.last;
    expect(added.sectionId, questlines.all.single.sections.last.id);
    expect(added.plannedDate, isNull);

    await tap(tester, box('Latihan'));
    expect(find.text('Semua tugas selesai'), findsOneWidget);
    await tap(tester, footer('Tandai selesai'));
    expect(questlines.all.single.isDone, isTrue);
    await tap(tester, find.byTooltip('Kembali'));
    await tap(tester, find.text('Selesai (1)'));
    expect(find.text('Skripsi'), findsOneWidget);
  });

  testWidgets('menghapus kelompok selalu memperingatkan isinya', (
    tester,
  ) async {
    await seed(shape: QuestShape.list);
    await open(tester);
    await tap(tester, find.text('Skripsi'));
    await tap(tester, find.byTooltip('Menu Bab 1'));
    await tap(tester, find.text('Hapus'));
    expect(find.text('beserta 2 tugas di dalamnya?'), findsOneWidget);
    await tap(tester, find.text('Batal'));
    expect(tasks.all, hasLength(2));

    await tap(tester, find.byTooltip('Menu Bab 1'));
    await tap(tester, find.text('Hapus'));
    await tap(tester, find.text('Hapus 2 tugas'));
    expect(tasks.all, isEmpty);
    expect(questlines.all.single.sections.single.name, 'Sidang');

    await tap(tester, find.byTooltip('Menu questline'));
    await tap(tester, find.text('Hapus questline'));
    await tap(tester, footer('Hapus'));
    expect(questlines.all, isEmpty);
    expect(find.text('Punya pekerjaan besar?'), findsOneWidget);
  });

  testWidgets('nama questline dan urutan milestone bisa diubah', (
    tester,
  ) async {
    await seed();
    await open(tester);
    await tap(tester, find.text('Skripsi'));
    await tap(tester, find.byTooltip('Menu questline'));
    await tap(tester, find.text('Ubah questline'));
    await tester.enterText(find.byType(TextField).first, 'Tugas Akhir');
    await tap(tester, find.text('Simpan perubahan'));
    expect(questlines.all.single.name, 'Tugas Akhir');

    await tap(tester, find.byTooltip('Menu Sidang'));
    await tap(tester, find.text('Pindah ke atas'));
    expect(questlines.all.single.sections.first.name, 'Sidang');

    // Menambah milestone lewat menu titik tiga.
    expect(find.text('Tambah milestone'), findsNothing);
    await tap(tester, find.byTooltip('Menu questline'));
    await tap(tester, find.text('Tambah milestone'));
    await tester.enterText(find.byType(TextField).last, 'Revisi');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(questlines.all.single.sections.last.name, 'Revisi');
  });

  testWidgets('questline menjadi fokus minggu dan tugasnya disebar', (
    tester,
  ) async {
    final id = await seed();
    await open(tester);
    await tap(tester, find.text('Minggu'));
    await tap(tester, find.text('Rencanakan Minggu'));
    await tap(tester, find.text('Skripsi: Bab 1'));
    await tap(tester, footer('Lanjut'));
    expect(tasks.questlines[id]!['focus_week'], isNotNull);
    // Tugas questline yang tidak dicentang tidak ikut disebar ke hari.
    expect(find.text('Judul'), findsNothing);
    await tap(tester, footer('Simpan rencana'));
    expect(find.text('0 dari 2 tugas'), findsOneWidget);
    // Yang tidak dicentang tetap menunggu di questline-nya.
    expect(find.text('Judul'), findsNothing);
  });

  testWidgets('tugas biasa dimasukkan ke questline lewat Detail Tugas', (
    tester,
  ) async {
    await seed();
    tasks.seed('Revisi');
    await open(tester);
    await tester.tap(find.text('Hari Ini').last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Revisi'));
    await tap(tester, find.text('Tanpa questline'));
    await tap(tester, find.widgetWithText(RelicChip, 'Skripsi'));
    await tap(tester, find.widgetWithText(RelicChip, 'Sidang'));
    expect(find.text('Skripsi · Sidang'), findsOneWidget);
    expect(tasks.all.last.questlineName, 'Skripsi');
  });

  for (final locale in const [Locale('id'), Locale('en')]) {
    testWidgets('huruf sangat besar di HP kecil tidak meluap ($locale)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final id = locale.languageCode == 'id';
      String t(String indonesian, String english) => id ? indonesian : english;

      final staged = await seed();
      final list = await seed(shape: QuestShape.list);
      tasks.questlines[list]!['name'] = 'Ujian Akhir Semester Lima Panjang';
      await open(tester, size: const Size(360, 740), locale: locale);
      await tap(tester, find.text('Skripsi'));
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip(t('Kembali', 'Back')));
      await tap(tester, find.textContaining('Ujian'));
      await tester.drag(
        find.byType(CustomScrollView).last,
        const Offset(0, -900),
      );
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip(t('Kembali', 'Back')));

      await tap(tester, find.text(t('Buat Questline', 'New Questline')));
      await tester.enterText(find.byType(TextField).first, 'Skripsi');
      await tester.pumpAndSettle();
      await tap(tester, footer(t('Lanjut', 'Next')));
      await tap(tester, find.text(t('Pilih tanggal', 'Pick a date')));
      await tap(tester, find.byTooltip(t('Bulan berikutnya', 'Next month')));
      await tap(tester, find.text('15'));
      await tap(tester, footer(t('Lanjut', 'Next')));
      await tap(
        tester,
        find.text(t('Tulis milestone pertama', 'Write the first milestone')),
      );
      for (final name in ['Bab 1', 'Bab 2']) {
        await tester.enterText(find.byType(TextField).last, name);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }
      await tap(tester, footer(t('Lanjut', 'Next')));
      await tap(tester, footer(t('Buat questline', 'Create questline')));
      expect(questlines.all, hasLength(3));
      expect(staged, isNotEmpty);
    });
  }
}
