import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/widgets/relic_badge.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/tugas/highlighted_task.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/navigation/side_menu.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/cari/search_result.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/hari/review_notice.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_questlines.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

/// Tampilan komputer: menu samping, panel kanan, dan tarik ke hari.
void main() {
  final monday = mondayOf(today());
  final wednesday = addDays(monday, 2);
  late FakeReviews reviews;
  late FakeTasks tasks;
  late GoRouter router;

  setUp(() {
    reviews = FakeReviews();
    tasks = FakeTasks();
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1280, 800),
    double text = 1,
    DateTime? day,
  }) async {
    debugPhoneDesign = false;
    addTearDown(() => debugPhoneDesign = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final quests = FakeQuestlines(tasks);
    await quests.create(
      QuestlineDraft()
        ..name = 'Skripsi'
        ..sections = [
          DraftSection('Bab 1')..tasks.add(DraftTask('Tulis latar belakang')),
          DraftSection('Bab 2'),
        ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            // Sudah lama daftar, supaya hasilnya sama di hari apa pun.
            FakeAuth(isSignedIn: true)..signedUpAt = DateTime(2020),
          ),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          reviewRepositoryProvider.overrideWith((ref) => reviews),
          questlineRepositoryProvider.overrideWith((ref) => quests),
          categoriesProvider.overrideWith(
            (ref) => Stream.value(const [
              Category(id: 'k1', defaultKey: 'study'),
              Category(id: 'k2', defaultKey: 'health'),
            ]),
          ),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
          currentDayProvider.overrideWith(() => _FixedDay(day ?? wednesday)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    router = GoRouter.of(tester.element(find.byType(Scaffold).last));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, String path) async {
    router.go(path);
    await tester.pumpAndSettle();
  }

  Future<void> drag(WidgetTester tester, String task, Finder target) async {
    final mouse = await tester.startGesture(
      tester.getCenter(find.text(task).last),
    );
    await mouse.moveBy(const Offset(0, -20));
    await tester.pump();
    await mouse.moveTo(tester.getCenter(target));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
  }

  Object? planned(String id) => tasks.tasks[id]!['planned_date'];

  testWidgets('menu samping memindah tab dan bisa diperkecil', (tester) async {
    await open(tester);
    expect(find.byType(NavigationBar), findsNothing);
    final wide = tester.getSize(find.byType(SideMenu).last).width;
    await tap(tester, find.byTooltip('Perkecil menu').last);
    expect(tester.getSize(find.byType(SideMenu).last).width, lessThan(wide));
    await tap(tester, find.byTooltip('Lebarkan menu').last);
    await tap(tester, find.text('Weekly').last);
    expect(find.text('Rencanakan Minggu'), findsOneWidget);
  });

  testWidgets('jendela sempit kembali ke menu bawah', (tester) async {
    await open(tester, size: const Size(800, 900));
    expect(find.byType(SideMenu), findsNothing);
  });

  testWidgets('Detail Tugas menjadi panel, halamannya tetap bisa dipakai', (
    tester,
  ) async {
    tasks
      ..seed('Laporan', day: wednesday)
      ..seed('Cuci motor', day: wednesday);
    await open(tester);
    await tap(tester, find.text('Laporan'));
    expect(find.text('Detail tugas'), findsOneWidget);
    await tap(tester, find.text('Cuci motor').first);
    expect(find.text('Detail tugas'), findsOneWidget);
    expect(find.text('Cuci motor'), findsNWidgets(2));
    await tap(tester, find.text('Simpan'));
    expect(find.text('Detail tugas'), findsNothing);
  });

  testWidgets('klik area kosong menutup panel, klik di dalamnya tidak', (
    tester,
  ) async {
    tasks.seed('Laporan', day: wednesday);
    await open(tester);
    Future<void> clickAt(Offset at) async {
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
    }

    // Kiri bawah daftar: tidak ada apa-apa di sana.
    const empty = Offset(500, 770);
    for (final (opener, title) in [
      ('Tambah tugas', 'Simpan tugas'),
      ('Laporan', 'Detail tugas'),
    ]) {
      await tap(tester, find.text(opener).first);
      expect(find.text(title), findsOneWidget);
      // Ukiran di pojok panel, bukan tombol.
      await clickAt(const Offset(1280 - 300, 180));
      expect(find.text(title), findsOneWidget);
      await clickAt(empty);
      expect(find.text(title), findsNothing);
    }
  });

  testWidgets('tugas yang ditambahkan di panel disorot sampai panel ditutup', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Tambah tugas').first);
    final button = find.widgetWithText(RelicButton, 'Simpan tugas');
    expect(tester.widget<RelicButton>(button).onPressed, isNull);
    await tester.enterText(find.byType(TextField).last, 'Beli token');
    await tester.pump();
    await tap(tester, button);
    final added = tasks.all.singleWhere((task) => task.title == 'Beli token');
    expect(highlightedTask.value, added.id);
    await tap(tester, find.byTooltip('Tutup'));
    expect(highlightedTask.value, isNull);
  });

  testWidgets('tempat sampah baru terlihat saat mouse di barisnya', (
    tester,
  ) async {
    tasks.seed('Laporan', day: wednesday);
    await open(tester);
    double shown() => tester
        .widget<Opacity>(
          find
              .ancestor(
                of: find.byTooltip('Hapus tugas'),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;
    expect(shown(), 0);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Laporan')));
    await tester.pumpAndSettle();
    expect(shown(), 1);
  });

  testWidgets(
    'panel tertutup saat halamannya berganti atau jendela dikecilkan',
    (tester) async {
      tasks.seed('Laporan', day: wednesday);
      await open(tester);
      await tap(tester, find.text('Laporan'));
      // Seperti tombol Kembali di browser.
      await tester.binding.handlePushRoute('/weekly');
      await tester.pumpAndSettle();
      expect(find.text('Rencanakan Minggu'), findsOneWidget);
      expect(find.text('Detail tugas'), findsNothing);

      await tap(tester, find.text('Laporan'));
      expect(find.text('Detail tugas'), findsOneWidget);
      tester.view.physicalSize = const Size(800, 800);
      await tester.pumpAndSettle();
      expect(find.text('Detail tugas'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('menarik tugas ke hari lain, dan mengeluarkannya lagi', (
    tester,
  ) async {
    final report = tasks.seed('Laporan', day: wednesday);
    tasks.seed('Rapat', day: addDays(wednesday, 1));
    await open(tester);
    await tap(tester, find.text('Weekly').last);

    await drag(tester, 'Laporan', find.text('Rapat'));
    expect(planned(report), addDays(wednesday, 1).toIso8601String());

    // Hari yang sudah lewat tidak menerima tugas.
    await drag(tester, 'Laporan', find.text('${monday.day}').first);
    expect(planned(report), addDays(wednesday, 1).toIso8601String());

    await drag(tester, 'Laporan', find.text('Belum dijadwalkan'));
    expect(planned(report), isNull);
  });

  testWidgets('hari yang ramai dipotong dan bisa dibuka', (tester) async {
    for (var i = 1; i <= 9; i++) {
      tasks.seed('Tugas $i', day: wednesday);
    }
    await open(tester);
    await tap(tester, find.text('Weekly').last);
    expect(find.text('Tugas 7'), findsNothing);
    await tap(tester, find.text('3 tugas lagi'));
    expect(find.text('Tugas 9'), findsOneWidget);
  });

  testWidgets('Sebar ke hari bisa ditarik atau diklik', (tester) async {
    final report = tasks.seed('Laporan', day: wednesday);
    await open(tester);
    await show(tester, '/rencana-minggu/${toIsoDate(monday)}');
    await tap(tester, find.text('Laporan'));
    await tap(tester, find.text('Lanjut'));
    await drag(tester, 'Laporan', find.text('${addDays(monday, 4).day}'));
    await tap(tester, find.text('Laporan'));
    await tap(tester, find.text('${addDays(monday, 5).day}'));
    await tap(tester, find.text('Simpan rencana'));
    expect(planned(report), addDays(monday, 5).toIso8601String());
  });

  testWidgets('milestone berdampingan', (tester) async {
    await open(tester);
    await show(tester, '/questline/${tasks.questlines.keys.single}');
    // Nomor di kepala kolom, sejajar di kedua milestone.
    expect(
      tester.getTopLeft(find.byType(RelicBadge).at(0)).dy,
      tester.getTopLeft(find.byType(RelicBadge).at(1)).dy,
    );
    expect(find.text('Tambah milestone'), findsNothing);
    await tap(tester, find.byTooltip('Menu questline'));
    expect(find.text('Tambah milestone'), findsOneWidget);
  });

  testWidgets('semua filter Cari terlihat di kanan', (tester) async {
    tasks
      ..seed('Revisi bab 1')
      ..seed('Cuci motor');
    await tasks.setCategory('t0', 'k1');
    await open(tester);
    await show(tester, '/cari');
    await tap(tester, find.text('Kuliah'));
    expect(find.byType(SearchResultCard), findsOneWidget);
    await tap(tester, find.text('Hapus filter'));
    expect(find.byType(SearchResultCard), findsNothing);
  });

  testWidgets('ajakan review: digeser dengan mouse, dan halaman hari Senin', (
    tester,
  ) async {
    for (final size in const [Size(1000, 640), Size(1600, 900)]) {
      for (final text in [1.0, 1.6]) {
        await open(tester, day: addDays(monday, 6), size: size, text: text);
        await show(tester, '/hari-ini');
        final notice = find.byType(ReviewNotice);
        expect(notice, findsOneWidget);
        final width = tester.getSize(notice).width;
        await tester.drag(
          notice,
          Offset(-0.7 * width, 0),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(notice, findsNothing);
        await tester.pumpWidget(const SizedBox());

        await open(tester, day: monday, size: size, text: text);
        await show(tester, '/rencana-hari');
        expect(find.text('Minggu baru dimulai!'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('semua layar muat, juga dengan huruf besar', (tester) async {
    for (var i = 0; i < 8; i++) {
      tasks.seed(
        'Tugas dengan nama yang cukup panjang untuk dua baris $i',
        day: addDays(monday, i % 7),
      );
    }
    for (final text in [1.0, 1.6]) {
      await open(tester, size: const Size(1000, 640), text: text);
      for (final path in [
        '/hari-ini',
        '/weekly',
        '/karakter',
        '/cari',
        '/kategori',
        '/papan-quest',
        '/paket-persiapan',
        '/rencana-hari',
        '/rencana-minggu/${toIsoDate(monday)}',
        '/review-minggu/${toIsoDate(monday)}',
        '/buat-questline',
        '/questline/${tasks.questlines.keys.first}',
      ]) {
        await show(tester, path);
        final error = tester.takeException();
        if (error is FlutterError) debugPrint(error.toStringDeep());
        expect(error, isNull, reason: '$path $text');
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
