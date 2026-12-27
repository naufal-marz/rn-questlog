import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/core/widgets/relic_checkbox.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/hari/daily_log_repository.dart';
import 'package:rn_questlog/features/hari/day_choices.dart';
import 'package:rn_questlog/features/hari/review_notice.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/minggu/review_repository.dart';
import 'package:rn_questlog/features/tugas/delete_task.dart';
import 'package:rn_questlog/features/tugas/task.dart';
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

class _FakeLog implements DailyLogRepository {
  final days = <DateTime>[];
  var shown = false;

  @override
  Future<bool> open(DateTime day, {required bool plan}) async {
    days.add(day);
    if (!plan || shown) return false;
    return shown = true;
  }
}

void main() {
  group('catatan harian', () {
    late Directory folder;
    late PowerSyncDatabase db;
    final day = DateTime(2026, 12, 25);

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('questlog-tes');
      db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
      await db.initialize();
    });

    tearDown(() async {
      await db.close();
      await folder.delete(recursive: true);
    });

    test('rencana hari ini hanya diminta tampil sekali sehari', () async {
      final log = DailyLogRepository(
        db,
        '3f0c8a52-6d1b-4b7e-9a57-0f4f4f1f2a11',
      );
      expect(await log.open(day, plan: true), isTrue);
      expect(await log.open(day, plan: true), isFalse);
      expect(await log.open(addDays(day, 1), plan: true), isTrue);
      final rows = await db.getAll('SELECT * FROM daily_logs');
      expect(rows, hasLength(2));
      expect([
        for (final row in rows) row['log_date'],
      ], containsAll(['2026-12-25', '2026-12-26']));
    });

    test('hari pendaftaran tercatat tanpa rencana', () async {
      final log = DailyLogRepository(
        db,
        '3f0c8a52-6d1b-4b7e-9a57-0f4f4f1f2a11',
      );
      expect(await log.open(day, plan: false), isFalse);
      final row = await db.get('SELECT * FROM daily_logs');
      expect(row['plan_shown_at'], isNull);
      // Dibuka lagi setelah catatannya ada: tetap bisa tampil.
      expect(await log.open(day, plan: true), isTrue);
    });

    test('satu review per minggu, juga dari dua perangkat', () async {
      const user = '3f0c8a52-6d1b-4b7e-9a57-0f4f4f1f2a11';
      final monday = DateTime(2026, 12, 21);
      final reviews = ReviewRepository(db, user);
      expect(await reviews.watch(monday).first, isNull);
      await reviews.finish(monday);
      await reviews.finish(monday);
      final row = await db.get('SELECT * FROM xp_events');
      expect((row['source_type'], row['amount']), ('weekly_review', 50));
      expect(await reviews.watch(monday).first, isNotNull);
      expect(await reviews.watch(addDays(monday, 7)).first, isNull);

      // Perangkat lain yang offline membuat baris dengan ID yang sama.
      final id = row['id'];
      await db.execute('DELETE FROM xp_events');
      await ReviewRepository(db, user).finish(monday);
      expect((await db.get('SELECT id FROM xp_events'))['id'], id);
    });
  });

  test('pilihan tugas dibagi menurut rencana, tenggat, dan sisanya', () {
    final wednesday = DateTime(2026, 12, 23);
    final monday = DateTime(2026, 12, 21);
    Task task(
      String title, {
      DateTime? planned,
      DateTime? week,
      DateTime? due,
      bool staged = false,
    }) => Task(
      id: title,
      title: title,
      plannedDate: planned,
      plannedWeek: week,
      dueDate: due,
      inStages: staged,
    );
    final tasks = [
      task('jumat', planned: DateTime(2026, 12, 25)),
      task('minggu-ini', week: monday),
      task('hari-ini', planned: wednesday),
      task('kemarin', planned: DateTime(2026, 12, 22)),
      task('lewat', due: DateTime(2026, 12, 20)),
      task('dekat', due: DateTime(2026, 12, 26)),
      task('besok', due: DateTime(2026, 12, 24)),
      task('jauh', due: DateTime(2027, 1, 20)),
      task('kosong'),
      task('questline', staged: true),
      task('minggu-depan', week: DateTime(2026, 12, 28)),
    ];
    String titles(Iterable<Task> list) => list.map((t) => t.title).join(' ');
    final choices = DayChoices.of(tasks, wednesday);
    expect(titles(choices.week), 'hari-ini minggu-ini jumat');
    expect(titles(choices.dueSoon), 'besok dekat');
    expect(titles(choices.unscheduled), 'jauh kosong');
    expect(titles(yesterdayLeftovers(tasks, wednesday)), 'kemarin lewat');
  });

  late FakeReviews reviews;
  late FakeTasks tasks;
  late FakeQuestlines questlines;
  late FakeAuth auth;
  late _FakeLog log;
  final monday = mondayOf(today());

  setUp(() {
    reviews = FakeReviews();
    tasks = FakeTasks();
    questlines = FakeQuestlines(tasks);
    auth = FakeAuth(isSignedIn: true);
    log = _FakeLog();
    undoMessageShowing.value = false;
  });

  Future<void> open(
    WidgetTester tester, {
    DateTime? day,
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
          authRepositoryProvider.overrideWithValue(auth),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          reviewRepositoryProvider.overrideWith((ref) => reviews),
          questlineRepositoryProvider.overrideWith((ref) => questlines),
          dailyLogRepositoryProvider.overrideWith((ref) => log),
          categoriesProvider.overrideWith((ref) => Stream.value(const [])),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
          currentDayProvider.overrideWith(() => _FixedDay(day ?? today())),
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

  Finder footer(String label) => find.widgetWithText(RelicButton, label);
  final question = find.text('Apa yang dikerjakan hari ini?');
  final openPlan = find.byTooltip('Rencanakan Hari Ini');

  testWidgets('terbuka sendiri sekali sehari, dan bisa dilewati', (
    tester,
  ) async {
    auth.signedUpAt = addDays(DateTime.now(), -3);
    // Bukan hari Senin, karena hari itu dimulai dengan halaman pembuka.
    await open(tester, day: addDays(monday, 2));
    expect(question, findsOneWidget);
    await tap(tester, find.text('Lewati'));
    expect(question, findsNothing);
    expect(find.text('Hari Ini'), findsWidgets);

    // Aplikasinya ditinggal sebentar lalu dilihat lagi.
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(question, findsNothing);
    await tap(tester, openPlan);
    expect(question, findsOneWidget);
  });

  testWidgets('tidak terbuka sendiri di hari pendaftaran', (tester) async {
    await open(tester);
    expect(question, findsNothing);
    expect(log.days, [today()]);
    expect(log.shown, isFalse);
  });

  testWidgets('dari sisa kemarin sampai fokus hari ini', (tester) async {
    final day = addDays(monday, 2);
    String seed(String title, {DateTime? planned, DateTime? week}) {
      final id = tasks.seed(title, day: planned);
      if (planned == null) tasks.tasks[id]!['planned_date'] = null;
      tasks.tasks[id]!['planned_week'] = week?.toIso8601String();
      return id;
    }

    final email = seed('Balas email', planned: addDays(day, -1));
    final wash = seed('Cuci motor', planned: addDays(day, -1));
    seed('Buang ini', planned: addDays(day, -1));
    final today_ = seed('Laporan', planned: day);
    final week = seed('Belanja', week: monday);
    await open(tester, day: day);
    await tap(tester, openPlan);
    expect(find.text('Bereskan sisa kemarin'), findsOneWidget);
    await tap(tester, find.widgetWithText(RelicChip, 'Hari ini'));
    await tap(tester, find.widgetWithText(RelicChip, 'Pindah hari').at(1));
    await tap(tester, find.widgetWithText(RelicChip, 'Besok'));
    await tap(tester, find.widgetWithText(RelicChip, 'Hapus').at(2));
    await tap(tester, footer('Lanjut'));

    expect(tasks.tasks[email]!['planned_date'], day.toIso8601String());
    expect(
      tasks.tasks[wash]!['planned_date'],
      addDays(day, 1).toIso8601String(),
    );
    expect(tasks.all, hasLength(4));
    expect(find.text('2 tugas untuk hari ini'), findsOneWidget);

    // Laporan ditunda, Belanja dikerjakan hari ini.
    await tap(tester, find.text('Laporan'));
    await tap(tester, find.text('Belanja'));
    expect(find.text('2 tugas untuk hari ini'), findsOneWidget);
    await tap(tester, footer('Lanjut'));
    expect(tasks.tasks[today_]!['planned_date'], isNull);
    expect(tasks.tasks[today_]!['planned_week'], monday.toIso8601String());
    expect(tasks.tasks[week]!['planned_date'], day.toIso8601String());

    await tap(tester, find.text('Belanja'));
    await tap(tester, footer('Mulai hari ini'));
    expect(tasks.tasks[week]!['focus_order'], 1);
    expect(find.text('FOKUS'), findsOneWidget);
  });

  testWidgets('yang tenggatnya hari ini tidak bisa dilepas', (tester) async {
    final day = addDays(monday, 2);
    final id = tasks.seed('Kumpul');
    tasks.tasks[id]!['planned_date'] = null;
    await tasks.setDueDate(id, day);
    await open(tester, day: day);
    await tap(tester, openPlan);
    final box = tester.widget<RelicCheckbox>(find.byType(RelicCheckbox).first);
    expect((box.value, box.onChanged), (true, null));
  });

  group('ajakan mingguan', () {
    final sunday = addDays(monday, 6);
    final lastWeek = addDays(monday, -7);
    final notice = find.byType(ReviewNotice);
    final info = find.text('Boleh sekarang atau nanti malam.');
    final opening = find.text('Minggu baru dimulai!');
    final later = find.text('Nanti saja, langsung ke hari ini');
    // Akunnya sudah lama, jadi Review terbuka.
    // Rencanakan Hari Ini dianggap sudah tampil, supaya tidak terbuka sendiri.
    setUp(() {
      auth.signedUpAt = DateTime(2020);
      log.shown = true;
    });

    testWidgets('hari Minggu: ajakan hilang setelah direview', (tester) async {
      final id = tasks.seed('Laporan', day: sunday);
      // Minggu depan sudah direncanakan, tetapi reviewnya tetap diajak.
      await tasks.setWeekFocus(addDays(monday, 7), [id]);
      await open(tester, day: sunday);
      await tester.tap(notice);
      await tester.pumpAndSettle();
      expect(find.text('Review Minggu'), findsWidgets);
      // Keluar di tengah jalan belum dihitung sudah direview.
      await tap(tester, find.text('Lewati'));
      expect(notice, findsOneWidget);
      await tap(tester, openPlan);
      expect(info, findsOneWidget);
      await tap(tester, footer('Lanjut'));
      expect(info, findsNothing);
      await tap(tester, footer('Kembali'));
      await tap(tester, info);
      await tap(tester, footer('Lanjut'));
      await tap(tester, footer('Selesai'));
      expect(info, findsNothing);
      await tap(tester, find.text('Lewati'));
      expect(notice, findsNothing);
    });

    testWidgets('hari Minggu: digeser ke kiri atau ke kanan untuk menutup', (
      tester,
    ) async {
      for (final way in [-1.0, 1.0]) {
        await open(tester, day: sunday);
        // Belum cukup jauh: kembali ke tempatnya.
        await tester.drag(notice, Offset(60 * way, 0));
        await tester.pumpAndSettle();
        expect(notice, findsOneWidget);
        await tester.drag(notice, Offset(260 * way, 0));
        await tester.pumpAndSettle();
        expect(notice, findsNothing);
        // Yang ditutup hanya notifikasinya.
        await tap(tester, openPlan);
        expect(info, findsOneWidget);
      }
    });

    testWidgets('notifikasi menyingkir selama ada pesan "Tugas dihapus"', (
      tester,
    ) async {
      tasks.seed('Laporan', day: sunday);
      await open(tester, day: sunday);
      double shown() => tester
          .widget<AnimatedOpacity>(
            find.descendant(of: notice, matching: find.byType(AnimatedOpacity)),
          )
          .opacity;
      expect(shown(), 1);
      showUndoMessage(
        ScaffoldMessenger.of(tester.element(notice)),
        text: 'Tugas dihapus',
        undo: 'Urungkan',
        onUndo: () {},
      );
      await tester.pump();
      expect(shown(), 0);
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(shown(), 1);
    });

    testWidgets('tidak ada di hari Sabtu', (tester) async {
      await open(tester, day: addDays(monday, 5));
      expect(notice, findsNothing);
      await tap(tester, openPlan);
      expect(info, findsNothing);
      expect(find.text('Rencanakan minggu dulu'), findsOneWidget);
    });

    testWidgets('minggu yang sudah berisi tugas tidak diajak lagi', (
      tester,
    ) async {
      tasks.seed('Rapat', day: addDays(monday, 6));
      await open(tester, day: addDays(monday, 5));
      await tap(tester, openPlan);
      expect(find.text('Rencanakan minggu dulu'), findsNothing);
    });

    testWidgets('daftar hari Minggu: belum diajak review', (tester) async {
      auth.signedUpAt = sunday;
      await open(tester, day: sunday);
      expect(notice, findsNothing);
      auth.signedUpAt = addDays(monday, -1);
      await open(tester, day: monday);
      await tap(tester, openPlan);
      expect(opening, findsOneWidget);
      await tap(tester, footer('Rencanakan minggu ini'));
      expect(find.text('Rencanakan Minggu'), findsOneWidget);
    });

    testWidgets('Senin: hasil minggu lalu dan urutan langkahnya', (
      tester,
    ) async {
      for (var i = 0; i < 3; i++) {
        final id = tasks.seed('Selesai $i', day: lastWeek);
        await tasks.setDone(id, done: true);
        tasks.tasks[id]!['completed_at'] = lastWeek
            .add(const Duration(hours: 9))
            .toIso8601String();
      }
      tasks.seed('Tertinggal', day: lastWeek);
      await open(tester, day: monday);
      await tap(tester, openPlan);
      expect(
        find.text(
          'Minggu lalu kamu menyelesaikan 3 tugas, dan masih ada 1 yang '
          'tertinggal. Bereskan dulu, supaya tidak menumpuk.',
        ),
        findsOneWidget,
      );
      expect(find.text('minggu lalu'), findsOneWidget);
      expect(find.text('minggu ini'), findsOneWidget);
      expect(find.text('hari ini'), findsOneWidget);

      // Boleh dilewati, dan tidak muncul lagi di tengah langkah.
      await tap(tester, later);
      expect(opening, findsNothing);
      expect(find.text('Bereskan sisa kemarin'), findsOneWidget);
    });

    testWidgets('Senin: sisa yang dibereskan di Review tidak ditanya lagi', (
      tester,
    ) async {
      final left = tasks.seed('Tertinggal', day: lastWeek);
      final focus = tasks.seed('Laporan', day: monday);
      await tasks.setWeekFocus(monday, [focus]);
      await open(tester, day: monday);
      await tap(tester, openPlan);
      // Minggu ini sudah direncanakan, jadi langkahnya tinggal dua.
      expect(find.text('minggu ini'), findsNothing);
      await tap(tester, footer('Mulai review'));
      await tap(tester, footer('Lanjut'));
      await tap(tester, find.widgetWithText(RelicChip, 'Hapus'));
      await tap(tester, footer('Lanjut'));
      await tap(tester, footer('Selesai'));

      expect(tasks.tasks.containsKey(left), isFalse);
      expect(opening, findsNothing);
      expect(question, findsOneWidget);
    });

    testWidgets('Senin: setelah Review, ajakannya berganti ke rencana', (
      tester,
    ) async {
      await open(tester, day: monday);
      await tap(tester, openPlan);
      await tap(tester, footer('Mulai review'));
      expect(find.text('Review Minggu'), findsWidgets);
      await tap(tester, find.text('Lewati'));
      expect(footer('Mulai review'), findsOneWidget);

      reviews.reviewed[lastWeek] = monday;
      await reviews.finish(lastWeek);
      await tester.pumpAndSettle();
      expect(opening, findsOneWidget);
      expect(find.text('minggu lalu'), findsNothing);
      expect(footer('Rencanakan minggu ini'), findsOneWidget);
    });

    testWidgets('Senin: hasil akhir kalau ada yang selesai setelah review', (
      tester,
    ) async {
      final sundayBefore = addDays(monday, -1);
      final id = tasks.seed('Laporan', day: sundayBefore);
      await tasks.setDone(id, done: true);
      final evening = sundayBefore.add(const Duration(hours: 20));
      tasks.tasks[id]!['completed_at'] = evening.toIso8601String();
      final result = find.text('Minggu lalu: 1 tugas selesai');
      final sentence = find.textContaining(
        'Minggu lalu kamu menyelesaikan 1 tugas.',
      );

      reviews.reviewed[lastWeek] = evening.add(const Duration(hours: 1));
      await open(tester, day: monday);
      await tap(tester, openPlan);
      expect(opening, findsOneWidget);
      expect(sentence, findsNothing);

      // Tampil di halaman pembuka, jadi tidak diulang di langkah pertama.
      reviews.reviewed[lastWeek] = evening.add(const Duration(hours: -9));
      await open(tester, day: monday);
      await tap(tester, openPlan);
      expect(sentence, findsOneWidget);
      await tap(tester, later);
      expect(result, findsNothing);

      // Tanpa halaman pembuka: satu baris di langkah pertama.
      final focus = tasks.seed('Belanja', day: monday);
      await tasks.setWeekFocus(monday, [focus]);
      await open(tester, day: monday);
      await tap(tester, openPlan);
      expect(opening, findsNothing);
      await tap(tester, result);
      expect(find.text('Ini yang sudah kamu bereskan'), findsOneWidget);
    });

    testWidgets('Senin setelah direview: langsung merencanakan', (
      tester,
    ) async {
      reviews.reviewed[lastWeek] = monday;
      await questlines.create(
        QuestlineDraft()
          ..name = 'Skripsi'
          ..sections = [DraftSection('Bab 1')..tasks.add(DraftTask('Judul'))],
      );
      await open(tester, day: monday);
      await tap(tester, openPlan);
      await tap(tester, footer('Rencanakan minggu ini'));
      expect(find.text('Rencanakan Minggu'), findsOneWidget);
      await tap(tester, find.text('Skripsi: Bab 1'));
      await tap(tester, footer('Lanjut'));
      await tap(tester, footer('Simpan rencana'));

      // Kembali ke rencana hari, dan langkah questline-nya ikut ditawarkan.
      expect(question, findsOneWidget);
      expect(opening, findsNothing);
      expect(find.text('Judul'), findsOneWidget);
    });
  });

  for (final locale in const [Locale('id'), Locale('en')]) {
    testWidgets('huruf sangat besar di HP kecil tidak meluap ($locale)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final id = locale.languageCode == 'id';
      tasks
        ..seed('Balas email dosen pembimbing', day: addDays(monday, -2))
        ..seed('Kirim laporan mingguan', day: monday);
      auth.signedUpAt = DateTime(2020);
      await open(
        tester,
        day: monday,
        size: const Size(360, 740),
        locale: locale,
      );
      // Rencananya terbuka sendiri, mulai dari halaman pembuka hari Senin.
      expect(tester.takeException(), isNull);
      await tap(
        tester,
        find.text(
          id ? 'Nanti saja, langsung ke hari ini' : 'Not now, go to today',
        ),
      );
      for (var step = 0; step < 3; step++) {
        await tester.drag(
          find.byType(CustomScrollView).last,
          const Offset(0, -900),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          footer(
            step == 2
                ? (id ? 'Mulai hari ini' : 'Start the day')
                : (id ? 'Lanjut' : 'Next'),
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(find.byType(RelicChip), findsNothing);
    });
  }
}
