# Alur Pengguna

Status: **disetujui Ryal** (23 Desember 2026), lalu disesuaikan dengan mockup hi-fi yang disetujui pada 24 Desember 2026.

Dokumen ini menjelaskan langkah pengguna dari satu layar ke layar lain. Angka dalam kurung adalah nomor layar di [daftar-layar.md](daftar-layar.md). Gambarnya ada di [mockup-hi-fi.md](mockup-hi-fi.md).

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
Splash screen, setiap aplikasi dibuka
   |
   v
Perkenalan Aplikasi (24), sekali saja, khusus Android
   |
   v
Izin Pengingat (25), sekali saja, khusus Android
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
     |- Cari dan Filter (7)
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
     |- Tampilan (17-2)
     |- Notifikasi (17-4), khusus Android
     |- Petunjuk: memunculkan lagi semua petunjuk
     |- Akun dan Sinkronisasi (20) -> Keluar -> Masuk (1)
     '- Tentang Aplikasi (17-3)

   Dari semua tab: tombol + -> Tambah Cepat (21), kecuali tab Habit -> Tambah Habit (15)
   Dari tugas mana pun: ketuk -> Detail Tugas (22)
   Saat XP cukup: Naik Level (23) muncul sendiri. Di level 5 -> Pilih Class (18)

   Ketuk notifikasi di HP:
     |- Rencanakan harimu -> Rencanakan Hari Ini (5)
     |- Daily Quest belum selesai -> Hari Ini (4)
     '- Saatnya Review Minggu -> Review Minggu (10)
