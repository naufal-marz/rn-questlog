# Rincian Database

Status: **sudah direview Ryal, 24 Desember 2026**, dengan koreksinya. Dokumen ini merinci kolom dari 10 tabel di [arsitektur.md](arsitektur.md).

## Cara membaca

- **Wajib** berarti kolom harus terisi. Yang tidak wajib boleh kosong.
- **Tanggal** berarti hari saja (2026-12-24). **Waktu** berarti tanggal beserta jamnya.
- **ID** adalah kode unik setiap baris. "Menunjuk ke" berarti kolom itu berisi ID baris di tabel lain.
- Minggu dicatat dengan tanggal hari Seninnya.

Semua tabel juga punya kolom ini, jadi tidak ditulis ulang di bawah:

| Kolom | Isi |
| --- | --- |
| `id` | ID baris |
| `user_id` | Pemilik baris. Dasar pemisahan data antar akun. Khusus `profiles`, `id` itulah ID akunnya |
| `created_at`, `updated_at` | Waktu dibuat dan terakhir diubah |

## Akun

### `profiles`: satu baris per akun

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `character_name` | Nama karakter | Ya |
| `class` | `novice`, `scholar`, `warrior`, `monk`, atau `druid`. Awalnya `novice` | Ya |
| `seen_hints` | Petunjuk pertama kali yang sudah dilihat: `questline`, `habit`, `daily_quest`, `class`, `swipe_delete`, dan untuk tahap 10 `drag_drop` serta `missed`. Dikosongkan saat pengguna memilih Petunjuk di Pengaturan, sehingga semuanya muncul lagi | Tidak |
| `map_friend_at` | Waktu gelar "Sahabat Peta" didapat (tanggal dan jam). Kosong berarti belum punya. Server menyimpan waktu yang paling awal, dan isian yang sudah ada tidak bisa dikosongkan lewat aplikasi | Tidak |

Email dan password disimpan Supabase di tempat terpisah, bukan di tabel ini.

### `categories`

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `name` | Nama kategori. Kosong untuk kategori bawaan, karena namanya mengikuti bahasa perangkat | Untuk buatan sendiri |
| `default_key` | Penanda kategori bawaan: `study`, `work`, `health`, `hobby`. Kosong untuk buatan sendiri | Tidak |
| `class` | Class yang dipasangkan | Ya |

Empat kategori bawaan dan baris `profiles` dibuat otomatis oleh server saat pengguna mendaftar.

## Tugas

### `questlines`

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `name` | Nama | Ya |
| `goal` | Hasil akhir yang diinginkan | Tidak |
| `shape` | `staged` (Bertahap) atau `list` (Daftar) | Ya |
| `category_id` | Menunjuk ke `categories` | Tidak |
| `due_date` | Tenggat | Tidak |
| `focus_week` | Diisi jika menjadi fokus minggu tertentu | Tidak |
| `completed_at` | Waktu ditandai selesai | Tidak |
| `icon` | Nama ikon pilihan pengguna. Kosong berarti ikon bawaan | Tidak |

### `questline_sections`: milestone atau kelompok

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `questline_id` | Menunjuk ke `questlines` | Ya |
| `name` | Nama milestone atau kelompok, misalnya mata kuliah | Ya |
| `position` | Urutan tampil | Ya |

### `tasks`

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `title` | Judul | Ya |
| `notes` | Catatan | Tidak |
| `planned_date` | Hari dikerjakan | Tidak |
| `planned_week` | Minggu yang direncanakan, jika harinya belum dipilih | Tidak |
| `due_date` | Tenggat | Tidak |
| `priority` | `low`, `medium`, atau `high` | Tidak |
| `difficulty` | `easy`, `medium`, atau `hard`. Awalnya `easy` | Ya |
| `category_id` | Menunjuk ke `categories` | Tidak |
| `questline_id` | Menunjuk ke `questlines` | Tidak |
| `section_id` | Menunjuk ke `questline_sections` | Tidak |
| `position` | Urutan tampil | Ya |
| `focus_date`, `focus_order` | Fokus hari apa, dan urutannya (1-3) | Tidak |
| `focus_week` | Fokus minggu mana | Tidak |
| `reschedule_count` | Berapa kali tugas dipindah harinya. Awalnya 0 | Ya |
| `completed_at` | Waktu selesai. Kosong berarti belum selesai | Tidak |
| `missed_at` | Waktu tugas dibiarkan terlewat. Kosong berarti tidak terlewat. Aturannya di [tugas-terlewat.md](../plan/tugas-terlewat.md) | Tidak |

