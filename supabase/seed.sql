-- Data contoh untuk lokal. JANGAN dijalankan di production.
-- Sebelum dipakai di staging, ganti password-nya (repo ini publik).
-- Dimuat otomatis oleh "npx supabase db reset".
-- Password kedua akun contoh: Contoh123

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new
)
select
  '00000000-0000-0000-0000-000000000000', u.id, 'authenticated', 'authenticated',
  u.email, extensions.crypt('Contoh123', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}',
  jsonb_build_object('character_name', u.character_name), now(), now(), '', '', '', ''
from (values
  ('aaaaaaaa-0000-4000-8000-000000000001'::uuid, 'akun.a@contoh.test', 'Akun A'),
  ('bbbbbbbb-0000-4000-8000-000000000001'::uuid, 'akun.b@contoh.test', 'Akun B')
) as u (id, email, character_name);

insert into auth.identities (
  provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at
)
select
  id::text, id,
  jsonb_build_object('sub', id::text, 'email', email, 'email_verified', true),
  'email', now(), now(), now()
from auth.users
where email in ('akun.a@contoh.test', 'akun.b@contoh.test');

-- Profil dan 4 kategori sudah dibuat otomatis oleh trigger.

insert into public.questlines (id, user_id, name, goal, shape, category_id)
select 'aaaaaaaa-0000-4000-8000-000000000010', user_id,
  'Tugas akhir semester', 'Semua tugas terkumpul', 'list', id
from public.categories
where user_id = 'aaaaaaaa-0000-4000-8000-000000000001' and default_key = 'study';

insert into public.questline_sections (id, user_id, questline_id, name, position)
values ('aaaaaaaa-0000-4000-8000-000000000020', 'aaaaaaaa-0000-4000-8000-000000000001',
  'aaaaaaaa-0000-4000-8000-000000000010', 'Pemrograman Perangkat Bergerak', 1);

insert into public.tasks (user_id, title, planned_date, difficulty, questline_id, section_id, position)
values
  ('aaaaaaaa-0000-4000-8000-000000000001', 'A: Menulis laporan', current_date, 'hard',
    'aaaaaaaa-0000-4000-8000-000000000010', 'aaaaaaaa-0000-4000-8000-000000000020', 1),
  ('aaaaaaaa-0000-4000-8000-000000000001', 'A: Membeli buku catatan', current_date, 'easy', null, null, 2),
  ('bbbbbbbb-0000-4000-8000-000000000001', 'B: Membalas email klien', current_date, 'medium', null, null, 1);
