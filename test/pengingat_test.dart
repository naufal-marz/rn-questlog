import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/l10n/app_localizations.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/awal/first_open.dart';
import 'package:rn_questlog/features/awal/intro_screen.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/pengingat/reminder_host.dart';
import 'package:rn_questlog/features/pengingat/reminder_intro_screen.dart';
import 'package:rn_questlog/features/pengingat/reminder_plan.dart';
import 'package:rn_questlog/features/pengingat/reminder_service.dart';
import 'package:rn_questlog/features/pengingat/reminder_settings_sheet.dart';
import 'package:rn_questlog/features/pengingat/reminder_state.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';
import 'package:rn_questlog/game/xp.dart';

import 'fake_auth.dart';
import 'fake_reviews.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';
import 'fake_xp.dart';

class FakeReminders implements ReminderService {
  FakeReminders({this.granted = false, this.grantOnRequest = true});

  bool granted;
  bool grantOnRequest;
  var requests = 0;
  var openedSettings = 0;
  var cancels = 0;
  var replaced = 0;
  String? launched;
  void Function(String payload)? tap;

  /// Jadwal yang sedang terpasang di "HP".
  final pending = <int, Reminder>{};

  @override
  Future<void> init(void Function(String payload) onTap) async => tap = onTap;

  @override
  Future<String?> launchPayload() async => launched;

  @override
  Future<bool> allowed() async => granted;

  @override
  Future<bool> requestPermission() async {
    requests++;
    return granted = granted || grantOnRequest;
  }

  @override
  Future<void> openSettings() async => openedSettings++;

  @override
  Future<String> timeZone() async => 'Asia/Jakarta';

  @override
  Future<void> replaceAll(
    ReminderPlan plan,
    Map<ReminderKind, String> channels,
  ) async {
    replaced++;
    pending.removeWhere((id, _) => !plan.keep.contains(id));
    for (final reminder in plan.upcoming) {
      pending[reminder.id] = reminder;
    }
  }

  @override
  Future<void> cancelAll() async {
    cancels++;
    pending.clear();
  }
}

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

const _allOn = {
  ReminderKind.plan: ReminderTime(7 * 60, on: true),
  ReminderKind.quest: ReminderTime(20 * 60, on: true),
  ReminderKind.review: ReminderTime(18 * 60, on: true),
};

