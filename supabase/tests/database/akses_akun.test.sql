-- Tes otomatis database. Jalankan dengan: npx supabase test db
-- Semua data di sini dibatalkan lagi di akhir (rollback).
begin;
create extension if not exists pgtap with schema extensions;
select plan(30);

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-000000000000', '11111111-1111-4111-8111-111111111111',
   'authenticated', 'authenticated', 'tes.satu@contoh.test', '{"character_name":"Satu"}'),
  ('00000000-0000-0000-0000-000000000000', '22222222-2222-4222-8222-222222222222',
   'authenticated', 'authenticated', 'tes.dua@contoh.test', '{}');

select is((select count(*)::int from pg_tables where schemaname = 'public' and rowsecurity),
  10, 'ada 10 tabel dan semuanya memakai RLS');
select is((select character_name from public.profiles where id = '11111111-1111-4111-8111-111111111111'),
  'Satu', 'profil dibuat otomatis dengan nama karakter');
select is((select character_name from public.profiles where id = '22222222-2222-4222-8222-222222222222'),
  'tes.dua', 'tanpa nama karakter, dipakai bagian depan email');
select is((select count(*)::int from public.categories where user_id = '11111111-1111-4111-8111-111111111111'),
  4, 'empat kategori bawaan dibuat otomatis');

-- ===== Masuk sebagai akun Satu =====
set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);

insert into public.categories (id, name, class)
  values ('11111111-0000-4000-8000-000000000001', 'Organisasi', 'warrior');
insert into public.questlines (id, name, shape)
  values ('11111111-0000-4000-8000-000000000002', 'Questline Satu', 'staged');
insert into public.questline_sections (id, questline_id, name)
  values ('11111111-0000-4000-8000-000000000003', '11111111-0000-4000-8000-000000000002', 'Milestone');
insert into public.tasks (id, title, category_id, questline_id, section_id)
  values ('11111111-0000-4000-8000-000000000004', 'Tugas Satu', '11111111-0000-4000-8000-000000000001',
    '11111111-0000-4000-8000-000000000002', '11111111-0000-4000-8000-000000000003');
insert into public.habits (id, name, icon, type, category_id, start_date)
  values ('11111111-0000-4000-8000-000000000005', 'Lari', 'run', 'training',
    '11111111-0000-4000-8000-000000000001', '2026-12-24');
insert into public.xp_events (source_type, source_id, amount, earned_on)
  values ('task', '11111111-0000-4000-8000-000000000004', 10, '2026-12-24');

select is((select count(*)::int from public.tasks), 1, 'akun Satu melihat tugasnya sendiri');
select throws_ok(
  $$insert into public.xp_events (source_type, source_id, amount, earned_on)
    values ('task', '11111111-0000-4000-8000-000000000004', 10, '2026-12-25')$$,
  '23505', null, 'satu tugas tidak bisa memberi XP dua kali');
delete from public.categories where default_key = 'study';
select is((select count(*)::int from public.categories where default_key is not null),
  4, 'kategori bawaan tidak bisa dihapus');

select lives_ok(
  $$update public.profiles set seen_hints = 'questline,swipe_delete,drag_drop,missed'$$,
  'tiga petunjuk tahap 10 diterima');
select throws_ok(
  $$update public.profiles set seen_hints = 'questline,lainnya'$$,
  '23514', null, 'petunjuk yang tidak dikenal ditolak');
-- Gelar "Sahabat Peta": yang paling awal disimpan, dan tidak bisa hilang.
update public.profiles set map_friend_at = '2026-12-29 10:00+00';
select is((select map_friend_at from public.profiles),
  '2026-12-29 10:00+00'::timestamptz, 'gelar Sahabat Peta tersimpan');
update public.profiles set map_friend_at = '2026-12-30 10:00+00';
select is((select map_friend_at from public.profiles),
  '2026-12-29 10:00+00'::timestamptz, 'waktu yang lebih baru tidak menimpa');
update public.profiles set map_friend_at = null;
select is((select map_friend_at from public.profiles),
  '2026-12-29 10:00+00'::timestamptz, 'gelar tidak bisa dikosongkan');
