# Rencana Tahap 8: To-Do List

Status: **selesai, 25 Desember 2026. Semua langkah 8.1 sampai 8.8 sudah dirilis ke staging dan lolos uji Ryal di HP asli dan Chrome.** Yang menyusul: kode desain web baru untuk Hari Ini, Tambah Cepat, dan Detail Tugas. Susunan langkah disetujui Ryal, 24 Desember 2026. Branch kerja: `build-todo-list`.

Target di [grandplan.md](grandplan.md): selesai 1 Januari 2027. Fondasi sudah selesai, jadi tahap ini bisa dimulai lebih awal.

## Hasil akhir tahap ini

Pengguna bisa mencatat tugas, merencanakan hari dan minggu, serta memecah pekerjaan besar menjadi langkah kecil. Semuanya jalan di Android dan web, termasuk saat offline, dengan tampilan Relik Kuno.

## Yang belum dikerjakan di tahap ini

| Bagian | Dikerjakan di |
| --- | --- |
| XP, level, Daily Quest, Api semangat, Naik Level, Class | Tahap 9 |
| Habit, termasuk bagian habit di Hari Ini, Rencanakan Hari Ini, dan Review Minggu | Tahap 9 |
| Kartu karakter di Hari Ini | Tahap 9 |
| Karakter, menu Tampilan (tema), Akun dan Sinkronisasi | Tahap 9 (usulan) |
| Perkenalan aplikasi (dengan animasi), Selamat Datang, petunjuk pertama kali, Tentang Aplikasi, splash screen, easter egg Tingle | Tahap 10 |
| Ikon aplikasi Android dan ikon tab browser | Tahap 9 (dimajukan atas permintaan Ryal) |
| Halaman home web, dan alamat versi web di aplikasi Android ([daftar-layar.md](../rancangan-aplikasi/daftar-layar.md)) | Tahap 10 (usulan) |
| Tampilan Masuk dan Daftar disamakan dengan mockup (sekarang masih polos) | Tahap 10 |

Kesulitan tugas (mudah, sedang, sulit) sudah disimpan sejak tahap ini, sehingga tahap 9 tinggal menghitung XP-nya.

## Langkah kerja

Dikerjakan satu langkah demi satu langkah, seperti Fondasi. Tiap langkah: saya jabarkan rinciannya, Ryal setuju, kode ditulis dan diuji, Ryal mencoba lalu commit.

Urutannya mengikuti [tujuan utama](../tujuan-utama.md): yang paling penting untuk produktivitas dikerjakan lebih dulu.

| Langkah | Isi | Selesai jika | Target |
| --- | --- | --- | --- |
| 8.1 Komponen dasar | Bagian tampilan yang dipakai berulang: header, panel, tombol, kotak centang, lembar bawah, batang kemajuan, penanda sinkron dan tarik ke bawah, serta animasi pindah halaman | Tampil sama dengan mockup di terang dan gelap | 25 Des |
| 8.2 Tambah dan detail tugas | Tambah Cepat (21) dan Detail Tugas (22): hari, tenggat, prioritas, kesulitan, kategori, catatan, sub-tugas, hapus dengan Urungkan | Semua isian tersimpan dan tersinkron antara HP dan web | 26 Des |
| 8.3 Hari Ini | Layar 04: Fokus (maksimal 3, dipilih lewat layar 05-3), Terlambat, Tugas lain, Selesai, dan keadaan kosong | Daftar langsung berubah saat tugas dicentang atau diubah | 27 Des |
| 8.4 Weekly | Minggu (08), Rencanakan Minggu (09), Review Minggu (10) | Satu minggu bisa direncanakan lalu ditutup dengan review | 28-29 Des |
| 8.5 Questline | Daftar, buat, dan detail (11, 12, 13), dua bentuk, Kirim ke minggu ini, label questline di daftar tugas | Questline bisa dipecah dan kemajuannya naik saat tugas selesai | 29-30 Des |
| 8.6 Rencanakan Hari Ini | Layar 05: bereskan kemarin, pilih tugas, pilih fokus. Muncul sekali sehari | Muncul otomatis sekali sehari dan bisa dilewati | 31 Des |
| 8.7 Cari dan Kategori | Cari dan Filter (07), Kategori (19) | Tugas bisa dicari, kategori sendiri bisa dibuat dan dihapus tanpa menghilangkan tugas | 31 Des |
| 8.8 Web, Papan Quest, uji akhir | Tata letak layar lebar, Template Quest (06), uji sembilan alur yang menyangkut tugas, rilis ke staging | Lolos di emulator, Chrome, HP asli, dan web staging | 1 Jan |

Target di atas padat dan bergantung pada seberapa cepat tiap langkah bisa dicoba.

**Kalau tertinggal**, yang dikurangi berurutan: Template Quest, kategori buatan sendiri, filter di layar Cari, lalu tata letak web untuk layar lebar. Weekly dan Questline tidak dikurangi.

## Keputusan untuk langkah berikutnya

- **8.6 Rencanakan Hari Ini:** pada hari pendaftaran, yang tampil cukup halaman Selamat Datang. Rencanakan Hari Ini baru muncul otomatis mulai besoknya (Ryal, 25 Desember 2026).
- **Ajakan mingguan:** Review Minggu dan Rencanakan Minggu tidak terbuka otomatis, cukup berupa ajakan (Ryal, 25 Desember 2026).
- **Review dan rencana berdekatan:** setelah review selesai, pengguna langsung diarahkan merencanakan minggu berikutnya, supaya yang terlewat bisa langsung dijadwalkan (Ryal, 25 Desember 2026). Ajakannya hanya satu untuk keduanya, karena satu rangkaian, dan dikerjakan di 8.6 (diputuskan Ryal, 25 Desember 2026).
- **8.5 sampai 8.8 dikerjakan berurutan tanpa menunggu persetujuan per langkah** (Ryal, 25 Desember 2026). Uji akhir dan rilis ke staging menunggu Ryal. Laporannya per langkah, lengkap dengan cara mengetes.

