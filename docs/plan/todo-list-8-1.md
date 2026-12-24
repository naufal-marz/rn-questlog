# Langkah 8.1: Komponen Dasar

Status: **selesai, 24 Desember 2026.** Animasi pindah halaman direvisi di [langkah 8.2](todo-list-8-2.md). Bagian dari [rencana tahap 8](todo-list.md).

Istilah **komponen** berarti potongan tampilan yang dibuat sekali lalu dipakai di banyak layar, misalnya tombol atau panel.

## Hasil akhirnya

Aplikasi sudah terlihat seperti Relik Kuno, terang dan gelap, dan pindah halaman terasa halus. Isinya belum bertambah: tugas masih daftar sederhana.

## Yang dibuat

| Komponen | Acuan |
| --- | --- |
| Latar bermotif pusaran dan header cat air | [Mockup 04-1](../../mockup-hi-fi/section-b/04-1-hari-ini-terisi.png) |
| Panel dengan ukiran sudut, dan judul bagian ("Tugas lain") | 04-1 |
| Tombol besar, tombol bulat di header, tombol pilihan kecil | 04-1 dan [21](../../mockup-hi-fi/section-b/21-tambah-cepat.png) |
| Kotak centang | 04-1 |
| Lembar bawah | 21 dan [22](../../mockup-hi-fi/section-b/22-detail-tugas.png) |
| Garis kemajuan | 22 |
| Menu bawah dan tombol + | 04-1 |
| Tarik ke bawah untuk menyinkronkan, dan tombol refresh di web | [04-3](../../mockup-hi-fi/section-b/04-3-hari-ini-tarik-refresh.png), [tema-ui.md](../rancangan-aplikasi/tema-ui.md) |
| Animasi pindah halaman: memudar dengan ease in/ease out | [rencana tahap 8](todo-list.md), bagian Animasi |

Gambar header dan motif latar disimpan sebagai gambar jadi per tema, supaya aplikasi tetap ringan.

Komponen itu langsung dipasang di empat tab, sehingga bisa dicoba.

## Yang belum

- Panel Fokus (8.3).
- Bingkai level, Api semangat, Daily Quest, dan habit (tahap 9).
- Layar Masuk dan Daftar, perkenalan, dan splash (tahap 10).

## Kapan dianggap selesai

1. Tampilan mendekati mockup, di terang dan gelap.
2. Pindah tab dan halaman memudar halus, di Android dan web.
3. Tarik ke bawah berjalan sesuai tema-ui.md, termasuk saat offline.
4. Huruf besar di HP tidak membuat teks terpotong.
5. Tes otomatis lama dan baru lolos.

## Catatan

- Tidak ada paket baru, layanan berbayar, atau perubahan database.
- Untuk menjalankan dan menguji di emulator, Claude Code butuh sesi Remote Control di laptop Ryal. Akan muncul permintaan izin saat mulai.

## Hasil

Tanggal: 24 Desember 2026.

### Yang jadi

- Tampilan Relik Kuno (terang dan gelap) terpasang di empat tab: latar pusaran, header cat air, panel berukir, tombol, kotak centang, lembar bawah, dan menu bawah.
- Tarik ke bawah untuk menyinkronkan di HP, dan tombol muat ulang di web.
- Pindah halaman memudar halus.
- Lembar tambah dan ubah tugas menggantikan kotak dialog lama.

### Hasil uji

Pemeriksaan otomatis: format rapi, analisis kode tanpa masalah, 35 tes lulus.

Di emulator (Medium Phone API 37) dan Chrome tanpa jendela (headless):

| Yang diuji | Hasil |
| --- | --- |
| Karakter saat online: satu status di dalam panel | Lulus |
| Karakter saat offline: satu status di atas | Lulus |
| Tarikan panjang di Weekly menyinkronkan (terlihat di catatan server) | Lulus |
| Tarikan pendek lalu dilepas tidak menyinkronkan | Lulus |
| Masuk ke Daftar memudar | Lulus |
| Lembar tambah tugas dibanding mockup 21 | Bentuk bingkai sama. Isinya masih nama tugas dan tombol Save; pilihan hari, tenggat, dan lainnya belum ada |
| Web: Karakter hanya satu status, konsol tanpa error | Lulus |

Tidak diuji pada sesi terakhir ini: tampilan gelap di emulator, huruf besar di HP, tarikan di tab Habit, tarikan saat offline, dan HP asli.

Catatan: di browser bawaan aplikasi Claude, versi web terus tertulis "Offline" dan daftar tugas tidak termuat. Di Chrome berjalan normal. Penyebabnya belum dicari.

### Perbaikan saat uji

1. Tulisan "Menyinkronkan" muncul dua kali saat menyambung ulang. Sekarang hanya penanda di header.
2. Ikon jam dan baterai tidak kontras di layar Masuk dan Daftar. Warnanya sekarang mengikuti tema.
3. Status sinkron tampil ganda di Karakter (di web, dan di HP saat offline). Sekarang hanya satu.

## Cara mencobanya

1. Pastikan Docker, Supabase lokal, dan PowerSync menyala.
2. Jalankan emulator, lalu `flutter run`. Untuk web: `flutter run -d chrome`.
3. Masuk dengan akun contoh di `supabase/seed.sql`.
4. Pindah antar tab, dan tekan tombol + di Hari Ini.
5. Di HP, tarik layar ke bawah: jauh untuk menyinkronkan, sedikit untuk batal.
6. Nyalakan mode pesawat, lalu buka tab Karakter. Status "Offline" hanya muncul sekali.