update public.profiles set map_friend_at = '2026-12-28 10:00+00';
select is((select map_friend_at from public.profiles),
  '2026-12-28 10:00+00'::timestamptz, 'waktu yang lebih awal menang');
select lives_ok(
  $$update public.tasks set missed_at = now()$$,
  'tugas bisa ditandai terlewat');
select lives_ok(
  $$update public.questlines set icon = 'book'$$,
  'questline bisa diberi ikon');

-- ===== Masuk sebagai akun Dua =====
select set_config('request.jwt.claims',
  '{"sub":"22222222-2222-4222-8222-222222222222","role":"authenticated"}', true);

select is((select count(*)::int from public.tasks), 0, 'akun Dua tidak melihat tugas akun Satu');
select is((select count(*)::int from public.questlines), 0, 'akun Dua tidak melihat questline akun Satu');
select is((select count(*)::int from public.xp_events), 0, 'akun Dua tidak melihat XP akun Satu');
select is((select count(*)::int from public.profiles), 1, 'akun Dua hanya melihat profilnya sendiri');
update public.tasks set title = 'Diubah akun Dua';
delete from public.tasks;
update public.profiles set map_friend_at = '2020-01-01 00:00+00'
  where id = '11111111-1111-4111-8111-111111111111';
select throws_ok(
  $$insert into public.tasks (user_id, title)
    values ('11111111-1111-4111-8111-111111111111', 'Titipan')$$,
  '42501', null, 'akun Dua tidak bisa menulis atas nama akun Satu');
select throws_ok(
  $$insert into public.tasks (title, questline_id)
    values ('Menyusup', '11111111-0000-4000-8000-000000000002')$$,
  '23503', null, 'tugas tidak bisa masuk ke questline akun lain');

-- ===== Belum masuk =====
set local role anon;
select throws_ok('select * from public.tasks', '42501', null, 'pengunjung yang belum masuk ditolak');

-- ===== Kembali ke akun Satu =====
set local role authenticated;
select set_config('request.jwt.claims',
  '{"sub":"11111111-1111-4111-8111-111111111111","role":"authenticated"}', true);
select is((select title from public.tasks), 'Tugas Satu', 'tugas akun Satu tidak berubah');
select is((select map_friend_at from public.profiles),
  '2026-12-28 10:00+00'::timestamptz, 'akun Dua tidak bisa mengubah gelar akun Satu');

delete from public.categories where id = '11111111-0000-4000-8000-000000000001';
select is(
  (select c.default_key from public.tasks t join public.categories c on c.id = t.category_id),
  'work', 'kategori dihapus: tugas pindah ke kategori bawaan dengan class yang sama');
select is(
  (select c.default_key from public.habits h join public.categories c on c.id = h.category_id),
  'work', 'kategori dihapus: habit ikut pindah');

delete from public.questlines;
select is((select count(*)::int from public.tasks), 0, 'questline dihapus: tugasnya ikut terhapus');
select is((select count(*)::int from public.xp_events), 1, 'questline dihapus: XP tetap ada');

-- ===== Menghapus akun =====
insert into public.categories (id, name, class)
  values ('11111111-0000-4000-8000-000000000006', 'Klub', 'monk');
insert into public.tasks (title, category_id) values ('Latihan', '11111111-0000-4000-8000-000000000006');
insert into public.habits (name, icon, type, category_id, start_date)
  values ('Renang', 'swim', 'training', '11111111-0000-4000-8000-000000000006', '2026-12-24');
reset role;
select lives_ok(
  $$delete from auth.users where id = '11111111-1111-4111-8111-111111111111'$$,
  'akun bisa dihapus');
select is(
  (select count(*)::int from public.categories where user_id = '11111111-1111-4111-8111-111111111111')
  + (select count(*)::int from public.tasks where user_id = '11111111-1111-4111-8111-111111111111')
  + (select count(*)::int from public.habits where user_id = '11111111-1111-4111-8111-111111111111'),
  0, 'akun dihapus: semua datanya ikut terhapus');

select * from finish();
rollback;
