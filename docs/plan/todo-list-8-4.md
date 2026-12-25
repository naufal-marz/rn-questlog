# Langkah 8.4: Weekly, dan desain baru Hari Ini

Status: **selesai dibuat dan diuji, menunggu tinjauan Ryal.** Diminta Ryal 25 Desember 2026 pukul 01.55. Bagian dari [rencana tahap 8](todo-list.md).

Langkah ini berisi dua hal: perubahan desain Hari Ini, Tambah Cepat, dan Detail Tugas yang sudah disetujui Ryal, lalu Weekly beserta Rencanakan Minggu dan Review Minggu.

## Bagian 1: desain baru Hari Ini, 21, dan 22

Berlaku di aplikasi Android. Di web, ketiga layar ini tetap versi lama sesuai keputusan Ryal. Nilai lengkapnya ada di [tema-ui.md](../rancangan-aplikasi/tema-ui.md).

| Yang berubah | Hasilnya |
| --- | --- |
| Hapus tugas | Baris digeser ke kiri. Makin jauh makin berat, dan HP bergetar sekali saat mentok. Dilepas saat mentok berarti terhapus, dengan tombol Urungkan selama 5 detik. Dilepas sebelum itu, barisnya kembali |
| Bagian Terlambat dan Tugas lain | Bisa diciutkan dengan mengetuk judulnya. Pilihannya diingat di HP itu |
| Sub-tugas | Tombol panah di kanan membuka daftarnya, dan bisa dicentang langsung di sana |
| Header | Mengecil saat layar digulir, judulnya pindah ke sebelah tombol kiri |
| Prioritas | Lingkaran centang berwarna merah untuk tinggi dan kuning untuk sedang. Tambah Cepat mendapat baris Prioritas |
| Selesai | Tulisan biasa saat terlipat, dan kotak abu-abu saat dibuka |
| Tombol di Detail Tugas | Bertuliskan Selesai, dan hanya menutup lembar. Perubahan tetap tersimpan otomatis |
| Animasi tugas dicentang | Coret 0,4 detik, jeda 0,2 detik, melipat 0,3 detik |

## Bagian 2: Weekly

### Layar Weekly

- Tujuh hari di atas bisa digeser untuk melihat minggu lain. "Ke minggu ini" mengembalikannya.
- **Fokus minggu** berisi 1 sampai 3 tugas terpenting.
- Daftar hari menunjukkan isi tiap hari dalam satu baris. Ketuk untuk membukanya. Hari ini membuka layar Hari Ini.
- **Belum dijadwalkan** berisi tugas tanpa hari. Sekarang tugas untuk besok dan tugas tanpa hari sudah punya tempat.
- Tombol + mencatat tugas untuk minggu yang sedang dilihat.

### Rencanakan Minggu

1. **Bereskan sisa minggu lalu:** tiap tugas dibawa ke minggu ini, disimpan dulu, atau dihapus.
2. **Apa yang harus beres?** Pilih 1 sampai 3 fokus.
3. **Kapan mau dikerjakan?** Ketuk tugas, lalu ketuk harinya.

### Review Minggu

1. **Ini yang sudah kamu bereskan:** jumlah dan daftar tugas selesai.
2. **Mau diapakan yang tertunda?** Pindah ke minggu depan, simpan dulu, atau hapus.
3. **Review selesai**, dengan tombol untuk langsung merencanakan minggu depan.

## Aturan yang saya tetapkan sendiri

Mockup dan dokumen belum menyebutkannya. Semuanya mudah diubah, jadi mohon ditinjau.

**Weekly**

1. Tugas tampil di hari yang direncanakan. Kalau tidak pernah direncanakan, tampil di hari selesainya.
2. Baris hari ini berisi sama persis dengan layar Hari Ini, termasuk yang terlambat.
3. Hari yang sudah lewat tertulis "2 selesai, 1 belum". Mockup menulis "1 dipindah", tetapi aplikasi belum mencatat dari hari mana tugas dipindah.
4. Tugas tanpa hari dari minggu lama tetap terlihat di Belum dijadwalkan minggu ini.

**Rencanakan Minggu**

5. Langkah 1 hanya muncul saat merencanakan minggu yang sedang berjalan, dan dilewati kalau tidak ada sisa.
6. Sisa yang sudah dibereskan tidak bisa dibuka lagi: tombol Kembali di langkah 2 menutup panduan. Sisa yang tidak dipilih apa-apa tidak berubah.
7. Setiap langkah baru tersimpan saat tombol utamanya ditekan. **Lewati** menutup panduan tanpa menyimpan langkah yang sedang terbuka.
8. Fokus yang belum punya hari ikut masuk ke minggu itu.
9. Memindah ke minggu berikutnya dihitung sebagai "dipindah", tetapi "Simpan dulu" tidak.
10. Urutan nomor fokus minggu tidak disimpan, hanya tugas mana yang dipilih.

