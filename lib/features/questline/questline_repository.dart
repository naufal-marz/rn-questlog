import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:powersync/powersync.dart';

import '../../core/sync/sync_service.dart';
import '../../core/time/dates.dart';
import '../tugas/task_repository.dart';
import 'questline.dart';
import 'questline_view.dart';

/// Membaca dan mengubah questline di database perangkat, sama seperti
/// [TaskRepository]: tidak pernah menunggu internet.
class QuestlineRepository {
  QuestlineRepository(this._db, this._userId);

  final PowerSyncDatabase _db;
  final String _userId;

  Stream<List<Questline>> watchAll() => _db
      .watch(
        'SELECT q.*, s.id AS section_id, s.name AS section_name '
        'FROM questlines q '
        'LEFT JOIN questline_sections s ON s.questline_id = q.id '
        'ORDER BY q.created_at, q.id, s.position, s.created_at, s.id',
      )
      .map((rows) {
        final byId = <String, (Map<String, Object?>, List<QuestlineSection>)>{};
        for (final row in rows) {
          final (_, sections) = byId.putIfAbsent(
            row['id'] as String,
            () => (row, []),
          );
          if (row['section_id'] case final String id) {
            sections.add(
              QuestlineSection(
                id: id,
                name: row['section_name'] as String? ?? '',
              ),
            );
          }
        }
        return [
          for (final (row, sections) in byId.values)
            Questline.fromRow(row, sections),
        ];
      });

  /// Menyimpan questline, milestone, dan tugasnya sekaligus. Hasilnya ID
  /// questline yang baru.
  Future<String> create(QuestlineDraft draft) =>
      _db.writeTransaction((tx) async {
        final id = uuid.v4();
        final now = _now();
        await tx.execute(
          'INSERT INTO questlines (id, user_id, name, goal, shape, '
          'category_id, due_date, created_at, icon) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [
            id,
            _userId,
            draft.name.trim(),
            _text(draft.goal),
            draft.shape.name,
            draft.categoryId,
            _date(draft.dueDate),
            now,
            draft.icon,
          ],
        );
        var position = 0;
        for (final (index, section) in draft.sections.indexed) {
          final sectionId = uuid.v4();
          await tx.execute(
            'INSERT INTO questline_sections (id, user_id, questline_id, name, '
            'position, created_at) VALUES (?, ?, ?, ?, ?, ?)',
            [sectionId, _userId, id, section.name.trim(), index, now],
          );
          for (final task in section.tasks) {
            await tx.execute(
              'INSERT INTO tasks (id, user_id, title, due_date, category_id, '
              'difficulty, questline_id, section_id, position, '
              'reschedule_count, created_at) '
              'VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)',
              [
                _userId,
                task.title.trim(),
                _date(task.dueDate),
                draft.categoryId,
                task.difficulty.name,
                id,
                sectionId,
                position++,
                now,
              ],
            );
          }
        }
        return id;
      });

  /// Kalau kategorinya diganti, tugas yang tanpa kategori atau masih memakai
  /// kategori lama ikut berganti. Yang sudah diganti sendiri dibiarkan.
  Future<void> edit(
    String id, {
    required String name,
    required String goal,
    required String? categoryId,
    required DateTime? dueDate,
    required String? icon,
  }) => _db.writeTransaction((tx) async {
    final old = await tx.getOptional(
      'SELECT category_id FROM questlines WHERE id = ?',
      [id],
    );
    if (old == null) return;
    await tx.execute(
      'UPDATE questlines SET name = ?, goal = ?, category_id = ?, '
      'due_date = ?, icon = ? WHERE id = ?',
      [name.trim(), _text(goal), categoryId, _date(dueDate), icon, id],
    );
    final before = old['category_id'];
    if (before == categoryId) return;
    await tx.execute(
      'UPDATE tasks SET category_id = ? WHERE questline_id = ? '
      'AND (category_id IS NULL OR category_id = ?) AND category_id IS NOT ?',
      [categoryId, id, before, categoryId],
    );
  });

  Future<void> setDone(String id, {required bool done}) => _db.execute(
    'UPDATE questlines SET completed_at = ? WHERE id = ?',
    [done ? _now() : null, id],
  );

  /// Isinya ikut dihapus di sini, karena database di perangkat tidak
  /// menghapus data turunannya sendiri seperti di server.
  Future<void> delete(String id) => _db.writeTransaction((tx) async {
    await tx.execute(
      'DELETE FROM subtasks WHERE task_id IN '
      '(SELECT id FROM tasks WHERE questline_id = ?)',
      [id],
    );
    await tx.execute('DELETE FROM tasks WHERE questline_id = ?', [id]);
    await tx.execute('DELETE FROM questline_sections WHERE questline_id = ?', [
      id,
    ]);
    await tx.execute('DELETE FROM questlines WHERE id = ?', [id]);
  });

  Future<void> addSection(String questlineId, String name) => _db.execute(
    'INSERT INTO questline_sections (id, user_id, questline_id, name, '
    'position, created_at) '
    'SELECT uuid(), ?, ?, ?, coalesce(max(position), -1) + 1, ? '
    'FROM questline_sections WHERE questline_id = ?',
    [_userId, questlineId, name.trim(), _now(), questlineId],
  );

  Future<void> renameSection(String id, String name) => _db.execute(
    'UPDATE questline_sections SET name = ? WHERE id = ?',
    [name.trim(), id],
  );

  /// [ids] adalah urutan barunya.
  Future<void> reorderSections(List<String> ids) =>
      _db.writeTransaction((tx) async {
        for (final (position, id) in ids.indexed) {
          await tx.execute(
            'UPDATE questline_sections SET position = ? '
            'WHERE id = ? AND position <> ?',
            [position, id, position],
          );
        }
      });

  Future<void> deleteSection(String id) => _db.writeTransaction((tx) async {
    await tx.execute(
      'DELETE FROM subtasks WHERE task_id IN '
      '(SELECT id FROM tasks WHERE section_id = ?)',
      [id],
    );
    await tx.execute('DELETE FROM tasks WHERE section_id = ?', [id]);
    await tx.execute('DELETE FROM questline_sections WHERE id = ?', [id]);
  });

  static String? _text(String text) => text.trim().isEmpty ? null : text.trim();

  static String? _date(DateTime? day) => day == null ? null : toIsoDate(day);

  static String _now() => DateTime.now().toUtc().toIso8601String();
}

final questlineRepositoryProvider = FutureProvider<QuestlineRepository>((
  ref,
) async {
  final userId = ref.watch(sessionProvider)?.userId;
  final service = await ref.watch(syncServiceProvider.future);
  return QuestlineRepository(service.db, userId!);
}, retry: (_, _) => null);

final questlinesProvider = StreamProvider.autoDispose<List<Questline>>((
  ref,
) async* {
  final repository = await ref.watch(questlineRepositoryProvider.future);
  yield* repository.watchAll();
});

/// Semua questline beserta tugasnya. Kosong selama masih dimuat.
final questlineViewsProvider = Provider.autoDispose<List<QuestlineView>?>((
  ref,
) {
  final questlines = ref.watch(questlinesProvider).value;
  final tasks = ref.watch(tasksProvider).value;
  if (questlines == null || tasks == null) return null;
  return questlineViews(questlines, tasks);
});
