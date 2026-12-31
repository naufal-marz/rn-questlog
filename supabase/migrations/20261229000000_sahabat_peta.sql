-- Gelar "Sahabat Peta" dari easter egg balon. Hanya menambah, data lama tidak diubah.
-- Penjelasan: docs/rancangan-aplikasi/database.md

-- Waktu gelar didapat. Kosong berarti belum punya gelar.
alter table public.profiles add column map_friend_at timestamptz;

-- Yang disimpan selalu waktu paling awal, dan tidak bisa dikosongkan lagi,
-- misalnya saat dua perangkat offline sama-sama mengetuk balonnya.
-- least() mengabaikan nilai kosong.
create function public.keep_first_map_friend() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.map_friend_at := least(old.map_friend_at, new.map_friend_at);
  return new;
end;
$$;

create trigger keep_first_map_friend before update on public.profiles
  for each row execute function public.keep_first_map_friend();