**Review Minggu**

11. Tidak ada untuk minggu yang belum dijalani dan minggu lama.
12. Mulai Sabtu, tombol Review yang ditonjolkan. Hari Senin, yang direview adalah minggu lalu.

## Yang belum

| Bagian | Kapan |
| --- | --- |
| Isi tab Questline, dan memilih questline sebagai fokus minggu | 8.5 |
| Ikon di kiri dan kanan header Weekly | 8.6 dan 8.7 |
| Tata letak lebar Weekly di web, termasuk menyeret tugas ke hari. Sekarang web memakai susunan HP | 8.8 |
| Angka XP dan Daily Quest, rekap habit, dan ajakan review di Hari Ini | Tahap 9 |
| Petunjuk pertama kali untuk geser hapus | Tahap 10 |

## Paket dan database

Dua paket sekarang ditulis langsung di `pubspec.yaml`: `shared_preferences` (menyimpan pilihan kecil di HP) dan `sqlite_async` (bagian dari PowerSync). Keduanya gratis dan sebelumnya sudah ikut terpasang lewat paket lain, jadi tidak ada unduhan baru. Database tidak berubah.

## Berkas utama

| Tempat | Isi |
| --- | --- |
| `features/minggu/` | Layar Weekly, Rencanakan Minggu, Review Minggu, dan aturan pembagian per hari (`week_plan.dart`) |
| `features/tugas/task_row.dart`, `hari_ini_screen.dart`, `quick_add_sheet.dart`, `task_detail_sheet.dart` | Desain baru Hari Ini, 21, dan 22 |
| `features/tugas/task_repository.dart` | Menyimpan rencana minggu, fokus minggu, dan sisa minggu |
| `core/widgets/swipe_to_delete.dart` | Geser untuk hapus |
| `core/widgets/relic_header.dart`, `relic_steps.dart` | Header yang mengecil, dan panduan bertahap |
| `core/device/` | Pilihan yang diingat di HP, dan pembeda tampilan HP dan web |
| `test/minggu_test.dart`, `test/rencana_minggu_test.dart` | Tes baru |

## Hasil uji

| Yang diuji | Hasil |
| --- | --- |
| Pemeriksaan kode dan 120 tes otomatis | Lulus |
| Huruf dua kali lebih besar di layar 320 x 640, Indonesia dan Inggris | Lulus, tidak ada teks yang keluar dari tempatnya |
| Dibandingkan dengan mockup, terang dan gelap | Susunannya sama. Jarak antarbaris sedikit lebih longgar supaya mudah diketuk |
| Emulator Android: geser hapus dan Urungkan, bagian yang diciutkan tetap ciut setelah aplikasi dibuka ulang, sub-tugas, prioritas, header mengecil | Lulus |
| Emulator Android: Weekly, Rencanakan Minggu, dan Review Minggu dari awal sampai akhir | Lulus |
| Emulator Android: merencanakan hari saat offline, lalu tersinkron setelah online | Lulus |
| Mode gelap, Indonesia dan Inggris | Lulus |
| Chrome: Hari Ini tetap versi lama, Weekly dan kedua panduannya jalan, data dari emulator tersinkron | Lulus, konsol tanpa error |

Belum diuji: HP asli, staging, dan kehalusan animasi yang dirasakan langsung. Lama animasi mengikuti angka di kode, tidak diukur di layar.

Tes otomatis juga menemukan satu kesalahan lama: bagian yang sudah dilipat ternyata masih tersimpan di layar walau tidak terlihat. Sudah diperbaiki.

## Cara mencobanya

1. Jalankan `flutter pub get`, lalu jalankan aplikasinya.
2. Di Hari Ini, geser satu tugas ke kiri sampai bergetar, lepas, lalu ketuk **Urungkan**.
3. Ketuk judul **Tugas lain** untuk menciutkannya, dan gulir layar untuk melihat header mengecil.
4. Buka **Weekly**, lalu ketuk **Rencanakan Minggu** dan ikuti sampai **Simpan rencana**.
5. Geser deretan hari ke kiri untuk melihat minggu depan, lalu ketuk **Ke minggu ini**.
6. Ketuk **Review** dan ikuti sampai selesai.
