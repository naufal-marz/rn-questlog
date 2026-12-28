import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/device/device_preferences.dart';
import 'package:rn_questlog/core/device/phone_design.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/cari/search_result.dart';
import 'package:rn_questlog/features/cari/task_search.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/questline/questline_repository.dart';
import 'package:rn_questlog/features/tugas/task.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_questlines.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

void main() {
  group('Pencarian', () {
    const tasks = [
      Task(id: 'a', title: 'Revisi bab 1', categoryId: 'k1'),
      Task(id: 'b', title: 'Kirim laporan', priority: Priority.high),
      Task(
        id: 'c',
        title: 'Bab 1: kerangka',
        completedAt: '2026-12-01T03:00:00Z',
        questlineId: 'q',
      ),
    ];
    List<String> find(TaskSearch search) => [
      for (final task in tasks)
        if (search.matches(task)) task.id,
    ];

    test('semua kata harus ada, urutannya bebas', () {
      expect(find(const TaskSearch(text: ' BAB  revisi ')), ['a']);
      expect(find(const TaskSearch(text: 'bab')), ['a', 'c']);
      expect(find(const TaskSearch(text: 'bab laporan')), isEmpty);
    });

    test('filter digabung dengan kata', () {
      const bab = TaskSearch(text: 'bab');
      expect(find(bab.withStatus(TaskStatus.done)), ['c']);
      expect(find(bab.withStatus(TaskStatus.open)), ['a']);
      expect(find(bab.withCategory('k1').withStatus(TaskStatus.done)), isEmpty);
      expect(find(const TaskSearch().withPriority(Priority.high)), ['b']);
      expect(find(const TaskSearch().withQuestline('q')), ['c']);
      expect(
        bab.withStatus(TaskStatus.done).withStatus(null).hasFilter,
        isFalse,
      );
    });

    test('tanggal terdekat di atas, tanpa tanggal di bawah', () {
      final results = const TaskSearch(text: 'x').results([
        const Task(id: '1', title: 'x'),
        Task(id: '2', title: 'x', dueDate: DateTime(2027, 1, 3)),
        Task(id: '3', title: 'x', plannedDate: DateTime(2027, 1, 2)),
        const Task(id: '4', title: 'x', completedAt: '2026-12-01'),
        const Task(id: '5', title: 'x', completedAt: '2026-12-02'),
      ]);
      expect([for (final task in results.open) task.id], ['3', '2', '1']);
      expect([for (final task in results.done) task.id], ['5', '4']);
    });
  });

  group('Layar Cari', () {
    late FakeTasks tasks;

    Future<void> open(WidgetTester tester, {double text = 1}) async {
      debugPhoneDesign = true;
      addTearDown(() => debugPhoneDesign = null);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.localesTestValue = [const Locale('id')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tasks = FakeTasks()
        ..seed('Revisi bab 1')
        ..seed('Kumpul bab 1')
        ..seed('Cuci motor');
      await tasks.setCategory('t0', 'k1');
      await tasks.setDone('t1', done: true);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(
              FakeAuth(isSignedIn: true),
            ),
            syncServiceProvider.overrideWith((ref) => FakeSync()),
            taskRepositoryProvider.overrideWith((ref) => tasks),
            questlineRepositoryProvider.overrideWith(
              (ref) => FakeQuestlines(tasks),
            ),
            devicePreferencesProvider.overrideWithValue(DevicePreferences()),
            categoriesProvider.overrideWith(
              (ref) => Stream.value(const [
                Category(id: 'k1', defaultKey: 'study'),
                Category(id: 'k2', defaultKey: 'work'),
              ]),
            ),
          ],
          child: const QuestLogApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cari').first);
      await tester.pumpAndSettle();
    }

    Finder card(String title) => find.widgetWithText(SearchResultCard, title);
    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    testWidgets('mencari, membuka hasil, dan mengingat katanya', (
      tester,
    ) async {
      await open(tester);
      expect(find.byType(SearchResultCard), findsNothing);
      await tester.enterText(find.byType(TextField), 'bab');
      await tester.pumpAndSettle();
      expect(card('Revisi bab 1'), findsOneWidget);
      expect(card('Kumpul bab 1'), findsOneWidget);
      expect(card('Cuci motor'), findsNothing);

      await tap(tester, card('Revisi bab 1'));
      expect(find.byTooltip('Hapus tugas'), findsOneWidget);
      await tap(tester, find.widgetWithText(RelicButton, 'Simpan'));

      await tap(tester, find.byTooltip('Hapus pencarian'));
      expect(find.byType(SearchResultCard), findsNothing);
      await tap(tester, find.widgetWithText(RelicChip, 'bab'));
      expect(card('Revisi bab 1'), findsOneWidget);
      await tap(tester, find.text('Hapus'));
      expect(find.widgetWithText(RelicChip, 'bab'), findsNothing);
    });

    testWidgets('filter tampil di tombolnya dan bisa dihapus', (tester) async {
      await open(tester);
      await tap(tester, find.widgetWithText(RelicChip, 'Status'));
      await tap(tester, find.widgetWithText(RelicChip, 'Selesai'));
      expect(card('Kumpul bab 1'), findsOneWidget);
      expect(card('Revisi bab 1'), findsNothing);
      await tap(tester, find.widgetWithText(RelicChip, 'Kategori'));
      await tap(tester, find.widgetWithText(RelicChip, 'Kuliah'));
      expect(find.text('Tidak ketemu'), findsOneWidget);
      await tap(tester, find.widgetWithText(RelicButton, 'Hapus filter'));
      expect(find.widgetWithText(RelicChip, 'Status'), findsOneWidget);
      expect(find.widgetWithText(RelicChip, 'Kategori'), findsOneWidget);
    });

    testWidgets('tetap rapi dengan huruf besar', (tester) async {
      await open(tester, text: 2);
      await tester.enterText(find.byType(TextField), 'bab');
      await tester.pumpAndSettle();
      expect(card('Revisi bab 1'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'tidak ada');
      await tester.pumpAndSettle();
      expect(find.text('Tidak ketemu'), findsOneWidget);
    });
  });
}
