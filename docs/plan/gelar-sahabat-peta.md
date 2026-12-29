# Gelar "Sahabat Peta"

Status: **masuk v1.0.0, di langkah 10.9.** Diputuskan Ryal, 29 Desember 2026. Desain dan aturannya sudah disetujui Ryal pada hari yang sama. Pengodean disetujui Ryal pukul 03.48 WIB, selesai dibuat dan diuji di lokal pada hari itu juga. Belum di-commit, dan belum dirilis ke staging.

## Tujuan

Orang yang menemukan easter egg Balon Peta Tersesat mendapat kenang-kenangan yang menetap, bukan hanya kartu yang lewat.

## Yang sudah diputuskan

- Gelar didapat **hanya dengan mengetuk balonnya**. Kalau balon dibiarkan lewat, gelar tidak didapat.
- Gelarnya menetap di akun: sama di HP dan web, dan tetap ada setelah keluar lalu masuk lagi.
- Gelarnya diperlihatkan di dalam aplikasi.
- Tidak memberi XP, sesuai aturan easter egg yang sudah ada.
- Balon dan siluet muncul di HP **dan web**. Gambarnya sudah disetujui, dan aturan munculnya ada di [tema-ui.md](../rancangan-aplikasi/tema-ui.md), bagian Easter egg.

## Database

- Satu kolom baru di tabel profil (`profiles`) bernama `map_friend_at`. Isinya waktu gelar didapat (`timestamptz`, tanggal dan jam), boleh kosong. Kosong berarti belum punya gelar.
- Dibuat lewat migration (berkas perubahan database) baru yang hanya menambah. Data lama tidak diubah.
- Aturan akses yang ada (hanya boleh mengubah profil sendiri) dan aturan sinkronisasi (`SELECT * FROM profiles`) sudah mencakupnya.
- Kolomnya juga harus ditambahkan ke database di perangkat (`lib/core/database/schema.dart`).
- Yang disimpan waktu yang paling awal. Mengetuk lagi tidak mengubah apa-apa.
- Bisa didapat saat offline, lalu tersinkron belakangan.
- Dirilis lewat alur staging: database dulu, baru aplikasi.

## Tampilan

Diputuskan Ryal, 29 Desember 2026.

- Tempatnya di layar Karakter, di dekat nama. Class dan gelar tampil bersamaan.
- **Web:** satu baris dengan ikon balon kecil, di bawah lambang Class ([gambar](../../mockup-hi-fi/easter-egg/w-gelar-sahabat-peta.png)).
- **HP:** di header, di bawah nama. Headernya 20 piksel lebih tinggi ([gambar](../../mockup-hi-fi/easter-egg/gelar-sahabat-peta.png)).
- Nama dalam bahasa Inggris: "Friend of Maps".
- Akun yang belum mengetuk balon tidak melihat petunjuk apa pun tentang gelar ini.
- Setelah balon diketuk, balon tidak muncul lagi di akun itu. Balon yang dibiarkan lewat bisa datang lagi.