void main() {
  // Hari Rabu pukul 06.00.
  final day = addDays(mondayOf(today()), 2);
  final sunday = addDays(mondayOf(day), 6);
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(day.year, day.month, day.day, hour, minute);
  final id = lookupAppLocalizations(const Locale('id'));
  final en = lookupAppLocalizations(const Locale('en'));

  ReminderPlan plan({
    DateTime? now,
    Map<ReminderKind, ReminderTime> settings = _allOn,
    AppLocalizations? texts,
    Set<DateTime> planned = const {},
    Set<DateTime> quests = const {},
    Set<DateTime> reviewed = const {},
  }) => planReminders(
    now: now ?? at(6),
    settings: settings,
    texts: texts ?? id,
    planMade: planned.contains,
    questDone: quests.contains,
    reviewDone: reviewed.contains,
  );

  List<Reminder> of(ReminderPlan plan, ReminderKind kind) => [
    for (final reminder in plan.upcoming)
      if (reminder.kind == kind) reminder,
  ];

  group('Jadwal', () {
    test('14 hari ke depan, Review hanya di hari Minggu', () {
      final result = plan();
      expect(of(result, ReminderKind.plan), hasLength(14));
      expect(of(result, ReminderKind.quest), hasLength(14));
      final reviews = of(result, ReminderKind.review);
      expect(reviews, hasLength(2));
      expect(reviews.every((r) => r.when.weekday == DateTime.sunday), isTrue);
      expect(reviews.first.when.hour, 18);
      expect(of(result, ReminderKind.plan).first.when, at(7));
      expect(of(result, ReminderKind.quest).first.when, at(20));
    });

    test('ID-nya tetap dan tidak ada yang dobel', () {
      final first = plan();
      final again = plan(now: at(6, 30));
      expect({
        for (final r in first.upcoming) r.id,
      }, hasLength(first.upcoming.length));
      expect(
        [for (final r in again.upcoming) '${r.id} ${r.body}'],
        [for (final r in first.upcoming) '${r.id} ${r.body}'],
      );
      expect(first.upcoming.every((r) => r.id > 0 && r.id < 0x7fffffff), true);
    });

    test('isi Rencana pagi dan Review dipilih acak dari tiga', () {
      final result = plan();
      expect(
        {for (final r in of(result, ReminderKind.plan)) r.body},
        {id.planReminderBody1, id.planReminderBody2, id.planReminderBody3},
      );
      expect(
        of(result, ReminderKind.review).every(
          (r) => [
            id.reviewReminderBody1,
            id.reviewReminderBody2,
            id.reviewReminderBody3,
          ].contains(r.body),
        ),
        isTrue,
      );
    });

    test('yang sudah selesai dilewati, di harinya saja', () {
      final result = plan(planned: {day}, quests: {day}, reviewed: {sunday});
      expect(of(result, ReminderKind.plan), hasLength(13));
      expect(of(result, ReminderKind.quest), hasLength(13));
      expect(
        of(result, ReminderKind.review).single.when.day,
        isNot(sunday.day),
      );
      expect(result.keep, isEmpty);
    });

    test('jam hari ini yang sudah lewat tidak dijadwalkan', () {
      final result = plan(now: at(7, 0));
      expect(of(result, ReminderKind.plan).first.when.day, addDays(day, 1).day);
      expect(of(result, ReminderKind.quest).first.when, at(20));
      // Tetapi kalau masih tertunda, tidak dibatalkan.
      expect(result.keep, {reminderId(day, ReminderKind.plan)});
    });

    test('jam yang diubah dan sakelar yang mati', () {
      final result = plan(
        settings: {
          ..._allOn,
          ReminderKind.plan: const ReminderTime(5 * 60 + 45),
          ReminderKind.quest: const ReminderTime(21 * 60 + 15, on: true),
        },
      );
      expect(of(result, ReminderKind.plan), isEmpty);
      expect(of(result, ReminderKind.quest).first.when, at(21, 15));
    });

    test('bahasanya mengikuti teks yang dipakai', () {
      final quest = of(plan(texts: en), ReminderKind.quest).first;
      expect(quest.title, 'Daily Quest not finished yet');
      expect(quest.body, 'Finish it before the day ends for a +30 XP bonus.');
      expect(quest.payload, 'quest:${toIsoDate(day)}');
    });
  });

  group('Di aplikasi', () {
    late FakeReminders reminders;
    late FakeXp xp;
    late FakeTasks tasks;
    late FakeAuth auth;
    late DevicePreferences device;
    late GoRouter router;

    setUp(() {
      reminders = FakeReminders(granted: true);
      xp = FakeXp();
      tasks = FakeTasks();
      auth = FakeAuth(isSignedIn: true);
      device = DevicePreferences();
    });

    Future<void> wait(WidgetTester tester) async {
      // Dua kali, karena catatan review baru terbaca setelah diminta.
      for (var i = 0; i < 2; i++) {
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
      }
    }

    void turnOn() => device.write('reminders', ['1,420', '1,1200', '1,1080']);

    Future<void> open(
      WidgetTester tester, {
      bool asked = true,
      bool service = true,
      bool newPhone = false,
      double text = 1,
      String locale = 'id',
      Brightness brightness = Brightness.light,
      Size size = const Size(390, 844),
    }) async {
      debugPhoneDesign = true;
      addTearDown(() => debugPhoneDesign = null);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = [Locale(locale)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
      addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
      if (asked) finishReminderIntro(device);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            authRepositoryProvider.overrideWithValue(auth),
            syncServiceProvider.overrideWith((ref) => FakeSync()),
            xpRepositoryProvider.overrideWith((ref) => xp),
            taskRepositoryProvider.overrideWith((ref) => tasks),
            reviewRepositoryProvider.overrideWith((ref) => FakeReviews()),
            devicePreferencesProvider.overrideWithValue(device),
            currentDayProvider.overrideWith(() => _FixedDay(day)),
            reminderClockProvider.overrideWithValue(() => at(6)),
            if (service) reminderServiceProvider.overrideWithValue(reminders),
            if (newPhone) introEnabledProvider.overrideWithValue(true),
          ],
          child: const QuestLogApp(),
        ),
      );
      await tester.pumpAndSettle();
      router = GoRouter.of(tester.element(find.byType(Scaffold).last));
      await wait(tester);
    }

    Future<void> skipIntro(WidgetTester tester) async {
      expect(find.byType(IntroScreen), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await wait(tester);
    }

    String location() =>
        router.routerDelegate.currentConfiguration.last.matchedLocation;

    Iterable<Reminder> today_(ReminderKind kind) => reminders.pending.values
        .where((r) => r.kind == kind && r.when.day == day.day);

    testWidgets('dijadwalkan sekali, dan ikut berubah saat quest selesai', (
      tester,
    ) async {
      turnOn();
      await open(tester);
      expect(reminders.pending, hasLength(30));
      // Membuka aplikasinya tidak membatalkan dulu jadwal yang sudah ada.
      expect(reminders.cancels, 0);
      expect(today_(ReminderKind.quest), hasLength(1));
      await xp.addQuests([
        XpEvent(source: XpSource.dailyQuest, day: day, amount: dailyQuestXp),
      ]);
      await wait(tester);
      expect(today_(ReminderKind.quest), isEmpty);
      expect(today_(ReminderKind.plan), hasLength(1));
      // Fokus sudah dipilih berarti rencananya sudah dibuat.
      final task = tasks.seed('Baca');
      tasks.write(
        () => tasks.tasks[task]!['focus_date'] = day.toIso8601String(),
      );
      await wait(tester);
      expect(today_(ReminderKind.plan), isEmpty);
    });

    testWidgets('keluar membatalkan semuanya', (tester) async {
      turnOn();
      await open(tester);
      expect(reminders.pending, isNotEmpty);
      await auth.signOut();
      await wait(tester);
      expect(reminders.pending, isEmpty);
      await auth.signIn(email: 'lain', password: 'x');
      await wait(tester);
      expect(reminders.pending, hasLength(30));
    });

    testWidgets('belum masuk: tidak ada jadwal, dan ketukan ke Masuk', (
      tester,
    ) async {
      turnOn();
      auth = FakeAuth();
      reminders.launched = 'quest:${toIsoDate(day)}';
      await open(tester);
      expect(reminders.pending, isEmpty);
      expect(location(), '/masuk');
    });

    testWidgets('mengetuk notifikasi membuka halamannya', (tester) async {
      await open(tester);
      router.go('/habit');
      await tester.pumpAndSettle();
      reminders.tap!('quest:${toIsoDate(day)}');
      await wait(tester);
      expect(location(), '/hari-ini');
      reminders.tap!('review:${toIsoDate(sunday)}');
      await wait(tester);
      expect(location(), '/review-minggu/${toIsoDate(mondayOf(day))}');
    });

    testWidgets('Questline yang sedang dibuat tidak ditinggalkan', (
      tester,
    ) async {
      await open(tester);
      router.go('/buat-questline');
      await tester.pumpAndSettle();
      reminders.tap!('quest:${toIsoDate(day)}');
      await wait(tester);
      expect(location(), '/buat-questline');
    });

    testWidgets('HP baru: perkenalan, Izin Pengingat, lalu Masuk', (
      tester,
    ) async {
      auth = FakeAuth();
      reminders.granted = false;
      await open(tester, asked: false, newPhone: true);
      await skipIntro(tester);
      expect(find.byType(ReminderIntroScreen), findsOneWidget);
      expect(find.text('Mau kami ingatkan?'), findsOneWidget);
      expect(find.text('Tiap hari 07.00'), findsOneWidget);
      expect(find.text('Minggu 18.00'), findsOneWidget);
      await tester.ensureVisible(find.text('Nyalakan pengingat'));
      await tester.tap(find.text('Nyalakan pengingat'));
      await wait(tester);
      expect(reminders.requests, 1);
      expect(location(), '/masuk');
      expect(reminderIntroDone(device), isTrue);
      expect(device.read('reminders'), ['1,420', '1,1200', '1,1080']);
    });

    testWidgets('yang sudah masuk ditawari sekali, lalu Hari Ini', (
      tester,
    ) async {
      reminders.granted = false;
      await open(tester, asked: false);
      expect(find.byType(ReminderIntroScreen), findsOneWidget);
      await tester.ensureVisible(find.text('Nanti saja'));
      await tester.tap(find.text('Nanti saja'));
      await wait(tester);
      expect(find.byType(ReminderIntroScreen), findsNothing);
      expect(reminders.requests, 0);
      expect(reminders.pending, isEmpty);
    });

    testWidgets('izin ditolak: pengingatnya tetap mati', (tester) async {
      auth = FakeAuth();
      reminders = FakeReminders(grantOnRequest: false);
      await open(tester, asked: false, newPhone: true);
      await skipIntro(tester);
      await tester.ensureVisible(find.text('Nyalakan pengingat'));
      await tester.tap(find.text('Nyalakan pengingat'));
      await wait(tester);
      expect(location(), '/masuk');
      expect(device.read('reminders'), isEmpty);
    });

    testWidgets('lembar Notifikasi: sakelar, jam, dan izin ditolak', (
      tester,
    ) async {
      reminders = FakeReminders(grantOnRequest: false);
      await open(tester);
      router.go('/karakter');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Notifikasi'));
      await tester.tap(find.text('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.byType(ReminderSheet), findsOneWidget);
      expect(find.text('Kalau belum selesai'), findsOneWidget);
      expect(find.text('Buka pengaturan HP'), findsNothing);

      final toggle = find.bySemanticsLabel('Rencana pagi');
      await tester.tap(toggle.last);
      await wait(tester);
      expect(reminders.requests, 1);
      expect(find.text('Buka pengaturan HP'), findsOneWidget);
      expect(reminders.pending, isEmpty);
      await tester.ensureVisible(find.text('Buka pengaturan HP'));
      await tester.tap(find.text('Buka pengaturan HP'));
      expect(reminders.openedSettings, 1);

      // Diizinkan di pengaturan HP.
      reminders.granted = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await tester.tap(toggle.last);
      await wait(tester);
      expect(reminders.pending, hasLength(14));

      await tester.tap(find.text('07.00'));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text('OKE'));
      await tester.pumpAndSettle();
    });

    testWidgets('tanpa layanan pengingat, seperti di web, tidak ada apa-apa', (
      tester,
    ) async {
      await open(tester, asked: false, service: false);
      expect(find.byType(ReminderIntroScreen), findsNothing);
      router.go('/karakter');
      await tester.pumpAndSettle();
      expect(find.text('Notifikasi'), findsNothing);
      router.go('/pengingat');
      await tester.pumpAndSettle();
      expect(find.byType(ReminderIntroScreen), findsNothing);
      expect(reminders.replaced, 0);
    });

    for (final locale in ['id', 'en']) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 1.3, 2.0]) {
          testWidgets(
            'kedua layar muat: $locale, ${brightness.name}, huruf $scale',
            (tester) async {
              turnOn();
              await open(
                tester,
                asked: false,
                text: scale,
                locale: locale,
                brightness: brightness,
                size: const Size(360, 740),
              );
              expect(find.byType(ReminderIntroScreen), findsOneWidget);
              expect(tester.takeException(), isNull);
              final later = find.byType(TextButton);
              await tester.ensureVisible(later);
              await tester.tap(later);
              await wait(tester);
              showReminderSettings(tester.element(find.byType(Scaffold).last));
              await tester.pumpAndSettle();
              expect(find.byType(ReminderSheet), findsOneWidget);
              expect(tester.takeException(), isNull);
            },
          );
        }
      }
    }
  });
}
