# Alur Pengguna

Status: **disetujui Ryal** (23 Desember 2026).

Dokumen ini menjelaskan langkah pengguna dari satu layar ke layar lain. Angka dalam kurung adalah nomor layar di [daftar-layar.md](daftar-layar.md).

## Gambaran satu minggu

```
Awal minggu      Rencanakan Minggu (9)
                        |
Setiap hari      Rencanakan Hari Ini (5) -> kerjakan di Hari Ini (4) -> dapat XP
                        |
Akhir minggu     Review Minggu (10) -> kembali ke Rencanakan Minggu (9)
```

Questline mengisi rencana minggu dengan tugas-tugas kecil. Habit muncul di Hari Ini setiap harinya.

## Peta navigasi

```
Perkenalan Aplikasi (24), sekali saja, khusus Android
   |
   v
Masuk (1) <-> Daftar (2) -> Selamat Datang (3)
   |                            |
   +------------+---------------+
                v
   HARI INI (4)
     |- Rencanakan Hari Ini (5)
     |- Template Quest: Paket Harian (6)
     '- Cari dan Filter (7)

   WEEKLY
     |- Minggu (8)
     |    |- Template Quest: Paket Persiapan (6)
     |    |- Rencanakan Minggu (9)
     |    '- Review Minggu (10)
     '- Questline (11)
          |- Buat Questline (12)
          '- Detail Questline (13)

   HABIT (14)
     |- Tambah/Ubah Habit (15)
     '- Detail Habit (16)

   KARAKTER (17)
     |- Pilih Class (18)
     |- Kategori (19)
     '- Akun dan Sinkronisasi (20)

   Dari semua tab: tombol + -> Tambah Cepat (21), kecuali tab Habit -> Tambah Habit (15)
   Dari tugas mana pun: ketuk -> Detail Tugas (22)
```

## Alur 1: Pertama kali memakai aplikasi

**Tujuan:** punya satu tugas untuk dikerjakan dalam waktu kurang dari 2 menit.

1. Buka aplikasi yang baru dipasang. Perkenalan Aplikasi (24) menjelaskan manfaatnya dalam lima halaman, dan bisa dilewati.
2. Pilih Daftar (2), atau Masuk (1) jika sudah punya akun.
3. Isi nama karakter, email kampus, password, dan konfirmasi password.
4. Selamat Datang (3): pilih Rencanakan hari ini atau Ambil dari Papan Quest.
5. Tambah minimal satu tugas, lalu sampai di Hari Ini (4).

**Kalau sudah punya akun:** setelah Masuk (1), langsung ke Hari Ini (4).

**Di web:** mulai dari Masuk (1), tanpa Perkenalan Aplikasi.

**Kalau tidak ada internet:** daftar dan masuk pertama kali butuh koneksi, jadi aplikasi menjelaskannya dan menyediakan tombol Coba lagi. Setelah masuk, aplikasi bisa dipakai offline.

## Alur 2: Memulai hari

**Tujuan:** tahu apa yang dikerjakan hari ini.

1. Buka aplikasi. Rencanakan Hari Ini (5) terbuka sendiri, sekali sehari.
2. Bereskan sisa kemarin, termasuk habit yang lupa diisi.
3. Pilih tugas untuk hari ini dari rencana minggu.
4. Pilih maksimal 3 fokus.
5. Sampai di Hari Ini (4), siap bekerja.

**Kalau sedang buru-buru:** ketuk Lewati. Rencanakan Hari Ini masih bisa dibuka dari layar Hari Ini.

**Kalau minggu ini belum direncanakan:** ada tautan "Rencanakan minggu dulu" menuju layar 9. Tidak dipaksa.

## Alur 3: Menambah tugas

**Tujuan:** mencatat tugas dalam beberapa detik.

1. Ketuk + di tab mana pun (21).
2. Tulis nama tugas, lalu simpan. Pilihan lain boleh dilewati.
3. Kotak tetap terbuka untuk tugas berikutnya. Tutup jika selesai.

Untuk melengkapi tugas, ketuk tugasnya dan buka Detail Tugas (22). Di sana tugas juga bisa dipecah menjadi sub-tugas, misalnya "Buat laporan" menjadi "cari referensi", "tulis draf", dan "rapikan".

