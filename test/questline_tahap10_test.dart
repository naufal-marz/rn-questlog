import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/widgets/svg_path.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/questline/quest_medallion.dart';
import 'package:rn_questlog/features/questline/quest_star.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_icons.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_questlines.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

/// Tahap 10.3: ikon questline, Buat Questline langkah terakhir, daftar
/// questline di komputer, dan Detail Questline.
void main() {
  late FakeTasks tasks;
  late FakeQuestlines questlines;

  setUp(() {
    tasks = FakeTasks();
    questlines = FakeQuestlines(tasks);
  });

  Future<void> open(WidgetTester tester, {bool wide = false}) async {
    if (wide) {
      debugPhoneDesign = false;
      addTearDown(() => debugPhoneDesign = null);
    }
    tester.view.physicalSize = wide
        ? const Size(1280, 900)
        : const Size(390, 1600);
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
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await Scrollable.ensureVisible(
      tester.element(finder.first),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> openQuestlines(WidgetTester tester, {bool wide = false}) async {
    await open(tester, wide: wide);
    await tap(tester, find.text('Weekly').last);
    await tap(tester, find.text('Questline'));
  }

  Future<String> seed({QuestShape shape = QuestShape.staged, String? icon}) =>
      questlines.create(
        QuestlineDraft()
          ..name = 'Skripsi'
          ..goal = 'Lulus sidang'
          ..shape = shape
          ..icon = icon
          ..sections = [
            DraftSection('Bab 1')
              ..tasks.addAll([
                DraftTask('Judul')..dueDate = addDays(today(), 3),
                DraftTask('Jurnal'),
              ]),
            DraftSection('Sidang'),
          ],
      );

  Finder icon(String key) => find.byWidgetPredicate(
    (widget) => widget is QuestIcon && widget.name == key,
  );
  Finder badge(String key) =>
      find.descendant(of: find.byType(QuestBadge), matching: icon(key));

  testWidgets('ikon dipilih di Buat Questline dan ikut tersimpan', (
    tester,
  ) async {
    await openQuestlines(tester);
    await tap(tester, find.text('Buat Questline'));
    await tap(tester, icon('map'));
    expect(find.text('Ikon questline'), findsOneWidget);
    await tap(tester, icon('rocket'));
    await tap(tester, find.text('Pakai ikon ini'));
    expect(find.text('Ikon questline'), findsNothing);
    expect(icon('rocket'), findsOneWidget);
  });

  testWidgets('menutup lembar ikon tidak mengganti ikonnya', (tester) async {
    await openQuestlines(tester);
    await tap(tester, find.text('Buat Questline'));
    await tap(tester, icon('map'));
    await tap(tester, icon('flag'));
    await tap(tester, find.byIcon(Icons.close));
    expect(icon('flag'), findsNothing);
    expect(icon('map'), findsOneWidget);
  });

  testWidgets('kartu tugas memakai ikon, bukan nama questline', (tester) async {
    await seed(icon: 'school');
    await tasks.setPlannedDate(tasks.all.first.id, today());
    await open(tester);
    expect(badge('school'), findsOneWidget);
    expect(find.text('Skripsi'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Questline Skripsi')), findsOneWidget);
  });

  testWidgets('tanpa ikon pilihan memakai peta, juga di Belum dijadwalkan', (
    tester,
  ) async {
    await seed(shape: QuestShape.list);
    await tasks.setWeekFocus(mondayOf(today()), [tasks.all.last.id]);
    await open(tester);
    await tap(tester, find.text('Weekly').last);
    expect(badge('map'), findsOneWidget);
  });

  testWidgets('nama milestone tetap di tempatnya saat mengisi tugas', (
    tester,
  ) async {
    await openQuestlines(tester);
    await tap(tester, find.text('Buat Questline'));
    await tester.enterText(find.byType(TextField).first, 'Skripsi');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Lanjut'));
    await tap(tester, find.text('Lanjut'));
    for (final (label, name) in [
      ('Tulis milestone pertama', 'Bab 1'),
      (null, 'Bab 2'),
    ]) {
      if (label != null) await tap(tester, find.text(label));
      await tester.enterText(find.byType(TextField).last, name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }
    await tap(tester, find.text('Lanjut'));

    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Bab 1'), lessThan(top('Bab 2')));
    expect(find.text('Sedang diisi'), findsOneWidget);
    expect(find.text('Belum diisi'), findsOneWidget);

    await tap(tester, find.text('Bab 2'));
    expect(top('Bab 1'), lessThan(top('Bab 2')));
    expect(find.text('Sedang diisi'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Sedang diisi')).dy,
      greaterThan(top('Bab 1') + 20),
    );
  });

  testWidgets('daftar questline di komputer: persen dan kolom Berikutnya', (
    tester,
  ) async {
    await seed();
    await openQuestlines(tester, wide: true);
    expect(find.byType(QuestMedallion), findsOneWidget);
    expect(find.text('Berikutnya'), findsOneWidget);
    expect(find.text('Judul'), findsOneWidget);
    expect(find.text('0 dari 2 tugas selesai'), findsOneWidget);
  });

  testWidgets('bertahap hanya punya Langkah berikutnya dan bintang', (
    tester,
  ) async {
    await seed();
    await openQuestlines(tester);
    await tap(tester, find.text('Skripsi'));
    expect(find.text('LANGKAH BERIKUTNYA'), findsOneWidget);
    expect(find.text('TENGGAT TERDEKAT'), findsNothing);
    // Dua di garis perjalanan, dua di panel milestone.
    expect(find.byType(QuestStar), findsNWidgets(4));
    expect(find.text('Lulus sidang'), findsOneWidget);
    // Di bawah persen, dan di baris Bab 1.
    expect(find.text('0 dari 2 tugas'), findsNWidgets(2));
  });

  testWidgets('daftar hanya punya Tenggat terdekat dan hitungannya', (
    tester,
  ) async {
    await seed(shape: QuestShape.list);
    await tasks.setMissed(tasks.all.last.id, missed: true);
    await openQuestlines(tester);
    await tap(tester, find.text('Skripsi'));
    expect(find.text('TENGGAT TERDEKAT'), findsOneWidget);
    expect(find.text('LANGKAH BERIKUTNYA'), findsNothing);
    expect(find.byType(QuestStar), findsNothing);
    expect(find.textContaining('3 hari lagi'), findsOneWidget);
    expect(find.text('0 selesai'), findsOneWidget);
    expect(find.text('1 belum'), findsOneWidget);
    expect(find.text('1 terlewat'), findsOneWidget);
    // Yang terlewat tetap dihitung belum selesai di persennya.
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('di komputer panelnya selebar isi halaman', (tester) async {
    await seed();
    await openQuestlines(tester, wide: true);
    await tap(tester, find.text('Skripsi'));
    expect(find.text('LANGKAH BERIKUTNYA'), findsOneWidget);
    expect(find.byType(QuestStar), findsNothing);
    final step = tester.getRect(find.text('LANGKAH BERIKUTNYA'));
    final button = tester.getRect(find.text('Kirim 2 tugas ke minggu ini'));
    expect(button.left - step.left, greaterThan(500));
  });

  testWidgets('milestone kosong di komputer: lampu juga di yang sedang '
      'berjalan', (tester) async {
    await questlines.create(
      QuestlineDraft()
        ..name = 'Skripsi'
        ..shape = QuestShape.staged
        ..sections = [DraftSection('Bab 1'), DraftSection('Sidang')],
    );
    await openQuestlines(tester, wide: true);
    await tap(tester, find.text('Skripsi'));
    expect(find.text('Belum ada tugas'), findsNWidgets(2));
    final now = find.text('Tulis tugas pertamanya di bawah.');
    final later = find.text('Isi setelah bagian sebelumnya hampir selesai.');
    expect(now, findsOneWidget);
    expect(later, findsOneWidget);
    // Sama-sama berlampu, jadi teksnya sama tinggi.
    expect(tester.getTopLeft(now).dy, closeTo(tester.getTopLeft(later).dy, 9));
    expect(tester.takeException(), isNull);
  });

  testWidgets('daftar di komputer: tambah kelompok lewat menu, hitungannya di '
      'bawah garis', (tester) async {
    await seed(shape: QuestShape.list);
    await openQuestlines(tester, wide: true);
    await tap(tester, find.text('Skripsi'));
    expect(find.text('Tambah kelompok'), findsNothing);
    final medallion = tester.getRect(find.byType(QuestMedallion));
    final done = tester.getRect(find.text('0 selesai'));
    expect(done.top, greaterThan(medallion.bottom - 4));
    expect(done.overlaps(tester.getRect(find.text('Lulus sidang'))), isFalse);
    // Tidak ada lagi "x dari y" di bawah persen.
    expect(find.text('0 dari 2'), findsNWidgets(1));

    await tap(tester, find.byTooltip('Menu questline'));
    await tap(tester, find.text('Tambah kelompok'));
    await tester.enterText(find.byType(TextField).last, 'Revisi');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(questlines.all.single.sections.last.name, 'Revisi');
  });

  testWidgets('kotak ikon di komputer tetap terbuka sampai ditutup', (
    tester,
  ) async {
    await openQuestlines(tester, wide: true);
    await tap(tester, find.text('Buat Questline'));
    await tap(tester, icon('map'));
    await tester.tap(icon('flag').last);
    await tester.pumpAndSettle();
    expect(find.text('Ikon questline'), findsOneWidget);
    // Langsung dipakai: di tombol, di pilihan, dan di contohnya.
    expect(icon('flag'), findsNWidgets(3));

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Ikon questline'), findsNothing);
    await tap(tester, icon('flag'));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Ikon questline'), findsNothing);
    await tap(tester, icon('flag'));
    await tester.tapAt(const Offset(1200, 850));
    await tester.pumpAndSettle();
    expect(find.text('Ikon questline'), findsNothing);
  });

  for (final still in [false, true]) {
    testWidgets('persen ${still ? 'langsung berubah' : 'bergerak'} saat tugas '
        'dicentang', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: still);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await seed();
      await openQuestlines(tester, wide: true);
      await tap(tester, find.text('Skripsi'));
      // Tidak bergerak saat pertama dibuka.
      expect(find.text('0%'), findsOneWidget);
      await tasks.setDone(tasks.all.first.id, done: true);
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('50%'), still ? findsOneWidget : findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
    });
  }

  test('semua ikon questline terbaca dan ada di bidang 24x24', () {
    expect(questIcons, hasLength(18));
    for (final MapEntry(:key, :value) in questIcons.entries) {
      final bounds = svgPath(value).getBounds();
      expect(bounds.left, greaterThanOrEqualTo(1.5), reason: key);
      expect(bounds.top, greaterThanOrEqualTo(1.5), reason: key);
      expect(bounds.right, lessThanOrEqualTo(22.5), reason: key);
      expect(bounds.bottom, lessThanOrEqualTo(22.5), reason: key);
      expect(bounds.width, greaterThan(10), reason: key);
    }
  });
}
