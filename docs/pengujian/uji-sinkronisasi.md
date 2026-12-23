# Uji Sinkronisasi

Topik 6 tahap arsitektur. Status: **ditetapkan Ryal, 24 Desember 2026**, termasuk angka target dan rencana cadangannya.

## Tujuan

1. Memastikan PowerSync cukup andal di Android dan web **sebelum** fitur dibangun di atasnya.
2. Memastikan tidak ada data yang hilang, dobel, atau tercampur antar akun.
3. Menyiapkan bukti untuk demo.

## Yang diuji

"Lulus" berarti berhasil 5 kali dari 5 percobaan. Untuk uji yang memakai waktu, setiap percobaan harus memenuhi targetnya.

| No | Yang diuji | Caranya | Cara mengukur | Lulus jika |
| --- | --- | --- | --- | --- |
| 1 | Tampilan langsung berubah | Centang, ubah, dan hapus tugas | Selisih waktu di log antara tombol ditekan dan tampilan berubah | Di bawah 0,2 detik, tanpa refresh, juga saat offline |
| 2 | Android ke web dan sebaliknya | Tambah tugas di satu perangkat, lihat perangkat lain | Stopwatch atau rekaman layar | Muncul sendiri dalam 5 detik |
| 3 | Offline lalu online lagi | Mode pesawat, buat 10 perubahan, nyalakan lagi internetnya | Stopwatch, lalu bandingkan isi database di Supabase Studio | Ke-10 perubahan sampai dalam 30 detik, tidak ada yang hilang atau dobel |
| 4 | Aplikasi ditutup saat offline | Buat perubahan offline, tutup aplikasi atau browser, buka lagi | Hitung tugas sebelum dan sesudah | Jumlah dan isinya sama, lalu terkirim setelah online |
| 5 | Dua perangkat mengubah tugas yang sama | Keduanya offline, ubah tugas yang sama, lalu online | Bandingkan hasil di dua perangkat dan di server | Kolom berbeda: keduanya tersimpan. Kolom sama: yang terakhir sampai di server menang. Ketiganya berakhir sama |
| 6 | XP tidak dobel | Centang tugas yang sama di dua perangkat offline, lalu online | Hitung baris di `xp_events` | Tepat satu baris |
| 7 | Data dua akun terpisah | Masuk dengan akun A dan B di perangkat berbeda | Periksa layar, database di perangkat, dan coba akses lewat SQL | Tidak ada satu pun baris milik akun lain |
| 8 | Keluar dari akun | Keluar saat antrean kosong, lalu saat ada 3 perubahan tertunda | Amati peringatan, lalu masuk dengan akun lain | Kosong: tanpa peringatan. Ada 3: peringatan menyebut 3. Akun berikutnya tidak melihat data lama |
| 9 | Tarik ke bawah untuk refresh | Tarik saat online, lalu saat offline | Amati layar | Online: data terbaru muncul. Offline: ada pesan singkat, data tetap ada |

Nomor 6 baru bisa diuji setelah gamifikasi dibuat.

## Kapan dijalankan

| Waktu | Tahap grandplan | Tempat | Yang diuji |
| --- | --- | --- | --- |
| **Uji awal** | Awal tahap 7, Fondasi (target 30 Des) | Lokal: emulator dan Chrome | Nomor 1-5 dan 7-9, dengan satu layar sederhana dan tabel `tasks` |
| **Uji online** | Akhir tahap 7 | Staging: HP asli dan web | Sama seperti uji awal |
| **Uji per fitur** | Tahap 8 dan 9, setiap fitur selesai | Lokal | Nomor 1-3 untuk data fitur itu. Nomor 6 saat gamifikasi selesai |
| **Uji lengkap** | Tahap 10 (target 4 Jan) | Staging: HP asli dan web | Semua nomor, dengan semua tabel |
| **Cek terakhir** | Sebelum demo | Production | Nomor 2, 3, dan 7, serta memastikan Supabase dan PowerSync tidak sedang dijeda |

## Keputusan setelah uji awal

- **Lulus di Android dan web:** lanjut membangun fitur.
- **Web belum lulus setelah satu hari:** versi web memakai Supabase langsung, jadi hanya bisa dipakai saat online. Android tetap bisa offline, dan datanya tetap sama (disetujui Ryal).
- **Android belum lulus:** pembangunan fitur ditahan dan cara sinkronisasi dibahas ulang, karena offline di Android adalah syarat rilis pertama.
- **Nomor 7 gagal:** tidak boleh naik ke staging atau production sampai diperbaiki.

## Catatan hasil

Setiap uji dicatat di sini: tanggal, tempat, perangkat, hasil tiap nomor, dan masalah yang ditemukan.