## Alur 4: Menyelesaikan tugas dan mendapat hadiah

1. Centang tugas di layar mana pun.
2. Muncul "+25 XP" (sesuai kesulitan) dan batang XP bertambah.
3. Tugas ketiga hari itu menyelesaikan Daily Quest: bonus XP dan Api semangat bertambah.
4. Jika XP cukup, muncul Naik Level (23).

**Kalau punya sub-tugas:** centang satu per satu di Detail Tugas (22). Setelah semuanya selesai, aplikasi menawarkan untuk menyelesaikan tugasnya. XP diberikan saat itu.

**Kalau salah centang:** centang bisa dibatalkan, dan XP-nya ikut ditarik kembali.

## Alur 5: Merencanakan minggu

**Tujuan:** tahu 1-3 hal yang harus beres minggu ini dan kapan mengerjakannya.

1. Tab Weekly, pilih Minggu (8), ketuk Rencanakan Minggu (9).
2. Tentukan nasib sisa minggu lalu.
3. Pilih 1-3 fokus.
4. Sebar tugas ke hari-hari.
5. Kembali ke Minggu (8) dengan minggu yang sudah terisi.

## Alur 6: Review minggu

**Tujuan:** menutup minggu tanpa tugas yang tercecer.

1. Mulai Sabtu, tombol Review Minggu ditonjolkan di Minggu (8), dan ada ajakan kecil di Hari Ini (4).
2. Lihat yang selesai.
3. Putuskan yang tertunda: jadwalkan ulang, simpan, atau hapus.
4. Lihat rekap habit dan terima bonus XP.
5. Lanjut ke Rencanakan minggu depan (9), atau berhenti di sini.

Yang tertunda sudah dibereskan di sini, jadi pertanyaan yang sama tidak muncul lagi di Rencanakan Minggu.

**Kalau minggu lalu terlewat:** review masih bisa diisi sampai hari Senin. Tidak ada hukuman.

## Alur 7: Memecah questline

**Tujuan:** mengubah pekerjaan besar menjadi langkah kecil yang jelas.

1. Tab Weekly, pilih Questline (11), ketuk Buat Questline (12).
2. Isi tujuan dan tenggat.
3. Tulis 2-5 milestone.
4. Tulis tugas kecil untuk milestone pertama.
5. Sampai di Detail Questline (13), ketuk **Kirim ke minggu ini**.
6. Tugasnya muncul di Minggu (8) dan Hari Ini (4) dengan label nama questline.
7. Setiap tugas selesai, batang kemajuan questline bertambah.

**Kalau satu milestone selesai:** aplikasi mengajak mengisi tugas untuk milestone berikutnya.

**Kalau semua tugas selesai:** aplikasi bertanya apakah questline sudah selesai atau masih ada yang kurang.

## Alur 8: Menjalankan habit

1. Tab Habit (14), ketuk tambah, pilih tipe, isi formulir (15).
2. Setiap hari, tekan tombolnya dari Hari Ini (4) atau Habit (14):
   - **Latihan:** tekan **+** saat dilakukan. Dapat XP kecil. Jika terlewat, tidak ada peringatan atau sanksi.
   - **Godaan:** tekan **-** hanya saat terlanjur dilakukan. Jika tidak ditekan, hari itu dianggap bersih.
   - **Ikrar:** tekan **+** jika dijalankan, atau **-** jika tidak dilakukan.
3. Riwayat dan rekor terbaik terlihat di Detail Habit (16).

**Setelah menekan -:** pesannya menyemangati dan rekor terbaik tetap tersimpan. Streak kembali 0, sedangkan XP tidak berkurang.

**Kalau lupa:** kemarin masih bisa diisi. Streak baru dianggap putus setelah batas itu lewat.

## Alur 9: Memakai aplikasi saat offline

1. Koneksi putus. Tanda offline kecil muncul, semua fitur tetap berjalan.
2. Perubahan disimpan di perangkat.
3. Koneksi kembali. Perubahan terkirim sendiri dan tandanya hilang.

Jumlah perubahan yang belum terkirim bisa dilihat di Akun dan Sinkronisasi (20).
