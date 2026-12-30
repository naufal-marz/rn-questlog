# Uji perkenalan, Selamat Datang, splash, dan petunjuk (tahap 10.8)

Daftar pertama untuk Bagian A, daftar kedua untuk petunjuk pertama kali (Bagian B).

Cara melihat tanpa keluar akun (hanya versi debug):

- Perkenalan: `C:\Users\Public\rnq-flutter\bin\flutter.bat run --no-pub --dart-define=AWAL=perkenalan`
- Selamat Datang: `C:\Users\Public\rnq-flutter\bin\flutter.bat run --no-pub --dart-define=AWAL=selamat`

Tambahkan `--dart-define=WEB_URL=https://rn-questlog.web.app` kalau ingin alamat web ikut tampil.

| No | Yang dicoba | Yang diharapkan | Hasil |
| --- | --- | --- | --- |
| 1 | Tutup aplikasi, buka lagi | Ikon, lalu logo bernama, lalu tebasan pedang, sekitar 1 detik | |
| 2 | Sama, dengan tema gelap | Warna gelap, tidak berkedip putih | |
| 3 | Pasang baru tanpa akun (HP) | Perkenalan 5 halaman, Izin Pengingat, lalu Daftar atau Masuk | |
| 4 | Di Perkenalan: geser, panah, titik, tombol Kembali | Pindah halaman dengan halus | |
| 5 | Tekan Lewati, tutup, buka lagi | Perkenalan tidak muncul lagi | |
| 6 | Keluar akun | Langsung ke Masuk, tanpa Perkenalan | |
| 7 | Daftar akun baru (HP dan web) | Selamat Datang muncul sekali | |
| 8 | Di Selamat Datang: coba tiga pilihannya | Rencanakan hari ini, Papan Quest, atau Hari Ini | |
| 9 | Ketuk notifikasi pengingat saat aplikasi tertutup | Sesudah splash, halaman tujuannya terbuka | |
| 10 | Web: buka alamat `/#/habit` langsung | Sesudah splash, langsung di Habit | |

## Petunjuk pertama kali (Bagian B)

Agar semua petunjuk muncul lagi: buka Karakter, lalu Pengaturan, lalu tekan "Petunjuk / Ulangi".

| No | Yang dicoba | Yang diharapkan | Hasil |
| --- | --- | --- | --- |
| 11 | Selesaikan satu tugas di Hari Ini | Petunjuk Daily Quest | |
| 12 | Sesudah nomor 11, buka Hari Ini yang ada tugasnya (HP) | Petunjuk geser untuk menghapus | |
| 13 | Buka Weekly, lalu subtab Questline | Petunjuk Questline | |
| 14 | Buka tab Habit | Petunjuk tiga jenis habit | |
| 15 | Buka Karakter, lalu Pilih Class | Petunjuk Class | |
| 16 | HP: di Weekly, buka hari yang punya tugas belum selesai. Web: buka Weekly subtab Minggu | Petunjuk memindahkan tugas | |
| 17 | Lihat tugas yang sudah lewat harinya (Rencanakan Hari Ini langkah 1, Review Minggu langkah 2, atau Detail Tugas) | Petunjuk tugas Terlewat | |
| 18 | Tutup petunjuk dengan "Mengerti", ketuk bagian gelap, atau tombol Kembali / Esc | Tertutup, dan tidak muncul lagi | |
| 19 | Sesudah dilihat di HP, buka halaman yang sama di web dengan akun yang sama | Petunjuk itu tidak muncul lagi | |
| 20 | Coba tema gelap, bahasa Indonesia, dan huruf besar | Teks terbaca dan tombol "Mengerti" terlihat | |
