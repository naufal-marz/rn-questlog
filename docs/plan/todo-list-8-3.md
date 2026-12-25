# Langkah 8.3: Hari Ini

Status: **selesai dan sudah di-commit Ryal.** Desain Hari Ini versi HP kemudian diperbarui lagi, lihat [langkah 8.4](todo-list-8-4.md): ikon hapus menjadi geser, dan animasinya menjadi coret 0,4 detik, jeda 0,2 detik, melipat 0,3 detik. Kalau berbeda dengan dokumen ini, yang berlaku langkah 8.4. Ryal meminta langkah ini dikerjakan langsung bersama [loading](loading.md), 24 Desember 2026. Bagian dari [rencana tahap 8](todo-list.md).

## Hasil akhirnya

Hari Ini menjawab satu pertanyaan: "Apa yang harus aku kerjakan sekarang?" Yang paling penting ada di atas, dan tugas untuk hari lain tidak ikut tampil.

Acuan: [Hari Ini](../../mockup-hi-fi/section-b/04-1-hari-ini-terisi.png), [saat kosong](../../mockup-hi-fi/section-b/04-2-hari-ini-kosong.png), dan [pilih fokus](../../mockup-hi-fi/section-b/05-3-pilih-fokus.png).

## Isi layar, dari atas

| Bagian | Isinya |
| --- | --- |
| **Fokus** | Paling banyak 3 tugas pilihanmu, sesuai urutan dipilih. Yang sudah selesai tetap di sini dan dicoret. Kalau belum ada fokus, panelnya mengajak memilih |
| **Terlambat** | Tugas yang belum selesai, padahal tenggat atau hari dikerjakannya sudah lewat. Yang paling lama ada di atas. Bagian ini hilang kalau kosong |
| **Tugas lain** | Tugas yang direncanakan hari ini atau tenggatnya hari ini. Prioritas tinggi di atas, sisanya sesuai urutan dicatat |
| **Selesai** | Yang diselesaikan hari ini, selain fokus. Terlipat sampai diketuk |

- Satu tugas hanya muncul di satu bagian.
- Keterangan di bawah nama tugas berisi kategori, hitungan sub-tugas (misalnya 2/5), dan tenggat. Kalau tidak ada sub-tugas dan tenggat, yang ditulis kesulitannya.
- Saat tidak ada tugas, layar bertanya "Apa satu hal terpenting hari ini?" Kotak isiannya membuka Tambah Cepat.
- Lewat tengah malam, isinya berganti sendiri mengikuti jam perangkat.

## Memilih fokus

- Dibuka dari tombol "Pilih fokus" di panel Fokus, atau ikon daftar di kiri atas.
- Nomor 1, 2, dan 3 mengikuti urutan ketukan. Ketuk lagi untuk melepas, dan nomor lainnya merapat.
- Setelah tiga dipilih, tugas lain meredup sampai salah satu dilepas. Kurang dari tiga juga boleh.
- Pilihan baru tersimpan saat menekan **Mulai hari ini**. Tombol Kembali membatalkannya.
- Fokus hanya berlaku untuk hari itu. Tugas yang dipindah ke hari lain otomatis bukan fokus lagi.
- Kalau dua perangkat memilih fokus berbeda saat offline, setelah sinkron yang tampil tetap paling banyak tiga. Sisanya masuk Tugas lain.

## Aturan yang saya tetapkan sendiri

Mockup dan daftar layar belum menyebutkannya. Semuanya mudah diubah kalau Ryal ingin lain.

1. Tugas yang direncanakan kemarin dan belum selesai ikut dihitung **terlambat**, walau tidak punya tenggat. Tanpa ini, tugasnya hilang dari pandangan.
2. Urutan Terlambat dan Tugas lain seperti di tabel atas.
3. Fokus yang selesai tidak dihitung lagi di bagian Selesai.
4. Kalau semua tugas sudah selesai, judul layar kosongnya menjadi "Semua tugas hari ini selesai".

## Yang belum

| Bagian | Kapan |
| --- | --- |
| Tugas untuk besok atau tanpa hari belum bisa dilihat di layar mana pun. Datanya tetap tersimpan | Weekly (8.4) dan Semua Tugas (8.7) |
| Label questline di panel Fokus | 8.5 |
| Tiga langkah Rencanakan Hari Ini. Ikon daftar untuk sementara langsung membuka pilih fokus | 8.6 |
| Ikon cari | 8.7 |
| Tombol Ambil dari Papan Quest | 8.8 |
| Kartu karakter, habit, dan angka XP | Tahap 9 |

