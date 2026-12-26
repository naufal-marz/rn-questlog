import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/time/current_day.dart';
import 'package:rn_questlog/core/time/dates.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/cari/search_result.dart';
import 'package:rn_questlog/features/karakter/xp_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/papan/paket_persiapan_screen.dart';
import 'package:rn_questlog/features/papan/quest_pack.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

class _FixedDay extends CurrentDay {
  _FixedDay(this.day);

  final DateTime day;

  @override
  DateTime build() => day;
}

void main() {
  final monday = mondayOf(today());
  final wednesday = addDays(monday, 2);

  test('hari mulai mengikuti minggu yang dilihat, tidak pernah lewat', () {
    final [exam, _, weekend] = prepPacks;
    final next = addDays(monday, 7);
    expect(suggestedStart(exam, monday, wednesday), next);
    expect(suggestedStart(exam, monday, monday), monday);
    expect(
      suggestedStart(exam, addDays(monday, 21), wednesday),
      addDays(monday, 21),
    );
    expect(suggestedStart(exam, addDays(monday, -7), wednesday), next);
    expect(suggestedStart(weekend, monday, wednesday), addDays(monday, 5));
    expect(
      suggestedStart(weekend, monday, addDays(monday, 6)),
      addDays(monday, 12),
    );
  });

  test('kata yang dicari ditandai', () {
    expect(markWords('Revisi Bab 1', ['bab']), [
      ('Revisi ', false),
      ('Bab', true),
      (' 1', false),
    ]);
    expect(markWords('babak', ['bab', 'ba']), [('baba', true), ('k', false)]);
    expect(markWords('Laporan', const []), [('Laporan', false)]);
    expect(markWords('', ['x']), isEmpty);
  });

  late FakeTasks tasks;

  Future<void> open(
    WidgetTester tester, {
    double text = 1,
    QuestClass? playerClass,
  }) async {
    debugPhoneDesign = true;
    addTearDown(() => debugPhoneDesign = null);
    tasks = FakeTasks();
    tester.view.physicalSize = const Size(390, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuth(isSignedIn: true)),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => tasks),
          playerClassProvider.overrideWithValue(playerClass),
          categoriesProvider.overrideWith(
            (ref) => Stream.value(const [
              Category(
                id: 'k1',
                defaultKey: 'study',
                questClass: QuestClass.scholar,
              ),
              Category(id: 'k2', defaultKey: 'health'),
            ]),
          ),
          devicePreferencesProvider.overrideWithValue(DevicePreferences()),
          currentDayProvider.overrideWith(() => _FixedDay(wednesday)),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('mengambil quest campuran dari dua paket', (tester) async {
    await open(tester);
    await tap(tester, find.text('Ambil dari Papan Quest'));
    final take = find.widgetWithText(RelicButton, 'Ambil 0 quest');
    expect(tester.widget<RelicButton>(take).onPressed, isNull);

    await tap(tester, find.text('Jalan kaki 15 menit'));
    await tap(tester, find.text('Baca 5 halaman'));
    await tap(tester, find.text('Baca 5 halaman'));
    await tap(tester, find.text('Teman Belajar'));
    await tap(tester, find.text('Kerjakan 5 soal latihan'));
    expect(find.text('+20 XP'), findsOneWidget);
    await tap(tester, find.text('Ambil 2 quest'));

    expect(find.text('2 quest ditambahkan'), findsOneWidget);
    expect(find.text('Papan Quest'), findsNothing);
    final [walk, practice] = tasks.all;
    expect(walk.title, 'Jalan kaki 15 menit');
    expect(walk.plannedDate, wednesday);
    expect(walk.categoryId, 'k2');
    expect(practice.categoryId, 'k1');
  });

  testWidgets('XP quest sudah termasuk bonus class', (tester) async {
    await open(tester, playerClass: QuestClass.scholar);
    await tap(tester, find.text('Ambil dari Papan Quest'));
    await tap(tester, find.text('Jalan kaki 15 menit'));
    await tap(tester, find.text('Teman Belajar'));
    await tap(tester, find.text('Kerjakan 5 soal latihan'));
    // 10 dari kategori lain, dan 12 dari kategori Scholar.
    expect(find.text('+22 XP'), findsOneWidget);
    expect(find.text('+12 XP'), findsWidgets);
  });

  testWidgets('Paket Persiapan tersebar mulai Senin depan', (tester) async {
    await open(tester);
    await tap(tester, find.text('Weekly').last);
    await tap(tester, find.byTooltip('Paket Persiapan'));
    await tap(tester, find.text('Buat ringkasan tiap bab'));
    await tap(tester, find.text('Tambahkan 4 quest'));

    expect(
      [for (final task in tasks.all) task.plannedDate],
      [
        for (final day in [7, 9, 10, 11]) addDays(monday, day),
      ],
    );
    // Weekly langsung menampilkan minggu itu.
    expect(find.text('Kumpulkan catatan kuliah'), findsOneWidget);
  });

  testWidgets('muat dengan huruf besar', (tester) async {
    await open(tester, text: 2);
    await tap(tester, find.text('Ambil dari Papan Quest'));
    await tap(tester, find.text('Baca 5 halaman'));
    await tap(tester, find.byTooltip('Kembali'));
    await tap(tester, find.text('Weekly').last);
    await tap(tester, find.byTooltip('Paket Persiapan'));
    await tap(tester, find.text('Akhir Pekan'));
    expect(tester.takeException(), isNull);
  });
}
