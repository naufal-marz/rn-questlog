# Arsitektur Aplikasi

Tahap 6 grandplan. Status: **sedang didiskusikan**. Dokumen ini hanya berisi hal yang sudah disetujui Ryal, dan bertambah setiap satu topik selesai.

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

Dibahas dengan Ryal, 24 Desember 2026. Ada 10 tabel. Rincian tipe data tiap kolom ditulis setelah semua topik selesai.

| Bagian | Tabel | Isinya |
| --- | --- | --- |
| Akun | `profiles` | Nama karakter dan job |
| | `categories` | 4 kategori bawaan dan buatan sendiri, masing-masing dengan job-nya |
| Tugas | `projects` | Nama, tujuan, tenggat, bentuk (Bertahap atau Daftar), fokus minggu |
| | `project_sections` | Milestone, atau kelompok seperti mata kuliah |
| | `tasks` | Judul, catatan, hari dikerjakan, tenggat, prioritas, kesulitan, waktu selesai, fokus hari dan minggu |
| | `subtasks` | Langkah kecil di dalam tugas |
| Habit | `habits` | Nama, ikon, tipe, jadwal |
| | `habit_logs` | Catatan + atau - per hari |
| Game | `xp_events` | Riwayat XP |
| | `daily_logs` | Hari saat aplikasi dibuka, dan apakah Rencanakan Hari Ini sudah tampil |

```
categories <- projects <- project_sections
     ^            ^              ^
     '--------- tasks -----------'
                  ^
               subtasks
```

Tanda panah berarti "menunjuk ke". Project dan kelompok boleh kosong, jadi tugas biasa bisa berdiri sendiri.

- Setiap baris menyimpan pemiliknya (`user_id`).
- **Fokus tidak punya tabel sendiri** (disetujui Ryal). Kolomnya: `focus_date`, `focus_order`, dan `focus_week` di `tasks`, serta `focus_week` di `projects`. Akibatnya, riwayat fokus lama tidak tersimpan jika tugas yang sama dijadikan fokus lagi.
- Satu tugas hanya bisa menghasilkan satu baris XP, walau dicentang di dua perangkat yang sama-sama offline.
- Level, streak, dan kemajuan project tidak punya tabel, karena dihitung dari data di atas.
- Paket quest disimpan di dalam aplikasi, karena isinya sama untuk semua pengguna.

**Belum diputuskan:**
- Nama fitur Project di layar. Di database namanya tetap `projects`.
- Nasib tugas saat project-nya dihapus. Usulan: ikut terhapus setelah konfirmasi, tetapi XP tetap ada.