### `subtasks`

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `task_id` | Menunjuk ke `tasks` | Ya |
| `title` | Nama langkah | Ya |
| `position` | Urutan tampil | Ya |
| `completed_at` | Waktu selesai | Tidak |

## Habit

### `habits`

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `name` | Nama | Ya |
| `icon` | Nama ikon yang dipilih | Ya |
| `type` | `training` (Latihan), `vow` (Ikrar), atau `temptation` (Godaan) | Ya |
| `category_id` | Menunjuk ke `categories`, menentukan class-nya | Ya |
| `schedule_days` | Hari jadwal, misalnya `1,3,5` untuk Senin, Rabu, Jumat | Hanya Ikrar |
| `start_date` | Tanggal mulai dihitung | Ya |

### `habit_logs`

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `habit_id` | Menunjuk ke `habits` | Ya |
| `log_date` | Tanggal yang dicatat | Ya |
| `value` | `plus` atau `minus` | Ya |

Satu habit hanya punya satu catatan per hari. Batas mengisi 1 hari ke belakang dijaga oleh aplikasi.

## Game

### `xp_events`: riwayat XP

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `source_type` | Asal XP: `task`, `daily_quest`, `habit`, `habit_bonus`, atau `weekly_review` | Ya |
| `source_id` | ID tugas atau habit asalnya | Tidak |
| `amount` | Jumlah XP. Bisa 0 jika batas XP harian sudah tercapai | Ya |
| `earned_on` | Tanggal didapat, menurut jam perangkat | Ya |

`source_id` sengaja tidak terikat ke tabel lain, supaya XP tetap ada setelah tugas atau questline dihapus.

### `daily_logs`

| Kolom | Isi | Wajib |
| --- | --- | --- |
| `log_date` | Tanggal. Adanya baris berarti aplikasi dibuka hari itu | Ya |
| `plan_shown_at` | Waktu Rencanakan Hari Ini tampil | Tidak |

## Aturan antar tabel

| Yang dihapus | Yang terjadi |
| --- | --- |
| Questline | Kelompok dan tugasnya ikut terhapus. XP tetap ada |
| Milestone atau kelompok | Tugas di dalamnya ikut terhapus. XP tetap ada |
| Tugas | Sub-tugasnya ikut terhapus. XP tetap ada |
| Habit | Catatannya ikut terhapus. XP tetap ada |
| Kategori buatan sendiri | Isinya pindah ke kategori bawaan dengan class yang sama |

- **Peringatan sebelum menghapus:** menghapus questline, milestone, atau kelompok selalu didahului popup yang menyebut jumlah tugas yang ikut terhapus.
- **Milik satu akun:** tugas, kelompok, habit, dan catatan hanya bisa menunjuk ke data milik akun yang sama. Ini dijaga oleh database, bukan hanya oleh aplikasi.
- **Tidak dobel:** ID di `xp_events`, `habit_logs`, dan `daily_logs` dibentuk dari asalnya, misalnya dari ID tugas. Dua perangkat yang mencatat hal sama saat offline menghasilkan ID yang sama, jadi server hanya menyimpan satu.
- **Penghapusan saat offline:** database di perangkat tidak menghapus data turunannya sendiri, jadi aplikasi yang melakukannya. Hasilnya harus sama dengan di server.

## Yang dihitung, bukan disimpan

| Yang tampil | Dihitung dari |
| --- | --- |
| Total XP dan level | Jumlah `xp_events` |
| Daily Quest | Tugas yang selesai hari itu di `xp_events` |
| Api semangat dan rekornya | Hari beruntun dengan Daily Quest selesai |
| Streak dan rekor habit | `habit_logs`, jadwal, dan `daily_logs` untuk Godaan |
| Kemajuan questline | Tugas selesai dibagi semua tugas |

Hal yang hanya berlaku di satu perangkat tidak masuk database: subtab Weekly terakhir, pencarian terakhir, dan apakah perkenalan aplikasi sudah tampil.

Angka XP dan level ada di [fitur.md](fitur.md), bagian Angka XP dan level.
