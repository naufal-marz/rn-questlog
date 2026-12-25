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
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/habit/habit.dart';
import 'package:rn_questlog/features/habit/habit_buttons.dart';
import 'package:rn_questlog/features/habit/habit_calendar.dart';
import 'package:rn_questlog/features/habit/habit_repository.dart';
import 'package:rn_questlog/features/hari/daily_log_repository.dart';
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
  late GoRouter router;

  setUp(() => habits = FakeHabits());

  Future<void> open(
    WidgetTester tester, {
    Size size = _phone,
    double text = 1,
    Locale locale = const Locale('id'),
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
    final tasks = FakeTasks();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          authRepositoryProvider.overrideWithValue(
            FakeAuth(isSignedIn: true)..signedUpAt = DateTime(2020),
          ),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          xpRepositoryProvider.overrideWith((ref) => FakeXp()),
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
          currentDayProvider.overrideWith(() => _FixedDay(day)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    router = GoRouter.of(tester.element(find.byType(Scaffold).last))
      ..go('/habit');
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
}
