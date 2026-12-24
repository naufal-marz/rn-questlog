-- Langkah 2 dari 3: RLS, yaitu aturan akses per baris.
-- Intinya satu: pengguna yang masuk hanya bisa menyentuh baris miliknya.
--   auth.uid()  = ID akun yang sedang masuk
--   using       = baris mana yang boleh dilihat, diubah, atau dihapus
--   with check  = isi baris baru harus seperti apa

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.questlines enable row level security;
alter table public.questline_sections enable row level security;
alter table public.tasks enable row level security;
alter table public.subtasks enable row level security;
alter table public.habits enable row level security;
alter table public.habit_logs enable row level security;
alter table public.xp_events enable row level security;
alter table public.daily_logs enable row level security;

-- Pengunjung yang belum masuk (anon) tidak mendapat izin apa pun.
revoke all on
  public.profiles, public.categories, public.questlines, public.questline_sections,
  public.tasks, public.subtasks, public.habits, public.habit_logs,
  public.xp_events, public.daily_logs
from anon, authenticated;

grant select, insert, update, delete on
  public.categories, public.questlines, public.questline_sections,
  public.tasks, public.subtasks, public.habits, public.habit_logs,
  public.xp_events, public.daily_logs
to authenticated;

-- Profil dibuat oleh server, jadi aplikasi hanya boleh membaca dan mengubah.
grant select, update on public.profiles to authenticated;

create policy "lihat profil sendiri" on public.profiles
  for select to authenticated using (id = (select auth.uid()));
create policy "ubah profil sendiri" on public.profiles
  for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- Kategori bawaan hanya bisa dilihat. Kategori buatan sendiri bebas diubah.
create policy "lihat kategori sendiri" on public.categories
  for select to authenticated using (user_id = (select auth.uid()));
create policy "tambah kategori sendiri" on public.categories
  for insert to authenticated
  with check (user_id = (select auth.uid()) and default_key is null);
create policy "ubah kategori sendiri" on public.categories
  for update to authenticated
  using (user_id = (select auth.uid()) and default_key is null)
  with check (user_id = (select auth.uid()) and default_key is null);
create policy "hapus kategori sendiri" on public.categories
  for delete to authenticated
  using (user_id = (select auth.uid()) and default_key is null);

create policy "kelola questline sendiri" on public.questlines
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "kelola milestone sendiri" on public.questline_sections
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "kelola tugas sendiri" on public.tasks
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "kelola subtugas sendiri" on public.subtasks
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "kelola habit sendiri" on public.habits
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "kelola catatan habit sendiri" on public.habit_logs
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "kelola xp sendiri" on public.xp_events
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "kelola catatan harian sendiri" on public.daily_logs
  for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
