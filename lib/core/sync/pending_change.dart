import 'dart:convert';

import 'package:sqlite_async/sqlite_async.dart' show SqliteReadContext;

enum ChangeKind { added, edited, done, removed }

/// Satu hal yang diubah pengguna dan belum sampai di server. Beberapa perubahan
/// pada hal yang sama, misalnya tugas dan sub-tugasnya, dihitung satu.
class PendingChange {
  const PendingChange(this.table, this.kind, {this.name, this.value});

  /// Nama tabelnya di database.
  final String table;
  final ChangeKind kind;

  /// Nama tugas, habit, dan seterusnya. Kosong kalau sudah dihapus.
  final String? name;

  /// Isi pentingnya: class yang dipilih, atau `plus` dan `minus` untuk habit.
  final String? value;
}

/// Perubahan yang menunggu dikirim, yang terbaru dulu. [changes] hanya berisi
/// beberapa yang teratas, sedangkan [count] menghitung semuanya.
typedef PendingChanges = ({int count, List<PendingChange> changes});

class _Group {
  var added = false;
  var removed = false;
  final fields = <String, Object?>{};
}

/// Bagian dari sesuatu yang lebih besar, dan kolom yang menunjuk ke sana.
const _parts = {
  'subtasks': ('tasks', 'task_id'),
  'questline_sections': ('questlines', 'questline_id'),
};

const _nameColumns = {
  'tasks': 'title',
  'habits': 'name',
  'questlines': 'name',
  'categories': 'name',
};

/// Membaca antrean kirim PowerSync (`ps_crud`).
///
/// XP dan catatan harian tidak disebut sendiri, karena ikut dengan tugas atau
/// habitnya. Kecuali bonus Review Minggu, yang memang berdiri sendiri.
Future<PendingChanges> readPendingChanges(
  SqliteReadContext db, {
  int names = 5,
}) async {
  final groups = <(String, String), _Group>{};
  var unknownParent = false;
  for (final row in await db.getAll('SELECT data FROM ps_crud ORDER BY id')) {
    final change = jsonDecode(row['data'] as String) as Map<String, Object?>;
    final op = change['op'];
    var table = change['type']! as String;
    var id = change['id']! as String;
    var fields = (change['data'] as Map<String, Object?>?) ?? const {};
    if (table == 'daily_logs') continue;
    if (table == 'xp_events' && fields['source_type'] != 'weekly_review') {
      continue;
    }
    final part = _parts[table];
    if (part case (final parent, final column)) {
      final found =
          fields[column] ??
          (await db.getOptional('SELECT $column FROM $table WHERE id = ?', [
            id,
          ]))?[column];
      if (found is! String) {
        unknownParent = true;
        continue;
      }
      (table, id, fields) = (parent, found, const {});
    }
    // Dimasukkan ulang, supaya urutannya mengikuti perubahan terakhir.
    final group = groups.remove((table, id)) ?? _Group();
    groups[(table, id)] = group;
    if (part == null) {
      if (op == 'PUT') group.added = true;
      group.removed = op == 'DELETE';
    }
    group.fields.addAll(fields);
  }
  // Dibuat lalu dihapus lagi: tidak ada yang hilang kalau tidak terkirim.
  groups.removeWhere((_, group) => group.added && group.removed);

  final latest = groups.entries.toList().reversed;
  final changes = [
    for (final MapEntry(key: (table, id), value: group) in latest.take(names))
      await _describe(db, table, id, group),
  ];
  if (changes.isEmpty && unknownParent) {
    return (count: 1, changes: const [PendingChange('', ChangeKind.edited)]);
  }
  return (count: groups.length, changes: changes);
}

Future<PendingChange> _describe(
  SqliteReadContext db,
  String table,
  String id,
  _Group group,
) async {
  Future<String?> read(String sql) async =>
      (await db.getOptional(sql, [id]))?['name'] as String?;

  final kind = group.removed
      ? ChangeKind.removed
      : group.added
      ? ChangeKind.added
      : group.fields['completed_at'] != null
      ? ChangeKind.done
      : ChangeKind.edited;
  final name = switch (table) {
    'habit_logs' => await read(
      'SELECT h.name FROM habit_logs l JOIN habits h ON h.id = l.habit_id '
      'WHERE l.id = ?',
    ),
    _ => switch (_nameColumns[table]) {
      final column? => await read(
        'SELECT $column AS name FROM $table WHERE id = ?',
      ),
      null => null,
    },
  };
  return PendingChange(
    table,
    kind,
    name: name,
    value: (group.fields['class'] ?? group.fields['value']) as String?,
  );
}
