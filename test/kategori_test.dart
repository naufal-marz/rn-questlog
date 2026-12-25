import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:powersync/powersync.dart';
import 'package:rn_questlog/app.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/core/sync/sync_service.dart';
import 'package:rn_questlog/core/widgets/relic_button.dart';
import 'package:rn_questlog/features/akun/auth_repository.dart';
import 'package:rn_questlog/features/kategori/category.dart';
import 'package:rn_questlog/features/kategori/category_repository.dart';
import 'package:rn_questlog/features/tugas/task_repository.dart';

import 'fake_auth.dart';
import 'fake_sync.dart';
import 'fake_tasks.dart';

void main() {
  group('Database kategori', () {
    late Directory folder;
    late PowerSyncDatabase db;
    late CategoryRepository categories;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('questlog-tes');
      db = PowerSyncDatabase(schema: appSchema, path: '${folder.path}/tes.db');
      await db.initialize();
      categories = CategoryRepository(db, 'akun-tes');
      for (final (id, key, questClass) in [
        ('k1', 'study', 'scholar'),
        ('k2', 'work', 'warrior'),
      ]) {
        await db.execute(
          'INSERT INTO categories (id, user_id, default_key, class) '
          'VALUES (?, ?, ?, ?)',
          [id, 'akun-tes', key, questClass],
        );
      }
    });

    tearDown(() async {
      await db.close();
      await folder.delete(recursive: true);
    });

    test('menambah dan mengubah kategori sendiri', () async {
      await categories.add(' Organisasi ', QuestClass.warrior);
      var own = (await categories.watchAll().first).last;
      expect((own.name, own.questClass), ('Organisasi', QuestClass.warrior));

      await categories.edit(own.id, 'Panitia', QuestClass.scholar);
      own = (await categories.watchAll().first).last;
      expect((own.name, own.questClass), ('Panitia', QuestClass.scholar));
    });

    test('isi kategori yang dihapus pindah sesuai class-nya', () async {
      await categories.add('Organisasi', QuestClass.warrior);
      final own = (await categories.watchAll().first).last;
      final tasks = TaskRepository(db, 'akun-tes');
      await tasks.add('Rapat', categoryId: own.id);
      await tasks.add('Belajar', categoryId: 'k1');
      await db.execute(
        'INSERT INTO questlines (id, category_id) VALUES (?, ?)',
        ['q', own.id],
      );
      await db.execute('INSERT INTO habits (id, category_id) VALUES (?, ?)', [
        'h',
        own.id,
      ]);

      await categories.delete(own.id);
      expect((await categories.watchAll().first).length, 2);
      expect(
        {
          for (final task in await tasks.watchAll().first)
            task.title: task.categoryId,
        },
        {'Rapat': 'k2', 'Belajar': 'k1'},
      );
      for (final table in ['questlines', 'habits']) {
        final row = await db.get('SELECT category_id FROM $table');
        expect(row['category_id'], 'k2');
      }
    });

    test('kategori bawaan tidak bisa diubah atau dihapus', () async {
      await categories.edit('k1', 'Lain', QuestClass.druid);
      await categories.delete('k1');
      final first = (await categories.watchAll().first).first;
      expect((first.id, first.questClass), ('k1', QuestClass.scholar));
    });
  });

  testWidgets('layar Kategori: tambah, ubah, lalu hapus', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = [const Locale('id')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final categories = _FakeCategories();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuth(isSignedIn: true)),
          syncServiceProvider.overrideWith((ref) => FakeSync()),
          taskRepositoryProvider.overrideWith((ref) => FakeTasks()),
          categoryRepositoryProvider.overrideWith((ref) => categories),
        ],
        child: const QuestLogApp(),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Karakter').last);
    await tap(find.widgetWithText(RelicButton, 'Kategori'));
    expect(find.text('Class Scholar'), findsOneWidget);

    await tap(find.text('Tambah kategori'));
    await tester.enterText(find.byType(TextField), 'Organisasi');
    await tap(find.widgetWithText(RelicChip, 'Warrior'));
    await tap(find.widgetWithText(RelicButton, 'Tambah kategori'));
    expect(find.text('Organisasi'), findsOneWidget);
    expect(find.text('Class Warrior'), findsNWidgets(2));

    await tap(find.text('Organisasi'));
    await tap(find.text('Ubah kategori'));
    await tester.enterText(find.byType(TextField), 'Panitia');
    await tap(find.widgetWithText(RelicButton, 'Simpan'));
    expect(find.text('Panitia'), findsOneWidget);

    await tap(find.text('Panitia'));
    await tap(find.text('Hapus kategori'));
    expect(find.textContaining('pindah ke Kerja'), findsOneWidget);
    await tap(find.widgetWithText(RelicButton, 'Hapus kategori'));
    expect(find.text('Panitia'), findsNothing);
  });
}

class _FakeCategories implements CategoryRepository {
  final _all = <Category>[
    const Category(
      id: 'k1',
      defaultKey: 'study',
      questClass: QuestClass.scholar,
    ),
    const Category(
      id: 'k2',
      defaultKey: 'work',
      questClass: QuestClass.warrior,
    ),
  ];
  final _changed = StreamController<void>.broadcast();

  @override
  Stream<List<Category>> watchAll() async* {
    yield [..._all];
    yield* _changed.stream.map((_) => [..._all]);
  }

  @override
  Future<void> add(String name, QuestClass questClass) async {
    _all.add(Category(id: name, name: name, questClass: questClass));
    _changed.add(null);
  }

  @override
  Future<void> edit(String id, String name, QuestClass questClass) async {
    await delete(id);
    await add(name, questClass);
  }

  @override
  Future<void> delete(String id) async {
    _all.removeWhere((category) => category.id == id);
    _changed.add(null);
  }
}
