-- Langkah 3 dari 3: hal yang dikerjakan database secara otomatis (trigger).
-- Fungsinya disimpan di schema "private" supaya tidak bisa dipanggil dari luar.

create schema private;

-- 1. updated_at selalu diperbarui saat baris berubah.
create function private.set_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger set_updated_at before update on public.profiles
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.categories
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.questlines
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.questline_sections
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.tasks
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.subtasks
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.habits
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.habit_logs
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.xp_events
  for each row execute function private.set_updated_at();
create trigger set_updated_at before update on public.daily_logs
  for each row execute function private.set_updated_at();

-- 2. Setiap akun baru langsung punya profil dan 4 kategori bawaan.
--    Nama karakter dikirim aplikasi saat mendaftar. Kalau kosong,
--    dipakai bagian email sebelum tanda @.
create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, character_name)
  values (
    new.id,
    coalesce(
      nullif(btrim(new.raw_user_meta_data ->> 'character_name'), ''),
      nullif(split_part(new.email, '@', 1), ''),
      'Novice'
    )
  );

  insert into public.categories (user_id, default_key, class)
  values
    (new.id, 'study', 'scholar'),
    (new.id, 'work', 'warrior'),
    (new.id, 'health', 'monk'),
    (new.id, 'hobby', 'druid');

  return new;
end;
$$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();

-- 3. Saat kategori buatan sendiri dihapus, isinya pindah ke kategori bawaan
--    dengan class yang sama.
create function private.move_category_contents() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  target uuid;
begin
  -- Akunnya sendiri sedang dihapus: tidak ada yang perlu dipindah.
  if not exists (select 1 from auth.users where id = old.user_id) then
    return old;
  end if;

  select id into strict target from public.categories
  where user_id = old.user_id and class = old.class and default_key is not null;

  update public.questlines set category_id = target
    where user_id = old.user_id and category_id = old.id;
  update public.tasks set category_id = target
    where user_id = old.user_id and category_id = old.id;
  update public.habits set category_id = target
    where user_id = old.user_id and category_id = old.id;

  return old;
end;
$$;

create trigger move_category_contents before delete on public.categories
  for each row when (old.default_key is null)
  execute function private.move_category_contents();

revoke all on all functions in schema private from public, anon, authenticated;
