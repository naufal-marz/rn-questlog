-- Langkah 1 dari 3: membuat 10 tabel.
-- Penjelasan tiap kolom: docs/rancangan-aplikasi/database.md
--
-- Pola yang dipakai di hampir semua tabel:
--   * user_id adalah pemilik baris. Kalau akun dihapus, datanya ikut terhapus.
--   * unique (user_id, id) dipakai supaya tabel lain bisa menunjuk ke pasangan
--     "pemilik + baris". Dengan begitu, data tidak bisa menunjuk ke milik akun lain.

-- ===== Akun =====

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  character_name text not null check (btrim(character_name) <> ''),
  class text not null default 'novice'
    check (class in ('novice', 'scholar', 'warrior', 'monk', 'druid')),
  -- Dipisah koma, misalnya: questline,habit
  seen_hints text
    check (seen_hints ~ '^(questline|habit|daily_quest|class)(,(questline|habit|daily_quest|class))*$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text check (btrim(name) <> ''),
  default_key text check (default_key in ('study', 'work', 'health', 'hobby')),
  class text not null check (class in ('scholar', 'warrior', 'monk', 'druid')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, id),
  unique (user_id, default_key),
  -- Kategori buatan sendiri wajib punya nama.
  check (default_key is not null or name is not null)
);

-- ===== Tugas =====

create table public.questlines (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (btrim(name) <> ''),
  goal text,
  shape text not null check (shape in ('staged', 'list')),
  category_id uuid,
  due_date date,
  focus_week date check (extract(isodow from focus_week) = 1), -- selalu hari Senin
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, id),
  foreign key (user_id, category_id)
    references public.categories (user_id, id) on delete set null (category_id)
);

create table public.questline_sections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  questline_id uuid not null,
  name text not null check (btrim(name) <> ''),
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, questline_id, id),
  foreign key (user_id, questline_id)
    references public.questlines (user_id, id) on delete cascade
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (btrim(title) <> ''),
  notes text,
  planned_date date,
  planned_week date check (extract(isodow from planned_week) = 1),
  due_date date,
  priority text check (priority in ('low', 'medium', 'high')),
  difficulty text not null default 'easy' check (difficulty in ('easy', 'medium', 'hard')),
  category_id uuid,
  questline_id uuid,
  section_id uuid,
  position integer not null default 0,
  focus_date date,
  focus_order integer check (focus_order between 1 and 3),
  focus_week date check (extract(isodow from focus_week) = 1),
  reschedule_count integer not null default 0 check (reschedule_count >= 0),
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, id),
  -- Milestone atau kelompok hanya boleh diisi jika questline-nya diisi.
  check (section_id is null or questline_id is not null),
  foreign key (user_id, category_id)
    references public.categories (user_id, id) on delete set null (category_id),
  foreign key (user_id, questline_id)
    references public.questlines (user_id, id) on delete cascade,
  foreign key (user_id, questline_id, section_id)
    references public.questline_sections (user_id, questline_id, id) on delete cascade
);

create table public.subtasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  task_id uuid not null,
  title text not null check (btrim(title) <> ''),
  position integer not null default 0,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (user_id, task_id)
    references public.tasks (user_id, id) on delete cascade
);

-- ===== Habit =====

create table public.habits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (btrim(name) <> ''),
  icon text not null,
  type text not null check (type in ('training', 'vow', 'temptation')),
  category_id uuid not null,
  -- 1 = Senin sampai 7 = Minggu, dipisah koma, misalnya: 1,3,5
  schedule_days text check (schedule_days ~ '^[1-7](,[1-7])*$'),
  start_date date not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, id),
  -- Jadwal wajib untuk Ikrar, dan hanya untuk Ikrar.
  check ((type = 'vow') = (schedule_days is not null)),
  -- "cascade" hanya terpakai saat akun dihapus. Saat kategori dihapus,
  -- habit-nya sudah lebih dulu dipindah (lihat file otomatisasi).
  foreign key (user_id, category_id)
    references public.categories (user_id, id) on delete cascade
);

create table public.habit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  habit_id uuid not null,
  log_date date not null,
  value text not null check (value in ('plus', 'minus')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, habit_id, log_date), -- satu catatan per hari
  foreign key (user_id, habit_id)
    references public.habits (user_id, id) on delete cascade
);

-- ===== Game =====

create table public.xp_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  source_type text not null
    check (source_type in ('task', 'daily_quest', 'habit', 'habit_bonus', 'weekly_review')),
  -- Sengaja tidak terikat ke tabel lain, supaya XP tetap ada saat asalnya dihapus.
  source_id uuid,
  amount integer not null check (amount >= 0),
  earned_on date not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.daily_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  log_date date not null,
  plan_shown_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, log_date)
);

-- ===== Indeks: mempercepat pencarian lewat kolom penunjuk =====

create index on public.questlines (user_id, category_id);
create index on public.tasks (user_id, category_id);
create index on public.tasks (user_id, questline_id, section_id);
create index on public.subtasks (user_id, task_id);
create index on public.habits (user_id, category_id);
create index on public.xp_events (user_id, earned_on);

-- Satu tugas hanya menghasilkan satu baris XP.
create unique index xp_events_satu_per_tugas
  on public.xp_events (user_id, source_id) where source_type = 'task';
