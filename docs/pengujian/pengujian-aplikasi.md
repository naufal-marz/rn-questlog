# Pengujian Aplikasi

Topik 7 tahap arsitektur. Status: **ditetapkan Ryal, 24 Desember 2026.** Target waktu buka boleh disesuaikan setelah diukur. Sinkronisasi punya dokumen sendiri: [uji-sinkronisasi.md](uji-sinkronisasi.md).

## Tujuan

Memastikan aplikasi benar, cepat, aman, dan mudah dipakai sebelum dirilis, dengan ukuran yang jelas supaya "lolos" tidak bergantung pada perasaan.

## Jenis pengujian

| Jenis | Dikerjakan oleh | Yang diperiksa |
| --- | --- | --- |
| Tes otomatis | GitHub Actions dan Claude Code | Aturan game, perilaku layar penting, aturan akses database, dan aplikasi bisa dibuat |
| Uji fitur | Claude Code, lalu Ryal | Fitur baru sesuai rancangan, di Android dan web |
| Uji alur | Ryal | Sembilan alur di [alur-pengguna.md](../rancangan-aplikasi/alur-pengguna.md) dari awal sampai akhir |
| Uji pengguna | 3-5 teman | Aplikasi bisa dipakai tanpa dijelaskan |

## Parameter dan syarat lolos

| Parameter | Cara mengukur | Lolos jika |
| --- | --- | --- |
| Tes otomatis | Hasil GitHub Actions | 100% lolos |
| Aturan XP, level, streak | Tes otomatis untuk setiap aturan di fitur.md | Setiap aturan punya tes, semuanya lolos |
| Fungsi | Jalankan sembilan alur | Semua alur selesai di Android dan web |
| Tampilan langsung berubah | Log waktu | Di bawah 0,3 detik, tanpa refresh |
| Alamat web di aplikasi Android | Buka alamat yang tertulis di Karakter, lalu masuk dengan akun yang sama | Web terbuka dan tugasnya sama dengan di HP |
| Waktu buka aplikasi | Stopwatch, versi rilis di HP asli | Paling lama 3 detik sampai Hari Ini tampil |
| Waktu buka web | Alat pengembang Chrome, kunjungan pertama, Wi-Fi | Paling lama 5 detik |
| Kelancaran | Gulir daftar berisi 500 tugas, diukur dengan Flutter DevTools | Kurang dari 5% gambar terlambat tampil |
| Kerapian tampilan | HP kecil, huruf besar, serta Bahasa Indonesia dan Inggris | Tidak ada teks terpotong atau tombol yang tidak bisa ditekan |
| Keamanan | Tes otomatis dua akun | Nol data akun lain terbaca atau terubah |
| Kemudahan | Teman mencoba tanpa bantuan | Minimal 4 dari 5 orang (atau semua jika 3 orang) mendaftar dan membuat tugas pertama dalam 2 menit |

## Tingkat bug

| Tingkat | Artinya | Boleh rilis? |
| --- | --- | --- |
| Kritis | Data hilang atau bocor, aplikasi tertutup sendiri, tidak bisa masuk | Tidak |
| Berat | Fitur utama tidak berfungsi dan tidak ada cara lain | Tidak |
| Ringan | Mengganggu, tetapi fitur masih bisa dipakai | Boleh, asal dicatat |

## Kapan dijalankan

| Waktu | Pengujian | Hasilnya menentukan |
| --- | --- | --- |
| Setiap pull request | Tes otomatis | Boleh digabung atau tidak |
| Setiap fitur selesai | Uji fitur di lokal | Boleh naik ke staging atau tidak |
| Sekitar 2 Jan, setelah to-do list selesai | Teman mulai mencoba di staging | Masalah yang perlu diperbaiki lebih awal |
| Tahap 10 (target 4 Jan) | Semua parameter di staging | Boleh naik ke production atau tidak |
| Setelah rilis (target 5 Jan) | Cek singkat di production: masuk, tambah tugas, sinkron | Tetap dipakai atau dikembalikan ke versi sebelumnya |

**Aturan akhir:** aplikasi boleh rilis jika tidak ada bug kritis atau berat, dan parameter tes otomatis, fungsi, tampilan langsung berubah, dan keamanan lolos semua. Parameter lain yang meleset boleh rilis atas keputusan Ryal, dengan catatan.