## Berkas yang ditulis

| Berkas | Isi |
| --- | --- |
| `features/tugas/today_plan.dart` (baru) | Aturan pembagian tugas ke empat bagian |
| `features/tugas/hari_ini_screen.dart` | Layar 04 |
| `features/tugas/focus_panel.dart` (baru) | Panel Fokus |
| `features/tugas/pilih_fokus_screen.dart` (baru) | Layar 05-3 |
| `features/tugas/task_row.dart` (baru) | Satu baris tugas, dipakai di semua bagian |
| `features/tugas/task.dart`, `task_repository.dart`, `task_labels.dart` | Data fokus, hitungan sub-tugas, dan keterangan tugas |
| `core/time/current_day.dart` (baru) | Tanggal hari ini yang berganti sendiri |
| `core/widgets/relic_medallion.dart` (baru), `relic_checkbox.dart`, `relic_page.dart` | Ikon segi delapan, kotak centang besar, dan tombol di bawah layar |
| `core/navigation/router.dart` | Halaman pilih fokus |
| `app_id.arb`, `app_en.arb`, `test/` | Teks dua bahasa dan tes baru |

Tidak ada paket baru, layanan berbayar, atau perubahan database.

## Hasil uji

Diuji 24 Desember 2026 di emulator Android dan Chrome.

| Yang diuji | Hasil |
| --- | --- |
| Pemeriksaan kode dan 87 tes otomatis, termasuk aturan terlambat dan batas 3 fokus | Lulus |
| Tugas untuk besok tidak tampil; Terlambat, hitungan sub-tugas, dan Selesai benar | Lulus |
| Pilih fokus: urutan nomor, tugas keempat ditolak, tetap ada setelah aplikasi ditutup paksa | Lulus |
| Centang dan fokus sinkron dua arah antara emulator dan Chrome | Lulus, sekitar 1-2 detik |
| Terang dan gelap, Bahasa Indonesia dan Inggris | Lulus, tidak ada teks yang keluar dari tempatnya |

Belum diuji: HP asli, staging, dan pergantian hari lewat tengah malam (aturannya sudah diuji otomatis, tetapi belum ditunggu sungguhan). Dua perangkat yang memilih fokus berbeda saat offline baru diuji lewat tes otomatis.

## Cara mencobanya

1. Ketuk **+**, catat empat tugas untuk hari ini dan satu untuk besok. Yang untuk besok tidak tampil.
2. Ketuk **Pilih fokus**, pilih tiga tugas, lalu **Mulai hari ini**.
3. Centang satu fokus dan satu tugas lain. Fokusnya tetap di panel, dan tugas lain pindah ke Selesai.
4. Buka Chrome dengan akun yang sama dan lihat perubahannya.

## Revisi dari Ryal, 24 Desember 2026

Status: disetujui Ryal pada 25 Desember 2026 pukul 00.02, kodenya sudah ditulis. Tes otomatis dan percobaan di Chrome lulus; percobaan di emulator juga lulus (lihat hasil uji di bawah). Acuan: mockup [04](../../mockup-hi-fi/section-b/04-1-hari-ini-terisi.png), [21](../../mockup-hi-fi/section-b/21-2-tugas-ditambahkan.png), dan [22](../../mockup-hi-fi/section-b/22-detail-tugas.png) yang sudah digambar ulang.

| Bagian | Yang diubah |
| --- | --- |
| Hari Ini | Ikon tempat sampah yang samar di kanan setiap tugas. Di web, ikonnya menjadi terang saat mouse di atasnya. Setelah dihapus, ada Urungkan selama 5 detik, sama seperti di Detail Tugas |
| Detail Tugas | Tombol besar di bawah menjadi **Simpan**: menyimpan perubahan, lalu menutup lembar |
| Detail Tugas | Lingkaran centang di kiri judul tetap seperti sekarang, dan menjadi cara menyelesaikan tugas dari lembar ini (Ryal, 24 Desember 2026) |
| Tambah Cepat | Tulisan "(nama tugas) ditambahkan." berada di tengah |

### Animasi saat tugas dicentang

Permintaan Ryal: tugas yang dicentang tercoret dengan animasi, dan tidak menghilang tiba-tiba.

