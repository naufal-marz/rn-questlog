import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/navigation/side_menu.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_panel.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/habit/habit.dart';
import 'package:rn_questlog/features/habit/habit_buttons.dart';
import 'package:rn_questlog/features/habit/habit_calendar.dart';
import 'package:rn_questlog/features/habit/habit_repository.dart';
import 'package:rn_questlog/features/hari/daily_log_repository.dart';
import 'package:rn_questlog/features/karakter/character_view.dart';
import 'package:rn_questlog/features/karakter/level_row.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_habits.dart';
import 'fake_questlines.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';
import 'fake_xp.dart';

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

class _NoLog implements DailyLogRepository {
  @override
  Future<bool> open(DateTime day, {required bool plan}) async => false;
}

const _phone = Size(390, 844);
const _web = Size(1440, 900);

void main() {
  // Hari Jumat, seperti di mockup.
  final day = DateTime(2026, 12, 25);
  late FakeHabits habits;
  late FakeTasks tasks;
  late FakeXp xp;
  late GoRouter router;

  setUp(() {
    habits = FakeHabits();
    tasks = FakeTasks();
    xp = FakeXp();
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = _phone,
    double text = 1,
    Locale locale = const Locale('id'),
    String path = '/habit',
    DateTime? on,
  }) async {
    debugPhoneDesign = size.width < 1000;
    addTearDown(() => debugPhoneDesign = null);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(isSignedIn: true)..signedUpAt = DateTime(2020),
          ),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          xpRepositoryProvider.overrideWith((ref) => xp),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          habitRepositoryProvider.overrideWith((ref) => habits),
          reviewRepositoryProvider.overrideWith((ref) => FakeReviews()),
          questlineRepositoryProvider.overrideWith(
            (ref) => FakeQuestlines(tasks),
          ),
          dailyLogRepositoryProvider.overrideWith((ref) => _NoLog()),
          categoriesProvider.overrideWith(
            (ref) => Stream.value(const [
              Category(
                id: 'study',
                name: '',
                defaultKey: 'study',
                questClass: QuestClass.scholar,
              ),
              Category(
                id: 'health',
                name: '',
                defaultKey: 'health',
                questClass: QuestClass.monk,
              ),
            ]),
          ),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
          currentDayProvider.overrideWith(() => _FixedDay(on ?? day)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    router = GoRouter.of(tester.element(find.byType(Scaffold).last))..go(path);
    await tester.pumpAndSettle();
  }

  /// Habit yang + nya ditulis menurut berapa hari yang lalu.
  Future<String> seed(
    String name,
    HabitType type, {
    Iterable<int> plus = const [],
    Iterable<int> minus = const [],
    Set<int> days = everyDay,
  }) async {
    final id = await habits.add(
      HabitDraft(name: name, type: type, categoryId: 'health', days: days),
      start: addDays(day, -40),
    );
    for (final ago in plus) {
      await habits.mark(id, addDays(day, -ago), HabitMark.plus);
    }
    for (final ago in minus) {
      await habits.mark(id, addDays(day, -ago), HabitMark.minus);
    }
    return id;
  }

  Finder label(String text) => find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == text,
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  VoidCallback? press(WidgetTester tester, String label) => tester
      .widget<RelicButton>(find.widgetWithText(RelicButton, label))
      .onPressed;

  testWidgets('HP: catat, batalkan, dan ringkasannya ikut berubah', (
    tester,
  ) async {
    final id = await seed('Membaca', HabitType.training, plus: [1, 2]);
    await seed('Minum obat', HabitType.vow, plus: [2, 3]);
    await open(tester);
    expect(find.text('Hari ini 0 dari 2 habit'), findsOneWidget);
    expect(find.text('LATIHAN'), findsOneWidget);
    expect(find.text('IKRAR'), findsOneWidget);
    expect(find.text('GODAAN'), findsNothing);
    // Hanya Ikrar yang mengingatkan kemarin.
    expect(find.text('Isi kemarin'), findsOneWidget);

    await tap(tester, label('Catat Membaca'));
    expect(habits.marks[id]![day], HabitMark.plus);
    expect(find.text('Hari ini 1 dari 2 habit'), findsOneWidget);
    expect(find.text('Streak terpanjang: Membaca, 3 hari'), findsOneWidget);
    await tap(tester, label('Catat Membaca'));
    expect(habits.marks[id]![day], isNull);
    expect(find.text('Hari ini 0 dari 2 habit'), findsOneWidget);
  });

  testWidgets('tombol - menyemangati, bukan menghukum', (tester) async {
    await seed('Minum obat', HabitType.vow, plus: [1, 2, 3]);
    await open(tester);
    await tap(tester, label('Catat Minum obat tidak dijalankan'));
    expect(find.textContaining('Rekormu tetap tersimpan'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('di luar jadwal tidak ada tombol', (tester) async {
    await seed('Lari', HabitType.vow, days: {1, 3});
    await open(tester);
    expect(find.text('Berikutnya Sen'), findsOneWidget);
    expect(find.byType(HabitButtons), findsNothing);
    expect(find.textContaining('dari 0'), findsNothing);
  });

  testWidgets('HP: contoh membuka formulir terisi, lalu tersimpan', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Belum ada habit'), findsOneWidget);
    await tap(tester, find.text('Minum obat'));
    expect(press(tester, 'Simpan habit'), isNotNull);
    await tap(tester, find.text('Hari tertentu'));
    for (final name in ['Sel', 'Kam', 'Sab', 'Min']) {
      await tap(tester, find.text(name));
    }
    await tap(tester, find.widgetWithText(RelicButton, 'Simpan habit'));
    final habit = habits.habits.single;
    expect((habit.name, habit.type), ('Minum obat', HabitType.vow));
    expect(habit.categoryId, 'health');
    expect(habit.days, {1, 3, 5});
    expect(find.text('Belum ada habit'), findsNothing);
  });

  testWidgets('HP: tombol + menambah habit, namanya wajib', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Tambah habit'));
    await tester.pumpAndSettle();
    expect(press(tester, 'Simpan habit'), isNull);
    await tester.enterText(find.byType(TextField), 'Peregangan');
    await tester.pumpAndSettle();
    // Kategori Kesehatan sudah dipilihkan.
    expect(find.textContaining('masuk ke class Monk'), findsOneWidget);
    await tap(tester, find.widgetWithText(RelicButton, 'Simpan habit'));
    expect(habits.habits.single.type, HabitType.training);
  });

  testWidgets('HP: detail, isi kemarin, ubah jadwal, dan hapus', (
    tester,
  ) async {
    final id = await seed('Minum obat', HabitType.vow, plus: [0, 2, 3, 4]);
    await open(tester);
    await tap(tester, find.text('Minum obat'));
    expect(router.state.uri.path, '/habit/$id');
    expect(find.text('3 lagi ke bonus 50 XP di streak ke-7'), findsOneWidget);
    expect(find.text('Kemarin belum diisi'), findsOneWidget);
    await tap(tester, label('Catat Minum obat'));
    expect(habits.marks[id]![addDays(day, -1)], HabitMark.plus);
    expect(find.text('Kemarin sudah diisi'), findsOneWidget);
    expect(find.text('2 lagi ke bonus 50 XP di streak ke-7'), findsOneWidget);

    await tap(tester, find.widgetWithText(RelicButton, 'Ubah habit'));
    expect(find.text('Latihan'), findsNothing);
    expect(
      find.text('Tipe tidak bisa diganti setelah habit dibuat.'),
      findsOneWidget,
    );
    await tap(tester, find.text('Hari tertentu'));
    await tap(tester, find.widgetWithText(RelicButton, 'Simpan habit'));
    expect(router.state.uri.path, '/habit/$id');

    await tap(tester, find.widgetWithText(RelicButton, 'Hapus'));
    await tap(tester, find.widgetWithText(RelicButton, 'Hapus habit'));
    expect(habits.habits, isEmpty);
    expect(router.state.uri.path, '/habit');
    expect(tester.takeException(), isNull);
  });

  testWidgets('diberi tahu kalau jadwal baru memutus streak', (tester) async {
    // Hari Sabtu tidak dijadwalkan, jadi belum diisi tidak memutus.
    await seed(
      'Lari',
      HabitType.vow,
      plus: [
        for (var ago = 0; ago < 14; ago++)
          if (ago != 6) ago,
      ],
      days: {1, 2, 3, 4, 5, 7},
    );
    await open(tester);
    await tap(tester, find.text('Lari'));
    await tap(tester, find.widgetWithText(RelicButton, 'Ubah habit'));
    expect(find.textContaining('Dengan jadwal ini'), findsNothing);
    await tap(tester, find.text('Setiap hari'));
    expect(
      find.text('Dengan jadwal ini, streak 13 menjadi 6.'),
      findsOneWidget,
    );
  });

  testWidgets('komputer: tiga bagian dan panel yang menutupi Ringkasan', (
    tester,
  ) async {
    await seed('Membaca', HabitType.training, plus: [0, 1, 2]);
    final id = await seed('Minum obat', HabitType.vow, plus: [1, 2, 3]);
    await open(tester, size: _web);
    expect(find.text('RINGKASAN'), findsOneWidget);
    expect(find.byType(MarkedCalendar), findsOneWidget);
    expect(find.text('Tinggal 1 lagi.'), findsOneWidget);
    // Tombolnya hanya satu, di menu samping.
    expect(find.text('Tambah habit'), findsOneWidget);
    expect(find.text('Tambah tugas'), findsNothing);

    final row = tester.getRect(find.text('Minum obat').first);
    await tap(tester, find.text('Minum obat').first);
    expect(find.text('Detail habit'), findsOneWidget);
    expect(tester.getRect(find.text('Minum obat').first), row);
    final panel = tester.getRect(find.text('Detail habit'));
    expect(panel.left, greaterThan(row.right));

    // Catatan di daftar langsung terlihat di panelnya.
    await tap(tester, label('Catat Minum obat').first);
    expect(habits.marks[id]![day], HabitMark.plus);
    expect(find.text('3 lagi ke bonus 50 XP di streak ke-7'), findsOneWidget);

    await tap(tester, find.widgetWithText(RelicButton, 'Hapus'));
    await tap(tester, find.widgetWithText(RelicButton, 'Hapus habit'));
    expect(find.text('Detail habit'), findsNothing);
    expect(find.text('Minum obat'), findsNothing);
    expect(router.state.uri.path, '/habit');
  });

  testWidgets('komputer: tombol menu membuka panel Tambah habit', (
    tester,
  ) async {
    await open(tester, size: _web);
    expect(
      find.text('Pilih contoh di samping atau buat sendiri.'),
      findsOneWidget,
    );
    await tap(
      tester,
      find.descendant(
        of: find.byType(SideMenu),
        matching: find.text('Tambah habit'),
      ),
    );
    await tap(tester, find.text('Ikrar').last);
    await tap(tester, find.text('Hari tertentu'));
    // Ketujuh harinya satu baris.
    expect(
      tester.getCenter(find.text('Min').last).dy,
      tester.getCenter(find.text('Sen').last).dy,
    );
    await tester.enterText(find.byType(TextField), 'Lari');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(habits.habits.single.name, 'Lari');
    expect(find.text('RINGKASAN'), findsOneWidget);
  });

  testWidgets('muat di layar kecil, huruf besar, dan bahasa Inggris', (
    tester,
  ) async {
    await seed(
      'Merapikan kamar dan meja kerja sebelum tidur setiap malam',
      HabitType.vow,
      plus: [for (var ago = 2; ago < 38; ago++) ago],
      days: {1, 2, 3, 4, 5},
    );
    await seed('Membaca', HabitType.training, plus: [0]);
    await seed('Begadang', HabitType.temptation, minus: [1]);
    for (final (size, text, locale) in [
      (const Size(320, 640), 1.0, 'en'),
      (const Size(360, 740), 2.0, 'id'),
      (const Size(1000, 700), 1.5, 'en'),
      (const Size(700, 900), 1.0, 'id'),
    ]) {
      await open(tester, size: size, text: text, locale: Locale(locale));
      expect(tester.takeException(), isNull, reason: '$size daftar');
      await tap(tester, find.text('Begadang'));
      expect(tester.takeException(), isNull, reason: '$size detail');
      await tap(
        tester,
        find.widgetWithText(
          RelicButton,
          locale == 'id' ? 'Ubah habit' : 'Edit habit',
        ),
      );
      expect(tester.takeException(), isNull, reason: '$size ubah');
    }
  });

  group('Hari Ini', () {
    testWidgets('HP: habit di bawah tugas, dicatat, dan diciutkan', (
      tester,
    ) async {
      final id = await seed('Membaca', HabitType.training, plus: [1, 2]);
      await seed('Minum obat', HabitType.vow, plus: [0, 1]);
      await seed('Lari', HabitType.vow, days: {1});
      await seed('Begadang', HabitType.temptation);
      tasks.seed('Beli token', day: day);
      await open(tester, path: '/hari-ini', size: const Size(390, 1200));
      expect(find.text('HABIT HARI INI'), findsOneWidget);
      // Godaan tampil tetapi tidak dihitung, dan Lari bukan jadwalnya.
      expect(find.text('1 dari 2'), findsOneWidget);
      expect(find.text('Begadang'), findsOneWidget);
      expect(find.text('Lari'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Membaca')).dy,
        greaterThan(tester.getTopLeft(find.text('Beli token')).dy),
      );

      await tap(tester, label('Catat Membaca'));
      expect(habits.marks[id]![day], HabitMark.plus);
      expect(find.text('2 dari 2'), findsOneWidget);
      expect(find.text('Latihan · streak 3'), findsOneWidget);

      await tap(tester, find.text('HABIT HARI INI'));
      expect(find.text('Membaca'), findsNothing);
      expect(find.text('2 dari 2'), findsOneWidget);
      await tap(tester, find.text('HABIT HARI INI'));
      await tap(tester, find.text('Membaca'));
      expect(router.state.uri.path, '/habit/$id');
    });

    testWidgets('HP: tanpa tugas, habitnya di bawah ajakan', (tester) async {
      await open(tester, path: '/hari-ini');
      expect(find.text('HABIT HARI INI'), findsNothing);
      await seed('Membaca', HabitType.training);
      await tester.pumpAndSettle();
      expect(find.text('Apa satu hal terpenting hari ini?'), findsOneWidget);
      expect(find.text('Membaca', skipOffstage: false), findsOneWidget);
    });

    testWidgets('komputer: bingkai Tugas dan Habit sejajar', (tester) async {
      Rect frame(String title) => tester.getRect(
        find
            .ancestor(
              of: find.text(title),
              matching: find.byWidgetPredicate(
                (widget) => widget is RelicPanel || widget is RelicPanelSliver,
              ),
            )
            .first,
      );
      await seed('Membaca', HabitType.training);
      final focus = tasks.seed('Fokus satu', day: day);
      await tasks.setFocus(day, [focus]);
      tasks.seed('Beli token', day: day);
      await open(tester, path: '/hari-ini', size: _web);
      expect(find.byType(LevelRow), findsNothing);
      expect(find.byType(CharacterView), findsOneWidget);
      final habit = frame('HABIT HARI INI');
      final heading = tester.getCenter(find.text('TUGAS LAIN')).dy;
      expect(
        tester.getCenter(find.text('HABIT HARI INI')).dy,
        closeTo(heading, 2),
      );
      final before = tester.getRect(find.text('Membaca'));

      // Daftarnya panjang: hanya bagian tengah yang bergeser.
      for (var i = 0; i < 20; i++) {
        tasks.seed('Tugas $i', day: day);
      }
      await tasks.setFocus(day, [focus]);
      await tester.pumpAndSettle();
      await tester.drag(find.text('Beli token'), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Membaca')), before);
      expect(frame('HABIT HARI INI'), habit);
      expect(find.text('Fokus satu').hitTestable(), findsNothing);
    });

    testWidgets('komputer: panel menutupi karakter dan habit', (tester) async {
      await seed('Membaca', HabitType.training);
      tasks.seed('Beli token', day: day);
      await open(tester, path: '/hari-ini', size: _web);
      final task = tester.getRect(find.text('Beli token'));
      final habit = tester.getRect(find.text('Membaca'));
      for (final open in [find.text('Beli token'), find.text('Tambah tugas')]) {
        await tap(tester, open);
        expect(find.text('Membaca').hitTestable(), findsNothing);
        expect(tester.getRect(find.text('Beli token').first), task);
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.text('Membaca')), habit);
        expect(find.text('Membaca').hitTestable(), findsOneWidget);
      }
    });

    testWidgets('komputer: belum ada habit, lalu ditambah', (tester) async {
      await open(tester, path: '/hari-ini', size: _web);
      expect(find.text('Belum ada habit'), findsOneWidget);
      await tap(tester, find.text('Tambah habit'));
      await tester.enterText(find.byType(TextField), 'Lari');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Belum ada habit'), findsNothing);
      expect(find.text('0 dari 1'), findsOneWidget);
    });
  });

  testWidgets('Rencanakan Hari Ini: Ikrar kemarin disimpan saat Lanjut', (
    tester,
  ) async {
    final id = await seed('Minum obat', HabitType.vow, plus: [2, 3]);
    final other = await seed('Ibadah', HabitType.vow, plus: [2]);
    await seed('Begadang', HabitType.temptation);
    await open(tester, path: '/rencana-hari');
    // Tidak ada sisa tugas, tetapi langkah pertama tetap tampil.
    expect(find.text('IKRAR BELUM DIISI'), findsOneWidget);
    expect(find.text('TUGAS BELUM SELESAI'), findsNothing);
    await tap(tester, label('Catat Minum obat'));
    expect(habits.marks[id]![addDays(day, -1)], isNull);

    await tap(tester, find.text('Lanjut'));
    expect(habits.marks[id]![addDays(day, -1)], HabitMark.plus);
    expect(habits.marks[other]![addDays(day, -1)], isNull);
    await tap(tester, find.text('Lanjut'));
    expect(find.text('JANGAN LUPA HABIT HARI INI'), findsOneWidget);
    expect(find.text('Ibadah'), findsOneWidget);
    expect(find.text('Begadang'), findsNothing);
  });

  testWidgets('Review Minggu: rekap habit menurut tipenya', (tester) async {
    // Hari Minggu.
    final sunday = addDays(day, 2);
    await seed('Membaca', HabitType.training, plus: [-1, 0, 2, 9]);
    await seed('Minum obat', HabitType.vow, plus: [-1, 0, 1, 2, 4], minus: [3]);
    await seed('Begadang', HabitType.temptation, minus: [1, 8]);
    for (final size in [_phone, _web]) {
      await open(
        tester,
        size: size,
        on: sunday,
        path: '/review-minggu/${toIsoDate(mondayOf(day))}',
      );
      await tap(tester, find.text('Lanjut'));
      expect(find.text('Bagaimana habitmu?'), findsOneWidget);
      expect(find.text('3 kali'), findsOneWidget);
      // Hari Minggunya belum diisi, jadi belum ikut dihitung.
      expect(find.text('5 dari 6 hari'), findsOneWidget);
      expect(find.text('1 kali'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('layar lain muat di layar kecil dan huruf besar', (tester) async {
    await seed(
      'Merapikan kamar dan meja kerja sebelum tidur setiap malam',
      HabitType.vow,
      plus: [2, 3],
    );
    await seed('Begadang', HabitType.temptation, minus: [1]);
    tasks
      ..seed('Tugas dengan nama yang lumayan panjang sekali', day: day)
      ..seed('Kemarin', day: addDays(day, -1));
    for (final (size, text, locale) in [
      (const Size(320, 640), 2.0, 'id'),
      (const Size(360, 740), 1.0, 'en'),
      (const Size(1000, 600), 1.5, 'en'),
      (const Size(1000, 700), 2.0, 'id'),
      (const Size(1920, 1080), 1.0, 'id'),
    ]) {
      for (final path in ['/hari-ini', '/rencana-hari']) {
        await open(
          tester,
          size: size,
          text: text,
          locale: Locale(locale),
          path: path,
        );
        expect(tester.takeException(), isNull, reason: '$size $path');
      }
    }
  });
}