```

## Alur 1: Pertama kali memakai aplikasi

**Tujuan:** punya satu tugas untuk dikerjakan dalam waktu kurang dari 2 menit.

1. Buka aplikasi yang baru dipasang. Perkenalan Aplikasi (24) menjelaskan manfaatnya dalam lima halaman, dan bisa dilewati. Setelahnya, Izin Pengingat (25) menawarkan notifikasi, dan boleh dijawab Nanti saja.
2. Pilih Daftar (2), atau Masuk (1) jika sudah punya akun.
3. Isi nama karakter, email kampus, password, dan konfirmasi password.
4. Selamat Datang (3): pilih Rencanakan hari ini atau Ambil dari Papan Quest.
5. Tambah minimal satu tugas, lalu sampai di Hari Ini (4).

**Kalau sudah punya akun:** setelah Masuk (1), langsung ke Hari Ini (4).

**Di web:** mulai dari [halaman home](daftar-layar.md#halaman-home-web), yang juga memuat isi perkenalan. Dari sana pilih Mulai gratis atau Daftar (2), atau Masuk (1). Setelah keluar akun, pengguna kembali ke halaman home.

**Kalau tidak ada internet:** daftar dan masuk pertama kali butuh koneksi, jadi aplikasi menjelaskannya dan menyediakan tombol Coba lagi. Setelah masuk, aplikasi bisa dipakai offline.

## Alur 2: Memulai hari

**Tujuan:** tahu apa yang dikerjakan hari ini.

1. Buka aplikasi. Rencanakan Hari Ini (5) terbuka sendiri, sekali sehari.
2. Bereskan sisa kemarin, termasuk habit yang lupa diisi. Mulai tahap 10, tugas yang tenggatnya sudah lewat juga bisa dibiarkan terlewat ([tugas-terlewat.md](../plan/tugas-terlewat.md)).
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

Untuk melengkapi tugas, ketuk tugasnya dan buka Detail Tugas (22). Di sana tugas juga bisa dipecah menjadi sub-tugas, misalnya "Buat laporan" menjadi "cari referensi", "tulis draf", dan "rapikan". Perubahan tersimpan otomatis. Ketuk **Simpan** untuk menutup lembarnya.

**Kalau ingin menghapus tugas:** di HP, geser kartu tugas ke kiri sampai mentok lalu lepas. Di web, arahkan mouse ke tugasnya, lalu klik ikon tempat sampah yang muncul di sisi kanan. Keduanya juga bisa lewat tombol hapus di Detail Tugas. Ada pilihan "Urungkan" beberapa detik.

## Alur 4: Menyelesaikan tugas dan mendapat hadiah

1. Centang tugas di layar mana pun. Di Detail Tugas, ketuk lingkaran di kiri judul. Nama tugas tercoret, lalu tugasnya pindah ke Selesai dengan halus.
2. Muncul "+25 XP" (sesuai kesulitan) dan batang XP bertambah.
3. Tugas ketiga hari itu menyelesaikan Daily Quest: bonus XP dan Api semangat bertambah.
4. Jika XP cukup, muncul Naik Level (23). Lanjutannya ada di Alur 10.

**Kalau punya sub-tugas:** centang satu per satu di Detail Tugas (22), atau di HP lewat tombol dropdown di kartu tugasnya. Setelah semuanya selesai, aplikasi menawarkan untuk menyelesaikan tugasnya. XP diberikan saat itu.

**Kalau salah centang:** buka bagian Selesai, lalu ketuk lingkaran tugasnya lagi. XP-nya ikut ditarik kembali.

## Alur 5: Merencanakan minggu

**Tujuan:** tahu 1-3 hal yang harus beres minggu ini dan kapan mengerjakannya.

1. Tab Weekly, pilih Minggu (8), ketuk Rencanakan Minggu (9).
2. Tentukan nasib sisa minggu lalu.
3. Pilih 0-5 fokus.
4. Sebar tugas ke hari-hari.
5. Kembali ke Minggu (8) dengan minggu yang sudah terisi.

## Alur 6: Review minggu

**Tujuan:** menutup minggu tanpa tugas yang tercecer.

1. Di hari Minggu, tombol Review ditonjolkan di Minggu (8), ada baris info di Rencanakan Hari Ini (5), dan ada notifikasi di Hari Ini (4). Tombol "Review" di keduanya langsung membuka langkah 2.
2. Lihat yang selesai.
3. Putuskan yang tertunda: jadwalkan ulang, simpan, atau hapus. Mulai tahap 10, tugas yang tenggatnya sudah lewat juga bisa dibiarkan terlewat ([tugas-terlewat.md](../plan/tugas-terlewat.md)).
4. Lihat rekap habit dan terima bonus XP.
5. Lanjut ke Rencanakan minggu depan (9), atau berhenti di sini.

Yang tertunda sudah dibereskan di sini, jadi pertanyaan yang sama tidak muncul lagi di Rencanakan Minggu.

**Gambar alurnya per halaman:** [hari Minggu](../../mockup-hi-fi/alur/alur-hari-minggu.png) dan [hari Senin](../../mockup-hi-fi/alur/alur-hari-senin.png).

**Urutan hari Senin:** halaman pembuka "Minggu baru dimulai!", Review Minggu (10), Rencanakan Minggu (9), Rencanakan Hari Ini (5), lalu Hari Ini (4). "Nanti saja" langsung menuju Rencanakan Hari Ini.

**Kalau minggu lalu terlewat:** ajakannya muncul lagi di hari Senin, dan review masih bisa diisi sampai Sabtu lewat tombol di Weekly. Tidak ada hukuman.

## Alur 7: Memecah questline

**Tujuan:** mengubah pekerjaan besar menjadi langkah kecil yang jelas.

1. Tab Weekly, pilih Questline (11), ketuk Buat Questline (12).
2. Isi tujuan dan tenggat.
3. Tulis 2-5 milestone.
4. Tulis tugas kecil untuk milestone pertama.
5. Sampai di Detail Questline (13), ketuk **Kirim ke minggu ini**. Yang dikirim hanya tugas yang belum punya hari dari milestone yang sedang berjalan.
6. Tugasnya masuk ke Belum dijadwalkan di Minggu (8). Setelah diberi hari, tugas itu muncul di Hari Ini (4) dengan label nama questline.
7. Setiap tugas selesai, batang kemajuan questline bertambah.

**Kalau memilih bentuk Daftar:** langkah 3 dan 4 diganti dengan membuat kelompok, misalnya mata kuliah, lalu mengisi tugas dan tenggatnya. Tidak ada Kirim ke minggu ini. Hari mengerjakan dipilih di Detail Tugas (22) atau Rencanakan Minggu (9).

**Kalau menghapus questline, milestone, atau kelompok:** muncul popup yang menyebut jumlah tugas yang ikut terhapus. XP yang sudah didapat tidak hilang.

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

**Kalau ingin menyinkronkan sekarang juga:** tarik layar ke bawah, atau tekan tombol refresh di web. Saat offline, muncul pesan singkat bahwa data tetap tersimpan di perangkat.

## Alur 10: Naik level dan memilih class

1. XP cukup, lalu popup Naik Level (23) muncul sendiri.
2. Di level 5, ketuk **Pilih Class** untuk membuka layar 18, atau **Nanti saja** untuk kembali bekerja. Di level lain cukup ketuk **Lanjut**.
3. Pilih Scholar, Warrior, Monk, atau Druid. Tugas yang kategorinya sesuai mendapat bonus XP 20%.

**Kalau tadi memilih Nanti saja:** Pilih Class selalu bisa dibuka dari Karakter (17). Class juga boleh diganti kapan saja.

## Alur 11: Mengganti tema

1. Tab Karakter (17), ketuk **Tampilan**.
2. Pilih Ikuti perangkat, Terang, atau Gelap (17-2). Tema langsung berubah dengan halus, tanpa tombol Simpan.

Pilihan ini hanya berlaku di perangkat tersebut.

## Alur 12: Keluar dari akun

1. Tab Karakter (17), ketuk **Keluar** di ujung bawah. Tombolnya juga ada di Akun dan Sinkronisasi (20).
2. Muncul pertanyaan "Keluar dari akun?". Ketuk **Keluar** untuk kembali ke Masuk (1).

**Kalau masih ada perubahan yang belum terkirim:** muncul popup (20-3). Pilihan utamanya **Batal**, supaya pengguna bisa menyambungkan internet dulu. Memilih "Tetap keluar dan buang perubahan" akan menghilangkan perubahan itu.

## Petunjuk pertama kali

Petunjuk muncul di tengah alur, tepat saat dibutuhkan, dan masing-masing hanya sekali per akun:

| Saat pengguna | Petunjuk yang muncul |
| --- | --- |
| Menyelesaikan tugas pertamanya | Daily Quest (04-4) |
| Membuka Questline pertama kali | Questline (11-2) |
| Membuka tab Habit pertama kali | Tiga jenis habit (14-2) |
| Membuka Pilih Class pertama kali | Class (18-2) |
| Membuka hari di Weekly (HP) atau Weekly (web) yang berisi tugas belum selesai | Tarik dan lepas (08-3), tahap 10 |
| Pertama kali bertemu tugas lewat tenggat di layar yang punya pilihan Terlewat | Tugas Terlewat (05-4), tahap 10 |

Ketuk **Mengerti** atau bagian yang redup untuk menutupnya. Untuk melihatnya lagi, buka Karakter (17), lalu ketuk **Petunjuk**.

## Easter egg: Balon Peta Tersesat

1. Sesekali, balon pembawa peta terbang masuk dari pojok kanan atas dan berhenti di header. Ini bisa terjadi di kelima tab, di HP dan web.
2. Pengguna **mengetuk balonnya**, lalu kartu cerita terbuka dan akunnya mendapat gelar "Sahabat Peta".
3. Ketuk di mana saja untuk menutup kartu dan kembali ke halaman tadi.
4. Gelarnya terlihat di Karakter (17), di dekat nama. Balon tidak muncul lagi di akun itu.

**Kalau balonnya tidak diketuk:** balon pergi sendiri dan kartunya tidak muncul. Balon bisa datang lagi di lain waktu.

Easter egg kedua, siluet hijau, hanya mengintip sebentar lalu bersembunyi. Tidak ada layar yang terbuka. Aturannya ada di [tema-ui.md](tema-ui.md), bagian Easter egg.