1. Centangnya tergambar, lalu garis coret berjalan di atas nama tugas dari kiri ke kanan. Kalau namanya lebih dari satu baris, garisnya berjalan baris demi baris. Tulisannya ikut memudar. Lamanya sekitar 0,35 detik.
2. Tugas yang sudah tercoret diam sekitar 0,6 detik, supaya terlihat dan sempat dibatalkan.
3. Untuk Terlambat dan Tugas lain, barisnya melipat dan memudar sekitar 0,3 detik, lalu tugas di bawahnya naik dengan halus. Setelah itu barulah hitungan Selesai bertambah.
4. Tugas di panel Fokus tetap di tempatnya, hanya tercoret.
5. Kalau centangnya dibatalkan, garisnya berjalan mundur. Baris yang kembali dari Selesai muncul dengan halus.

Data tetap tersimpan saat itu juga, jadi hanya tampilannya yang menunggu. Animasi lipat yang sama dipakai saat tugas dihapus. Kalau animasi dimatikan di pengaturan HP, semuanya langsung berpindah.

### Cara menyimpan di Detail Tugas

Ryal memilih **tetap tersimpan otomatis**. Setiap perubahan langsung tersimpan seperti sebelumnya, dan **Simpan** hanya menutup lembar. Ketikan yang belum selesai ikut tersimpan. Karena itu tidak ada pertanyaan Simpan atau Buang saat lembarnya ditutup.

Kartu karakter satu baris di atas Hari Ini dikerjakan di tahap 9. Panel kanan untuk web menunggu tinjauan mockup desktop.

Berkas baru: `fold.dart` (animasi melipat), `strike_text.dart` (garis coret), `delete_task.dart` (hapus dan Urungkan), dan `today_board.dart` (menahan tugas sebentar sebelum pindah). Berkas yang diubah: `task_row.dart`, `hari_ini_screen.dart`, `focus_panel.dart`, `task_detail_sheet.dart`, `quick_add_sheet.dart`, `relic_panel.dart`, teks dua bahasa, dan tesnya. Tidak ada paket baru atau perubahan database.

### Hasil uji revisi, 25 Desember 2026

| Yang diuji | Hasil |
| --- | --- |
| Pemeriksaan kode dan 92 tes otomatis | Lulus |
| Chrome: garis coret, baris melipat, pindah ke Selesai, batal sebelum melipat, centang tiga tugas cepat, judul dua baris | Lulus |
| Chrome: fokus yang dicentang tetap di panel; batal centang dari Selesai | Lulus |
| Chrome: hapus dan Urungkan, ikon menjadi merah saat mouse di atasnya | Lulus |
| Chrome: Simpan menyimpan ketikan lalu menutup lembar; lingkaran judul menandai selesai dan lembar tetap terbuka | Lulus |
| Chrome: tulisan "ditambahkan" di tengah; tampilan "Semua tugas hari ini selesai" | Lulus |
| Sinkron centang antara dua jendela Chrome | Lulus |
| Konsol Chrome | Tidak ada error |
| Emulator Android (akun uji lokal, Android saja): coret, lipat, pindah ke Selesai, batal, centang tiga cepat, fokus, hapus dan Urungkan, Simpan, lingkaran judul, Tambah Cepat, "rencana kemarin · tenggat Sel" (Indonesia dan Inggris), mode gelap | Lulus. Tidak ada error di logcat. Ada satu hal kecil, sudah diperbaiki, lihat di bawah |

**Hal kecil yang ditemukan di emulator:** saat tugas terakhir di Terlambat dan Tugas lain selesai, panelnya melipat halus, tetapi di bingkai terakhir bagian Selesai meloncat naik sedikit. Penyebabnya, hitungan waktu pindahnya lebih dulu selesai daripada animasinya kalau HP sempat tersendat. Sudah diperbaiki dan dijaga oleh satu tes baru yang gagal pada kode lama. Perbaikannya belum dicoba lagi di emulator.

Belum diuji di emulator: keyboard layar (emulator ini memakai keyboard laptop, jadi keyboard layarnya tidak muncul), sinkron dengan web, dan animasi yang dimatikan di pengaturan HP.

Tambahan yang disetujui Ryal, 25 Desember 2026 pukul 00.46: tugas yang terlambat karena hari dikerjakannya sudah lewat, tetapi tenggatnya masih nanti, sekarang bertuliskan "rencana kemarin · tenggat Sel". Sebelumnya hanya tenggatnya yang tertulis, jadi alasan terlambatnya tidak terlihat. Kalau tenggatnya sendiri sudah lewat, tulisannya cukup "tenggat kemarin".
