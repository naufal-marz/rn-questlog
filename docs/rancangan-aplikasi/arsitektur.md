# Arsitektur Aplikasi

Tahap 6 grandplan. Status: **desain final, ditetapkan Ryal, 24 Desember 2026.**

Topik lain ada di dokumen terpisah:
- Topik 5, environment, CI/CD, dan aturan rilis: [environment.md](../plan/environment.md)
- Topik 6, uji sinkronisasi: [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md)
- Topik 7, pengujian aplikasi: [pengujian-aplikasi.md](../pengujian/pengujian-aplikasi.md)

## 1. Alur data dan perhitungan XP

Disetujui Ryal, 24 Desember 2026.

Aplikasi selalu membaca dan menulis ke database kecil di perangkat (SQLite). Internet hanya dipakai untuk menyamakan isinya dengan server, jadi aplikasi tetap berjalan saat offline.

```
Layar Flutter <-> SQLite di perangkat (HP atau browser)
                       |
                       |  PowerSync (kurir sinkronisasi)
                       v
              Supabase (PostgreSQL di server)
```

**XP, level, dan streak dihitung di aplikasi, bukan di server.**

- XP langsung muncul saat tugas dicentang, walau tanpa internet.
- Setiap XP disimpan sebagai satu baris riwayat, misalnya "+25 dari tugas A", bukan sebagai satu angka total. Dengan begitu, dua perangkat yang sama-sama offline tidak saling menimpa.
- Jika centang dibatalkan, baris XP-nya ditarik kembali.
- Level dan streak dihitung dari riwayat yang tersimpan.
- Server bertugas menjaga agar tiap akun hanya bisa menyentuh datanya sendiri.

**Kekurangan yang diterima:** pengguna yang paham teknis bisa mencurangi XP-nya sendiri. Ini tidak masalah untuk rilis pertama, karena tidak ada peringkat antar pengguna dan anti-curang tidak dinilai dalam tugas kuliah.

## 2. Tabel database

Disetujui Ryal, 24 Desember 2026. Ada 10 tabel. Rincian kolomnya ada di [database.md](database.md).

| Bagian | Tabel | Isinya |
| --- | --- | --- |
| Akun | `profiles` | Nama karakter dan class |
| | `categories` | 4 kategori bawaan dan buatan sendiri, masing-masing dengan class-nya |
| Tugas | `questlines` | Nama, tujuan, tenggat, bentuk (Bertahap atau Daftar), fokus minggu |
| | `questline_sections` | Milestone, atau kelompok seperti mata kuliah |
| | `tasks` | Judul, catatan, hari dikerjakan, tenggat, prioritas, kesulitan, waktu selesai, fokus hari dan minggu |
| | `subtasks` | Langkah kecil di dalam tugas |
| Habit | `habits` | Nama, ikon, tipe, jadwal |
| | `habit_logs` | Catatan + atau - per hari |
| Game | `xp_events` | Riwayat XP |
| | `daily_logs` | Hari saat aplikasi dibuka, dan apakah Rencanakan Hari Ini sudah tampil |

```
categories <- questlines <- questline_sections
     ^             ^               ^
     '---------- tasks ------------'
                   ^
                subtasks
```

Tanda panah berarti "menunjuk ke". Questline dan kelompok boleh kosong, jadi tugas biasa bisa berdiri sendiri.

- Di layar, fitur Project berganti nama menjadi **Questline**, dan tabelnya mengikuti (keputusan Ryal, 24 Desember 2026).
- Setiap baris menyimpan pemiliknya (`user_id`).
- **Fokus tidak punya tabel sendiri** (disetujui Ryal). Kolomnya: `focus_date`, `focus_order`, dan `focus_week` di `tasks`, serta `focus_week` di `questlines`. Akibatnya, riwayat fokus lama tidak tersimpan jika tugas yang sama dijadikan fokus lagi.
- Satu tugas hanya bisa menghasilkan satu baris XP, walau dicentang di dua perangkat yang sama-sama offline.
- Level, streak, dan kemajuan questline tidak punya tabel, karena dihitung dari data di atas.
- Paket quest disimpan di dalam aplikasi, karena isinya sama untuk semua pengguna.

