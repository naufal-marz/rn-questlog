# Uji Easter Egg dan Gelar "Sahabat Peta" di Staging (Langkah 10.9)

Daftar ini untuk Ryal, dipakai sesudah rilis staging. Isi kolom Hasil dengan "Lolos" atau tuliskan apa yang terjadi.

## Sebelum mulai

- **Database dulu, baru aplikasi.** Migration `20261229000000_sahabat_peta.sql` harus sudah masuk ke database staging sebelum web dan APK yang baru dipasang.
- Di staging tidak ada saklar uji. Easter egg muncul menurut peluang aslinya: 1 dari 30 setiap aplikasi dibuka. Jadi wajar kalau harus membuka aplikasi puluhan kali.
- Di HP, "membuka" berarti menutup aplikasi dari daftar aplikasi terbuka, lalu membukanya lagi. Di web berarti memuat ulang halaman.

## Di komputer sendiri dulu (dengan saklar uji)

Saklar uji memaksa easter egg muncul setiap dibuka. Hanya berlaku di versi uji (debug).

| Yang dilihat | Perintah, dijalankan dari folder proyek |
| --- | --- |
| Balon di Chrome | `C:\Users\Public\rnq-flutter\bin\flutter.bat run -d chrome --no-pub --dart-define=TINGLE=balon` |
| Siluet di Chrome | `C:\Users\Public\rnq-flutter\bin\flutter.bat run -d chrome --no-pub --dart-define=TINGLE=siluet` |
| Balon di emulator | `C:\Users\Public\rnq-flutter\bin\flutter.bat run -d emulator-5554 --no-pub --dart-define=TINGLE=balon` |
| Siluet di emulator | `C:\Users\Public\rnq-flutter\bin\flutter.bat run -d emulator-5554 --no-pub --dart-define=TINGLE=siluet` |

Balon tidak muncul lagi di akun yang sudah pernah mengetuknya. Untuk melihatnya lagi, pakai akun lain.

## Di staging

| No | Yang dicoba | Seharusnya | Hasil |
| --- | --- | --- | --- |
| 1 | Pakai aplikasi seperti biasa | Tidak ada yang terasa lebih lambat atau tersendat | |
| 2 | Kalau balon muncul, perhatikan jalurnya | Masuk dari kanan atas, terbang di belakang kartu dan tombol, berhenti di header tanpa menutupi judul atau tombol | |
| 3 | Kalau balon muncul, ketuk tombol atau kartu yang dilewatinya | Tombol atau kartunya yang bekerja | |
| 4 | Biarkan balonnya | Pergi sendiri. Bisa datang lagi lain kali | |
| 5 | Ketuk balonnya | Kartu "Balon Peta Tersesat" muncul. Ketuk di mana saja untuk menutup | |
| 6 | Buka Karakter | Gelar "Sahabat Peta" ada di bawah nama | |
| 7 | Buka akun yang sama di perangkat lain (HP atau web) | Gelarnya ada juga | |
| 8 | Keluar, lalu masuk lagi | Gelarnya tetap ada | |
| 9 | Buka akun lain yang belum mengetuk balon | Tidak ada gelar, tidak ada ruang kosong, tidak ada petunjuk | |
| 10 | Kalau siluet muncul | Mengintip sekitar 5 detik, tidak menutupi tugas atau tombol, bersembunyi kalau disentuh | |
| 11 | Matikan animasi di pengaturan HP, lalu buka aplikasi berkali-kali | Easter egg tidak muncul | |

## Kesimpulan

- Merek dan jenis HP:
- Browser:
- Catatan:
