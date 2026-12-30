# Uji perkenalan, Selamat Datang, dan splash (tahap 10.8 Bagian A)

Petunjuk pertama kali (Bagian B) belum dibuat, jadi belum ada di daftar ini.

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