**Saat questline dihapus** (disetujui Ryal, 24 Desember 2026):
- Aplikasi meminta konfirmasi, lalu questline dan semua tugas di dalamnya ikut terhapus.
- Menghapus satu milestone atau kelompok juga menghapus tugas di dalamnya, setelah popup peringatan.
- XP yang sudah didapat tetap ada, walau questline-nya belum selesai. Level tidak turun.
- Ini berbeda dengan membatalkan centang, yang memang menarik kembali XP-nya.

## 3. Keamanan data per akun

Disetujui Ryal, 24 Desember 2026.

| Tempat | Penjaganya | Cara kerjanya |
| --- | --- | --- |
| Saat mengirim ke server | RLS Supabase (aturan akses per baris) | Server menolak perubahan pada baris yang bukan milik akun yang sedang masuk |
| Saat mengunduh ke perangkat | Aturan sinkronisasi PowerSync | Perangkat hanya menerima baris milik akun itu |
| Di perangkat yang dipakai bergantian | Aplikasi | Saat Keluar, database di perangkat dikosongkan |

RLS [tidak berlaku saat PowerSync mengunduh data](https://docs.powersync.com/integrations/supabase/rls-and-sync-streams), jadi dua penjaga pertama harus dipasang dua-duanya.

- Tugas tidak bisa dimasukkan ke questline milik akun lain.
- Kunci rahasia server tidak disimpan di aplikasi atau GitHub. Aplikasi hanya memakai kunci publik.

**Saat menekan Keluar:**
- Semua perubahan sudah terkirim: muncul pertanyaan "Keluar dari akun?" (keputusan Ryal, 27 Desember 2026), **tanpa peringatan** kehilangan data.
- Masih ada perubahan yang belum terkirim: muncul peringatan berisi jumlahnya, dengan pilihan Batal (tombol utama) atau Tetap keluar dan buang perubahan.

**Pembuktian saat demo:**
1. Akun A di HP dan web: tugas yang ditambah di HP muncul di web.
2. Akun B di perangkat lain: tidak ada data A yang terlihat.
3. Lewat SQL di Supabase: akun B mencoba membaca dan mengubah tugas A, hasilnya kosong atau ditolak. Ini dijadikan tes otomatis.

**Wajib diuji juga:** Keluar saat semua sudah tersinkron (tanpa peringatan), dan Keluar saat masih ada perubahan tertunda (ada peringatan).

## 4. Struktur kode Flutter

Disetujui Ryal, 24 Desember 2026. Kode dikelompokkan per fitur, supaya satu fitur bisa dikerjakan per thread.

```
lib/
  core/       tema, bahasa, navigasi, database, sinkronisasi
  features/   akun, tugas, minggu, questline, habit, karakter
  game/       aturan XP, level, dan streak
```

Alurnya selalu: Layar -> Pengelola data -> Database. Layar tidak menyentuh database langsung. Aturan game dipisah dari tampilan supaya mudah diuji.

| Kebutuhan | Pilihan |
| --- | --- |
| Pengelola data (*state management*) | Riverpod |
| Navigasi | go_router |
| Bahasa | Fitur bawaan Flutter |

Rilis pertama tidak memanggil API luar dan tidak menyediakan API untuk sistem lain.

### Aturan wajib dari Ryal

**Tampilan langsung berubah.** Setelah pengguna mengubah sesuatu, semua layar yang menampilkannya langsung ikut berubah, tanpa refresh atau pindah halaman.
- Layar selalu memantau database di perangkat, dan tidak menyimpan salinan data sendiri.
- Tulisan status dan tombolnya dibaca dari data yang sama, jadi tidak mungkin berbeda.
- Perubahan tampil tanpa menunggu internet.
- Setiap fitur diuji untuk hal ini sebelum dilaporkan selesai.

**Tarik ke bawah untuk refresh.** Pengguna bisa memaksa sinkronisasi dengan menarik layar ke bawah lalu melepasnya.
- Berlaku di layar utama keempat tab, serta daftar dan detail questline.
- Saat offline, muncul pesan singkat bahwa data tetap tersimpan di perangkat.
- Di web ada tombol refresh di dekat status sinkron.
- Gerakan dan tampilannya dijelaskan di [tema-ui.md](tema-ui.md), bagian Tarik ke bawah untuk menyinkronkan.
