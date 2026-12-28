import 'package:flutter_test/flutter_test.dart';
import 'package:rn_questlog/core/database/schema.dart';
import 'package:rn_questlog/features/questline/questline.dart';
import 'package:rn_questlog/features/tugas/task.dart';

const _time = '2026-12-28T03:00:00Z';

void main() {
  test('database di perangkat punya kolom tahap 10', () {
    List<String> columns(String name) => [
      for (final column
          in appSchema.tables.firstWhere((t) => t.name == name).columns)
        column.name,
    ];

    expect(columns('tasks'), contains('missed_at'));
    expect(columns('questlines'), contains('icon'));
  });

  test('tugas terlewat dibaca dari kolom missed_at', () {
    expect(Task.fromRow({'id': 'a'}).isMissed, isFalse);
    expect(Task.fromRow({'id': 'a', 'missed_at': _time}).isMissed, isTrue);
  });

  test('tugas yang sudah selesai tidak dianggap terlewat', () {
    final task = Task.fromRow({
      'id': 'a',
      'missed_at': _time,
      'completed_at': _time,
    });

    expect(task.isDone, isTrue);
    expect(task.isMissed, isFalse);
  });

  test('ikon questline boleh kosong', () {
    expect(Questline.fromRow({'id': 'q'}, const []).icon, isNull);
    expect(
      Questline.fromRow({'id': 'q', 'icon': 'book'}, const []).icon,
      'book',
    );
  });
}
