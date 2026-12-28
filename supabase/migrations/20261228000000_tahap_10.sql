-- Tahap 10: tempat penyimpanan untuk fitur baru. Hanya menambah, data lama tidak diubah.
-- Penjelasan tiap kolom: docs/rancangan-aplikasi/database.md

-- Waktu tugas dibiarkan terlewat. Kosong berarti tidak terlewat.
-- Sengaja tidak dilarang terisi bersama completed_at: dua perangkat yang offline
-- bisa mengisi keduanya, dan aplikasi menganggapnya selesai.
alter table public.tasks add column missed_at timestamptz;

-- Nama ikon pilihan pengguna. Kosong berarti ikon bawaan.
alter table public.questlines add column icon text check (btrim(icon) <> '');

-- Tiga petunjuk tambahan: swipe_delete, drag_drop, dan missed.
alter table public.profiles drop constraint profiles_seen_hints_check;
alter table public.profiles add constraint profiles_seen_hints_check
  check (seen_hints ~ '^(questline|habit|daily_quest|class|swipe_delete|drag_drop|missed)(,(questline|habit|daily_quest|class|swipe_delete|drag_drop|missed))*$');
