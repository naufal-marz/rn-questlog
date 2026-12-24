-- Izin bagi PowerSync untuk mengikuti perubahan data.
-- "Publication" adalah daftar tabel yang perubahannya disiarkan oleh database.
-- PowerSync mencari publication dengan nama persis "powersync".
-- Tabel baru yang perlu disinkronkan harus ditambahkan ke sini lewat migration.
create publication powersync for table
  public.profiles, public.categories, public.questlines, public.questline_sections,
  public.tasks, public.subtasks, public.habits, public.habit_logs,
  public.xp_events, public.daily_logs;
