import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_header.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/minggu/week_focus_panel.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

void main() {
  /// Rabu minggu ini, supaya hasilnya sama di hari apa pun tesnya jalan.
  final monday = mondayOf(today());
  final wednesday = addDays(monday, 2);
  late FakeReviews reviews;
  late FakeTasks tasks;
  late DevicePreferences preferences;
  late DateTime signedUp;

  setUp(() {
    reviews = FakeReviews();
    tasks = FakeTasks();
    preferences = DevicePreferences();
    signedUp = DateTime(2020);
  });

  Future<void> open(
    WidgetTester tester, {
    DateTime? day,
    Size size = const Size(390, 1400),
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
          authRepositoryProvider.overrideWithValue(
            FakeAuth(isSignedIn: true)..signedUpAt = signedUp,
          ),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          reviewRepositoryProvider.overrideWith((ref) => reviews),
          categoriesProvider.overrideWith((ref) => Stream.value(const [])),
          devicePreferencesProvider.overrideWithValue(preferences),
          currentDayProvider.overrideWith(() => _FixedDay(day ?? wednesday)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      // Masih jauh di bawah layar, jadi belum dibuat.
      await tester.scrollUntilVisible(
        finder,
        100,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    // Ke tengah layar, supaya tidak tertutup header atau tombol bawah.
    await Scrollable.ensureVisible(finder.evaluate().first, alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Task find_(String title) => tasks.all.firstWhere((t) => t.title == title);
  bool isPrimary(WidgetTester tester, String label) => tester
      .widget<RelicButton>(find.widgetWithText(RelicButton, label))
      .primary;

  testWidgets('daftar hari: ringkasan, buka di tempat, dan ke Hari Ini', (
    tester,
  ) async {
    tasks
      ..seed('Tugas senin', day: monday)
      ..seed('Tugas rabu', day: wednesday)
      ..seed('J1', day: addDays(monday, 4))
      ..seed('J2', day: addDays(monday, 4))
      ..seed('J3', day: addDays(monday, 4));
    await open(tester);
    expect(find.text('1 belum'), findsOneWidget);
    expect(find.text('J1, dan 2 lainnya'), findsOneWidget);
    expect(find.text('Belum ada tugas'), findsNWidgets(3));

    await tap(tester, find.text('J1, dan 2 lainnya'));
    expect(find.text('J2'), findsOneWidget);
    await tap(tester, find.text('J1, dan 2 lainnya'));
    expect(find.text('J2'), findsNothing);

    // Rabu berisi dua: tugasnya sendiri dan Senin yang terlambat.
    await tap(tester, find.text('Tugas senin, Tugas rabu'));
    expect(find.text('TERLAMBAT'), findsOneWidget);
  });

  testWidgets('geser harinya untuk pindah minggu, lalu kembali', (
    tester,
  ) async {
    tasks.seed('Presentasi', day: addDays(monday, 9));
    await open(tester);
    expect(find.text('Presentasi'), findsNothing);
    expect(find.text('Review minggu lalu'), findsOneWidget);

    await tester.fling(find.text('Sel').first, const Offset(-250, 0), 900);
    await tester.pumpAndSettle();
    expect(find.text('FOKUS MINGGU DEPAN'), findsOneWidget);
    expect(find.text('Presentasi'), findsOneWidget);
    // Minggu yang belum dijalani belum bisa direview.
    expect(find.textContaining('Review'), findsNothing);

    // Tombol + mencatat untuk minggu yang sedang dilihat.
    await tap(tester, find.byTooltip('Tambah'));
    await tester.enterText(find.byType(TextField), 'Baru');
    await tester.pump();
    await tap(tester, find.byType(RelicSquareButton));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find_('Baru').plannedWeek, addDays(monday, 7));

    await tap(tester, find.text('Ke minggu ini'));
    expect(find.text('FOKUS MINGGU INI'), findsOneWidget);
  });

  testWidgets('pilihan Questline diingat di perangkat', (tester) async {
    await open(tester);
    await tap(tester, find.text('Questline'));
    expect(find.text('Rencanakan Minggu'), findsNothing);
    await open(tester);
    expect(find.text('Rencanakan Minggu'), findsNothing);
    await tap(tester, find.text('Minggu'));
    expect(find.text('Rencanakan Minggu'), findsOneWidget);
  });

  testWidgets('merencanakan minggu, dari sisa minggu lalu sampai harinya', (
    tester,
  ) async {
    tasks
      ..seed('Lama A', day: addDays(monday, -3))
      ..seed('Lama B', day: addDays(monday, -2))
      ..seed('Lama C', day: addDays(monday, -2))
      ..seed('Rapat', day: addDays(monday, 3));
    await open(tester);
    await tap(tester, find.text('Rencanakan Minggu'));
    expect(find.text('Bereskan sisa minggu lalu'), findsOneWidget);
    await tap(tester, find.widgetWithText(RelicChip, 'Minggu ini').at(0));
    await tap(tester, find.text('Simpan dulu').at(1));
    await tap(tester, find.text('Hapus').at(2));
    expect(tasks.all, hasLength(4)); // belum ada yang berubah
    await tap(tester, find.text('Lanjut'));
    expect(find_('Lama A').plannedWeek, monday);
    expect(find_('Lama B').plannedDate, isNull);
    expect(find_('Lama B').plannedWeek, isNull);
    expect([for (final t in tasks.all) t.title], isNot(contains('Lama C')));
    expect(find.text('1 tugas dihapus'), findsOneWidget);

    // Langkah kedua: tugas dan questline yang harus beres.
    expect(find.text('Apa yang harus beres?'), findsOneWidget);
    await tap(tester, find.text('Lama B'));
    await tap(tester, find.text('Rapat'));
    await tap(tester, find.text('Lanjut'));
    expect(find_('Lama B').focusWeek, monday);
    expect(find_('Lama B').plannedWeek, monday);

    // Langkah ketiga: hari yang sudah lewat tidak bisa dipilih.
    expect(find.text('Kapan mau dikerjakan?'), findsOneWidget);
    await tap(tester, find.text('Lama B'));
    expect(find.text('Taruh di sini'), findsNWidgets(5));
    await tap(tester, find.text('Taruh di sini').at(3)); // Sabtu
    await tap(tester, find.text('Rapat'));
    await tap(tester, find.text('Taruh di sini').first); // tanpa hari
    expect(find_('Lama B').plannedDate, isNull); // baru tersimpan nanti
    await tap(tester, find.text('Simpan rencana'));
    expect(find_('Lama B').plannedDate, addDays(monday, 5));
    expect(find_('Rapat').plannedDate, isNull);
    expect(find_('Rapat').plannedWeek, monday);
    expect(find.text('0 / 2'), findsOneWidget);
  });

  testWidgets('fokus minggu: nol sampai lima', (tester) async {
    for (var i = 1; i <= 6; i++) {
      tasks.seed('F$i', day: addDays(monday, 4));
    }
    Iterable<Task> focus() => tasks.all.where((t) => t.focusWeek == monday);
    await open(tester);
    expect(find.text('Belum ada fokus'), findsOneWidget);

    await tap(tester, find.text('Rencanakan Minggu'));
    for (var i = 1; i <= 6; i++) {
      await tap(tester, find.text('F$i'));
    }
    expect(find.text('Pilih sampai 5 fokus. 5 sudah dipilih.'), findsOneWidget);
    await tap(tester, find.text('Lanjut'));
    expect({for (final t in focus()) t.title}, {'F1', 'F2', 'F3', 'F4', 'F5'});
    await tap(tester, find.text('Simpan rencana'));
    expect(find.text('0 / 5'), findsOneWidget);

    // Boleh dilepas semua.
    await tap(tester, find.text('Rencanakan Minggu'));
    for (var i = 1; i <= 5; i++) {
      await tap(tester, find.text('F$i'));
    }
    await tap(tester, find.text('Lanjut'));
    expect(focus(), isEmpty);
    await tap(tester, find.text('Simpan rencana'));
    expect(find.text('Belum ada fokus'), findsOneWidget);
  });

  testWidgets('komputer: lima fokus dalam dua baris', (tester) async {
    debugPhoneDesign = false;
    addTearDown(() => debugPhoneDesign = null);
    final ids = [
      for (var i = 1; i <= 5; i++)
        tasks.seed('Fokus nomor $i yang judulnya cukup panjang'),
    ];
    await tasks.setWeekFocus(monday, ids);
    for (final width in [1000.0, 1440.0]) {
      await open(tester, size: Size(width, 900));
      expect(tester.takeException(), isNull);
      final at = [
        for (var i = 1; i <= 5; i++)
          tester.getTopLeft(
            find
                .descendant(
                  of: find.byType(WeekFocusPanel),
                  matching: find.textContaining('nomor $i'),
                )
                .first,
          ),
      ];
      expect(at[2].dy, at[0].dy);
      expect(at[3].dy, greaterThan(at[0].dy + 20));
      // Kolomnya sejajar.
      expect((at[3].dx, at[4].dx), (at[0].dx, at[1].dx));
    }
  });

  testWidgets('tanpa sisa, langsung ke pilih fokus; Kembali keluar', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Rencanakan Minggu'));
    expect(find.text('Apa yang harus beres?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('FOKUS MINGGU INI'), findsOneWidget);
  });

  testWidgets('hapus sisa minggu lalu bisa diurungkan', (tester) async {
    tasks
      ..seed('Lama A', day: addDays(monday, -3))
      ..seed('Lama B', day: addDays(monday, -3));
    await open(tester);
    await tap(tester, find.text('Rencanakan Minggu'));
    await tap(tester, find.text('Hapus').at(0));
    await tap(tester, find.text('Hapus').at(1));
    await tap(tester, find.text('Lanjut'));
    expect(tasks.all, isEmpty);
    await tap(tester, find.text('Urungkan'));
    expect(tasks.all, hasLength(2));
  });

  testWidgets('review hari Minggu, lalu langsung merencanakan minggu depan', (
    tester,
  ) async {
    final sunday = addDays(monday, 6);
    final done = tasks.seed('Beres', day: wednesday);
    await tasks.setDone(done, done: true);
    tasks.tasks[done]!['completed_at'] = wednesday.toIso8601String();
    await tasks.setWeekFocus(monday, [done]);
    tasks
      ..seed('Tertunda', day: addDays(monday, 4))
      ..seed('Nanti malam', day: sunday);
    await open(tester, day: sunday);
    await tap(tester, find.text('Review'));
    expect(find.text('Ini yang sudah kamu bereskan'), findsOneWidget);
    expect(find.text('1 dari 1 beres'), findsOneWidget);
    expect(find.textContaining('sampai malam ini'), findsOneWidget);
    await tap(tester, find.text('Lanjut'));
    // Tugas hari ini masih bisa dikerjakan, jadi belum ditanyakan.
    expect(find.text('Nanti malam'), findsNothing);
    await tap(tester, find.widgetWithText(RelicChip, 'Minggu depan'));
    expect(reviews.reviewed, isEmpty);
    await tap(tester, find.text('Lanjut'));
    expect(find.text('Review selesai'), findsOneWidget);
    expect(reviews.reviewed.keys, [monday]);
    expect(find_('Tertunda').plannedWeek, addDays(monday, 7));

    await tap(tester, find.text('Rencanakan minggu depan'));
    expect(find.text('Apa yang harus beres?'), findsOneWidget);
    expect(find.text('Tertunda'), findsOneWidget);
    await tap(tester, find.text('Lewati'));
    expect(find.text('FOKUS MINGGU INI'), findsOneWidget);

    // Dibuka lagi: hanya ringkasannya, dengan angka terbaru.
    final late_ = tasks.all.firstWhere((t) => t.title == 'Nanti malam').id;
    await tasks.setDone(late_, done: true);
    tasks.tasks[late_]!['completed_at'] = addDays(
      monday,
      6,
    ).add(const Duration(hours: 20)).toIso8601String();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Review'));
    expect(find.text('Lanjut'), findsNothing);
    expect(find.text('2'), findsWidgets);
    await tap(tester, find.text('Selesai'));
    expect(find.text('FOKUS MINGGU INI'), findsOneWidget);
  });

  testWidgets('di hari kerja, Review minggu lalu tetap bisa dibuka', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Review minggu lalu'));
    expect(find.textContaining('sampai malam ini'), findsNothing);
    expect(find.textContaining('di minggu itu'), findsOneWidget);
    // Tanpa yang tertunda, langkah kedua dilewati.
    await tap(tester, find.text('Lanjut'));
    expect(find.text('Review selesai'), findsOneWidget);
    expect(reviews.reviewed.keys, [addDays(monday, -7)]);
    await tap(tester, find.text('Selesai'));
    expect(find.text('FOKUS MINGGU INI'), findsOneWidget);

    await tap(tester, find.text('Review minggu lalu'));
    expect(find.text('Lanjut'), findsNothing);
    expect(find.text('Selesai'), findsOneWidget);
  });

  testWidgets('HP: tulisan kedua tombol satu baris, headernya mengecil', (
    tester,
  ) async {
    debugPhoneDesign = true;
    addTearDown(() => debugPhoneDesign = null);
    for (var i = 0; i < 7; i++) {
      tasks.seed('Tugas $i', day: addDays(monday, i));
    }
    for (final (width, locale) in [
      (390.0, 'en'),
      (320.0, 'en'),
      (390.0, 'id'),
    ]) {
      for (final day in [wednesday, addDays(monday, 6)]) {
        await open(
          tester,
          day: day,
          size: Size(width, 700),
          locale: Locale(locale),
        );
        for (final button in tester.widgetList<RelicButton>(
          find.byType(RelicButton),
        )) {
          final text = find.descendant(
            of: find.byWidget(button),
            matching: find.text(button.label),
          );
          final lines = tester
              .renderObject<RenderParagraph>(
                find.descendant(of: text, matching: find.byType(RichText)),
              )
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: button.label.length),
              )
              .map((box) => box.top)
              .toSet();
          expect(lines, hasLength(1), reason: '${button.label} $width');
        }
      }
    }
    double height() => tester.getSize(find.byType(RelicHeader).last).height;
    final full = height();
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(full - height(), 30);
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(height(), full);
  });

  testWidgets('tombol yang ditonjolkan mengikuti hari', (tester) async {
    for (final day in [monday, wednesday, addDays(monday, 5)]) {
      await open(tester, day: day);
      expect(isPrimary(tester, 'Rencanakan Minggu'), isTrue);
      expect(isPrimary(tester, 'Review minggu lalu'), isFalse);
    }
    await open(tester, day: addDays(monday, 6));
    expect(isPrimary(tester, 'Rencanakan Minggu'), isFalse);
    expect(isPrimary(tester, 'Review'), isTrue);
  });

  testWidgets('akun baru: Review redup sampai hari Minggu pertama', (
    tester,
  ) async {
    signedUp = monday;
    await open(tester);
    final button = find.widgetWithText(RelicButton, 'Review minggu lalu');
    expect(tester.widget<RelicButton>(button).onPressed, isNull);
    expect(find.textContaining('Review pertamamu hari Minggu'), findsOneWidget);

    await open(tester, day: addDays(monday, 6));
    expect(
      tester
          .widget<RelicButton>(find.widgetWithText(RelicButton, 'Review'))
          .onPressed,
      isNotNull,
    );
    expect(find.textContaining('Review pertamamu'), findsNothing);

    // Daftar di hari Minggu: baru minggu depannya, juga hari Senin besoknya.
    signedUp = addDays(monday, 6);
    await open(tester, day: signedUp);
    expect(find.textContaining('Review pertamamu'), findsOneWidget);
    await open(tester, day: addDays(monday, 7));
    expect(find.textContaining('Review pertamamu'), findsOneWidget);
  });

  /// Tekan, tahan, lalu seret ke [target].
  Future<void> holdAndDrag(
    WidgetTester tester,
    String task,
    Finder Function() target,
  ) async {
    final finger = await tester.startGesture(
      tester.getCenter(find.text(task).last),
    );
    await tester.pump(const Duration(milliseconds: 600));
    await finger.moveBy(const Offset(0, -20));
    // "Belum dijadwalkan" baru muncul setelah penyeretan mulai.
    await tester.pumpAndSettle();
    await finger.moveTo(tester.getCenter(target()));
    await tester.pump();
    await finger.up();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'di HP, tugas diseret ke hari lain dan dikeluarkan dari harinya',
    (tester) async {
      final vibrations = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') vibrations.add(null);
          return null;
        },
      );
      final id = tasks.seed('Laporan', day: addDays(monday, 4));
      Object? planned() => tasks.tasks[id]!['planned_date'];
      await open(tester);
      await tap(tester, find.text('Laporan'));

      await holdAndDrag(
        tester,
        'Laporan',
        () => find.text('Belum ada tugas').last,
      );
      expect(vibrations, hasLength(1));
      expect(planned(), addDays(monday, 6).toIso8601String());

      // Hari yang sudah lewat tidak menerima tugas.
      await tap(tester, find.text('Laporan'));
      await holdAndDrag(
        tester,
        'Laporan',
        () => find.textContaining('${monday.day}').first,
      );
      expect(planned(), addDays(monday, 6).toIso8601String());

      await holdAndDrag(
        tester,
        'Laporan',
        () => find.textContaining('Lepaskan di sini'),
      );
      expect(planned(), isNull);
      expect(tasks.tasks[id]!['planned_week'], monday.toIso8601String());
      // Dari "Belum dijadwalkan" kembali ke satu hari.
      await holdAndDrag(
        tester,
        'Laporan',
        () => find.text('Belum ada tugas').first,
      );
      expect(planned(), isNotNull);
    },
  );

  testWidgets('tugas hari ini bisa dibuka di Weekly untuk diseret', (
    tester,
  ) async {
    final id = tasks.seed('Laporan', day: wednesday);
    await open(tester);
    await tester.tap(find.byTooltip('Tampilkan tugas hari ini'));
    await tester.pumpAndSettle();
    await holdAndDrag(
      tester,
      'Laporan',
      () => find.text('Belum ada tugas').last,
    );
    expect(
      tasks.tasks[id]!['planned_date'],
      isNot(wednesday.toIso8601String()),
    );
  });

  for (final locale in [const Locale('id'), const Locale('en')]) {
    testWidgets('huruf sangat besar di HP kecil tidak meluap: $locale', (
      tester,
    ) async {
      final focus = tasks.seed('Tulis latar belakang skripsi bab satu');
      await tasks.setWeekFocus(monday, [focus]);
      tasks
        ..seed('Kirim laporan mingguan', day: addDays(monday, -3))
        ..seed('Presentasi untuk klien besar', day: addDays(monday, 4));
      await tasks.add('Servis laptop di toko dekat kampus sebelum liburan');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, size: const Size(320, 640), locale: locale);
      final id = locale.languageCode == 'id';
      expect(tester.takeException(), isNull);
      await tap(tester, find.text(id ? 'Rencanakan Minggu' : 'Plan the Week'));
      expect(tester.takeException(), isNull);
      final next = find.text(id ? 'Lanjut' : 'Next');
      await tap(tester, next);
      expect(tester.takeException(), isNull);
      await tap(tester, next);
      expect(tester.takeException(), isNull);
      await tap(tester, find.textContaining('Servis laptop'));
      expect(
        find.text(id ? 'Taruh di sini' : 'Put here', skipOffstage: false),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
      await tap(tester, find.text(id ? 'Lewati' : 'Skip'));
      await tap(
        tester,
        find.text(id ? 'Review minggu lalu' : 'Review last week'),
      );
      expect(tester.takeException(), isNull);
      await tap(tester, next);
      await tap(tester, next);
      expect(tester.takeException(), isNull);
    });
  }
}
