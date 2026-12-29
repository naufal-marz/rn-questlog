import 'package:powersync/powersync.dart';

/// Bentuk database di perangkat. Isinya mengikuti tabel di Supabase
/// (`supabase/migrations`), jadi kolom baru harus ditambahkan di kedua tempat.
///
/// SQLite hanya mengenal teks dan angka: tanggal disimpan sebagai teks, dan
/// kolom `id` dibuat otomatis oleh PowerSync.
const appSchema = Schema([
  Table('profiles', [
    Column.text('character_name'),
    Column.text('class'),
    Column.text('seen_hints'),
    Column.text('map_friend_at'),
    ..._timestamps,
  ]),
  Table('categories', [
    Column.text('user_id'),
    Column.text('name'),
    Column.text('default_key'),
    Column.text('class'),
    ..._timestamps,
  ]),
  Table('questlines', [
    Column.text('user_id'),
    Column.text('name'),
    Column.text('goal'),
    Column.text('shape'),
    Column.text('category_id'),
    Column.text('due_date'),
    Column.text('focus_week'),
    Column.text('completed_at'),
    Column.text('icon'),
    ..._timestamps,
  ]),
  Table('questline_sections', [
    Column.text('user_id'),
    Column.text('questline_id'),
    Column.text('name'),
    Column.integer('position'),
    ..._timestamps,
  ]),
  Table('tasks', [
    Column.text('user_id'),
    Column.text('title'),
    Column.text('notes'),
    Column.text('planned_date'),
    Column.text('planned_week'),
    Column.text('due_date'),
    Column.text('priority'),
    Column.text('difficulty'),
    Column.text('category_id'),
    Column.text('questline_id'),
    Column.text('section_id'),
    Column.integer('position'),
    Column.text('focus_date'),
    Column.integer('focus_order'),
    Column.text('focus_week'),
    Column.integer('reschedule_count'),
    Column.text('completed_at'),
    Column.text('missed_at'),
    ..._timestamps,
  ]),
  Table('subtasks', [
    Column.text('user_id'),
    Column.text('task_id'),
    Column.text('title'),
    Column.integer('position'),
    Column.text('completed_at'),
    ..._timestamps,
  ]),
  Table('habits', [
    Column.text('user_id'),
    Column.text('name'),
    Column.text('icon'),
    Column.text('type'),
    Column.text('category_id'),
    Column.text('schedule_days'),
    Column.text('start_date'),
    ..._timestamps,
  ]),
  Table('habit_logs', [
    Column.text('user_id'),
    Column.text('habit_id'),
    Column.text('log_date'),
    Column.text('value'),
    ..._timestamps,
  ]),
  Table('xp_events', [
    Column.text('user_id'),
    Column.text('source_type'),
    Column.text('source_id'),
    Column.integer('amount'),
    Column.text('earned_on'),
    ..._timestamps,
  ]),
  Table('daily_logs', [
    Column.text('user_id'),
    Column.text('log_date'),
    Column.text('plan_shown_at'),
    ..._timestamps,
  ]),
]);

const _timestamps = [Column.text('created_at'), Column.text('updated_at')];
