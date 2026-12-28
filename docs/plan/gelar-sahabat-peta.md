# Gelar "Sahabat Peta"

Status: **masuk v1.0.0, di langkah 10.9.** Diputuskan Ryal, 29 Desember 2026. Tempat menampilkannya masih dibahas, dan rencana 10.7 + 10.9 belum disetujui. Belum ada kode yang dibuat.

## Tujuan

Orang yang menemukan easter egg Balon Peta Tersesat mendapat kenang-kenangan yang menetap, bukan hanya kartu yang lewat.

## Yang sudah diputuskan

- Gelar didapat **hanya dengan mengetuk balonnya**. Kalau balon dibiarkan lewat, gelar tidak didapat.
- Gelarnya menetap di akun: sama di HP dan web, dan tetap ada setelah keluar lalu masuk lagi.
- Gelarnya diperlihatkan di dalam aplikasi.
- Tidak memberi XP, sesuai aturan easter egg yang sudah ada.
- Balon dan siluet muncul di HP **dan web**. Gambar versi web sedang dibuat dan perlu disetujui Ryal dulu.

## Database

- Satu kolom baru di tabel profil (`profiles`), usulan namanya `map_friend_at`. Isinya waktu gelar didapat (`timestamptz`, tanggal dan jam), boleh kosong. Kosong berarti belum punya gelar.
- Dibuat lewat migration (berkas perubahan database) baru yang hanya menambah. Data lama tidak diubah.
- Aturan akses yang ada (hanya boleh mengubah profil sendiri) dan aturan sinkronisasi (`SELECT * FROM profiles`) sudah mencakupnya.
- Kolomnya juga harus ditambahkan ke database di perangkat (`lib/core/database/schema.dart`).
- Yang disimpan waktu yang paling awal. Mengetuk lagi tidak mengubah apa-apa.
- Bisa didapat saat offline, lalu tersinkron belakangan.
- Dirilis lewat alur staging: database dulu, baru aplikasi.

## Yang masih dibahas

- Gelarnya ditampilkan di mana. Usulan: layar Karakter, di bawah nama. Gambar rancangannya dibuat dulu.
- Apakah Class dan gelar tampil bersamaan.
- Nama gelar dalam bahasa Inggris.