## Animasi (permintaan Ryal, 24 Desember 2026)

Angka di bawah adalah nilai awal dan bisa disesuaikan setelah dicoba di HP. *Ease in/ease out* artinya gerak yang pelan di awal dan di akhir. Kalau pengguna mematikan animasi di perangkatnya, semuanya langsung tampil tanpa gerak.

| Animasi | Yang terlihat | Dikerjakan di |
| --- | --- | --- |
| Pindah halaman dan pindah tab | Halaman lama memudar keluar, halaman baru memudar masuk, dengan ease in/ease out, sekitar 250 milidetik. Menu bawah dan tombol + tetap diam | 8.1 (selesai) |
| Pindah halaman, ditambah gerakan bergeser | Sambil memudar, isi halaman bergeser sedikit ke kiri atau kanan mengikuti letak tab. Arah lengkapnya di [rincian 8.2](todo-list-8-2.md) | 8.2, lalu berlaku di semua layar |
| Perkenalan (section A), saat masuk | Gambar, judul, dan kalimat muncul berurutan: memudar sambil naik sedikit | Tahap 10 |
| Perkenalan, saat keluar | Isi halaman memudar mengikuti geseran jari, tombol kiri dan kanan, atau titik penanda, lalu halaman berikutnya masuk. Rinciannya di [tema-ui.md](../rancangan-aplikasi/tema-ui.md), bagian Animasi Perkenalan | Tahap 10 |

Lembar bawah tetap muncul dari bawah seperti di mockup.

## Loading (permintaan Ryal, 24 Desember 2026)

Status: **desainnya final (Ryal, 24 Desember 2026).** Kodenya selesai dibuat bersama 8.3. Rincian dan hasil ujinya di [loading.md](loading.md).

**Alasannya:** di beberapa HP atau web, halaman mungkin butuh waktu lama untuk tampil. Pengguna perlu tahu bahwa aplikasi sedang bekerja, bukan macet.

| Tempat | Yang terlihat |
| --- | --- |
| Layar penuh | Logo dan garis cahaya, seperti splash screen |
| Area isi halaman | Tiga permata, tanpa tulisan. Header dan menu bawah tetap tampil |
| Dalam tombol | Tulisan "Sedang memuat" dengan titik yang bergerak |

Gambar, ukuran, gerak, dan aturan lengkapnya (termasuk tampilan gagal memuat) ada di [tema-ui.md](../rancangan-aplikasi/tema-ui.md), bagian Loading.

## Hubungan dengan mockup hi-fi

Mockup hi-fi sudah **disetujui Ryal, 24 Desember 2026**, jadi tampilan tiap langkah sudah punya acuan (daftarnya di [mockup-hi-fi.md](../rancangan-aplikasi/mockup-hi-fi.md)).

| Langkah | Mockup yang dibutuhkan |
| --- | --- |
| 8.1 | Cukup [tema-ui.md](../rancangan-aplikasi/tema-ui.md), sudah final |
| 8.2, 8.3, 8.6 | Section B |
| 8.4 | Section C |
| 8.5 | Section D |
| 8.7, Template Quest di 8.8 | Section F |
| Tata letak web di 8.8 | Gambar web di section F (baru versi terang) |

Jika mockup nanti diubah setelah kodenya jadi, yang diubah hanya tampilannya. Data dan alurnya tidak terpengaruh.

## Catatan teknis

- **Database tidak perlu diubah.** Semua kolom untuk tahap ini sudah dibuat di Fondasi ([database.md](../rancangan-aplikasi/database.md)).
- **Penghapusan saat offline** dikerjakan oleh aplikasi: menghapus questline ikut menghapus kelompok, tugas, dan sub-tugasnya. Menghapus kategori sendiri memindahkan isinya ke kategori bawaan.
- **Pergantian hari** mengikuti jam perangkat. Tugas di sekitar tengah malam diuji khusus.
- **Teks** ditulis dalam dua bahasa (Indonesia dan Inggris).
- **Tidak ada layanan berbayar baru.** Kalau butuh paket Flutter tambahan, disebut di rincian langkahnya.

## Cara menguji tiap langkah

1. Tes otomatis untuk aturan baru, misalnya maksimal 3 fokus dan tugas terlambat.
2. Claude Code mencoba di emulator dan Chrome.
3. Ryal mendapat daftar langkah singkat untuk mencobanya sendiri.
4. Setiap layar diperiksa: langsung berubah tanpa refresh, jalan saat offline, terang dan gelap.

## Rincian tiap langkah

- [8.1 Komponen dasar](todo-list-8-1.md) (selesai)
- [8.2 Tambah dan detail tugas](todo-list-8-2.md)
- [Loading](loading.md)
- [8.3 Hari Ini](todo-list-8-3.md) (selesai)
- [8.4 Weekly, dan desain baru Hari Ini](todo-list-8-4.md)
- [8.5 Questline](todo-list-8-5.md)
- [8.6 Rencanakan Hari Ini dan ajakan mingguan](todo-list-8-6.md)
- [8.7 Cari, Filter, dan Kategori](todo-list-8-7.md)
- [8.8 Tampilan komputer, Papan Quest, dan Paket Persiapan](todo-list-8-8.md)

Semua commit, push, dan merge tetap dikerjakan Ryal.
