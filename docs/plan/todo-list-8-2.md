# Langkah 8.2: Tambah dan Detail Tugas

Status: **selesai dibuat dan diuji, menunggu tinjauan Ryal** (rencana disetujui 24 Desember 2026). Bagian dari [rencana tahap 8](todo-list.md).

## Hasil akhirnya

Tugas bisa dicatat dalam beberapa detik, lalu dilengkapi dan dipecah menjadi langkah kecil. Pindah halaman terasa seperti bergeser, tidak hanya memudar.

## Bagian 1: revisi animasi pindah halaman

Permintaan Ryal, 24 Desember 2026: fade yang sekarang dipertahankan, ditambah gerakan bergeser.

| Perpindahan | Arah gerak |
| --- | --- |
| Ke tab di sebelah kanan, misalnya Hari Ini ke Weekly | Isi lama bergeser ke kiri sambil memudar, isi baru masuk dari kanan |
| Ke tab di sebelah kiri, misalnya Karakter ke Habit | Kebalikannya |
| Masuk ke Daftar, dan nanti membuka halaman yang lebih dalam seperti Detail Questline | Halaman baru masuk dari kanan. Saat kembali, geraknya dibalik |
| Dari Masuk atau Daftar ke Hari Ini, dan saat Keluar | Halaman baru naik dari bawah |
| Tambah Cepat dan Detail Tugas | Tetap lembar yang naik dari bawah |

- Geserannya pendek, 36 dp (kira-kira sepersepuluh lebar layar HP), sama dengan animasi perkenalan. Lamanya 300 milidetik, pelan di awal dan akhir. Kedua angka bisa disesuaikan setelah dicoba.
- Yang bergerak hanya judul dan isi. Gambar header, latar, menu bawah, dan tombol + tetap diam, supaya tidak ada celah di tepi layar.
- Kalau animasi dimatikan di perangkat, halaman langsung berganti.

## Bagian 2: Tambah Cepat (layar 21)

Acuan: [mockup 21](../../mockup-hi-fi/section-b/21-tambah-cepat.png).

- Dibuka dari tombol +, dan keyboard langsung muncul.
- Hanya judul yang wajib. Tombol simpan tidak aktif selama judul kosong.
- Pilihan: hari, tenggat, kategori, dan kesulitan (awalnya Mudah).
- Hari terisi "Hari ini". Kalau dibuka dari Weekly, tugas masuk ke minggu ini tanpa hari.
- Pilihan yang sedang aktif bisa diketuk lagi untuk mengosongkannya, kecuali kesulitan.
- Setelah disimpan, kotak tetap terbuka dan judulnya kosong lagi. Pilihan lainnya dipertahankan, supaya cepat mencatat beberapa tugas sejenis.

## Bagian 3: Detail Tugas (layar 22)

Acuan: [mockup 22](../../mockup-hi-fi/section-b/22-detail-tugas.png).

- Dibuka dengan mengetuk tugas. Setiap perubahan langsung tersimpan, jadi tidak ada tombol Simpan.
- **Sub-tugas:** tambah, centang, ubah nama, hapus, dan ubah urutan dengan menyeret tanda dua garis. Tombol hapus muncul saat nama sub-tugas diketuk, karena di mockup belum ada tempatnya.
- **Rincian:** hari dikerjakan, tenggat, prioritas, kesulitan, kategori, dan catatan.
- Kalau semua sub-tugas selesai, muncul tawaran untuk menandai tugasnya selesai.
- Hapus tugas menampilkan **Urungkan** selama 5 detik. Kalau ditekan, tugas dan sub-tugasnya kembali utuh.
- Memindahkan tugas ke hari yang lebih akhir dihitung sebagai jadwal ulang. Angkanya dipakai di Review Minggu nanti.

## Yang belum

| Bagian | Kapan | Alasannya |
| --- | --- | --- |
| Baris Questline di layar 21 dan 22 | 8.5 | Belum ada questline yang bisa dipilih, jadi barisnya disembunyikan dulu |
| Tulisan "+50 XP" | Tahap 9 | XP belum dihitung, jadi tidak ditampilkan dulu |
| Susunan Hari Ini (Fokus, Terlambat, Selesai) | 8.3 | Sampai saat itu, Hari Ini masih menampilkan semua tugas, termasuk yang untuk besok |
| Loading | Setelah mockup disetujui Ryal | Catatannya di [rencana tahap 8](todo-list.md), bagian Loading |

## Berkas yang ditulis

| Berkas | Isi |
| --- | --- |
| `core/navigation/page_transitions.dart`, `router.dart` | Gerakan bergeser |
| `core/widgets/relic_page.dart`, `relic_header.dart`, dan layar Masuk serta Daftar | Memisahkan bagian yang bergerak dari yang diam |
| `features/tugas/quick_add_sheet.dart` (baru) | Layar 21 |
| `features/tugas/task_detail_sheet.dart` (baru) | Layar 22 |
| `features/tugas/subtask.dart` (baru), `task.dart`, `task_repository.dart` | Data tugas dan sub-tugas |
| `features/kategori/` (baru) | Membaca empat kategori bawaan. Kategori buatan sendiri di 8.7 |
| `core/widgets/` | Baris rincian dan pemilih tanggal bergaya Relik Kuno |
| `core/widgets/relic_options.dart` (baru) | Pilihan bergaya Relik Kuno |
| `core/widgets/inline_text_field.dart` (baru) | Isian yang diubah langsung di tempat, misalnya judul dan sub-tugas |
| `core/time/dates.dart` (baru) | Hitungan dan tulisan tanggal |
| `features/tugas/task_labels.dart` (baru) | Tulisan untuk prioritas, kesulitan, dan kategori |
| `hari_ini_screen.dart`, `app_shell.dart` | Membuka layar baru. Ikon tempat sampah di daftar dihapus, karena hapus pindah ke Detail Tugas |
| `app_id.arb`, `app_en.arb` | Teks dua bahasa |
| `test/` | Tes baru |

`task_sheet.dart` dihapus karena digantikan dua layar baru. Tidak ada paket baru, layanan berbayar, atau perubahan database.

## Kapan dianggap selesai

1. Semua isian tersimpan dan sama antara emulator dan Chrome.
2. Semuanya jalan saat offline, lalu terkirim setelah online.
3. Urungkan mengembalikan tugas beserta sub-tugasnya, juga di perangkat lain.
4. Pindah tab bergeser ke arah yang benar dan tidak patah, termasuk saat tab diketuk cepat berturut-turut.
5. Tampilan mendekati mockup di terang dan gelap, dan huruf besar tidak terpotong.
6. Tes otomatis lama dan baru lolos.

## Hasil

Diuji 24 Desember 2026 di emulator Medium Phone API 37 dan Chrome, memakai database lokal.

### Yang dibuat

- Pindah halaman sekarang memudar sambil bergeser. Judul dan isi bergerak, header dan menu bawah diam.
- Tambah Cepat (layar 21): keyboard langsung muncul, dan kotaknya tetap terbuka setelah menyimpan.
- Detail Tugas (layar 22): judul, sub-tugas, rincian, tombol **Tandai selesai**, dan hapus dengan **Urungkan**.

### Hasil uji

| Yang diuji | Hasil |
| --- | --- |
| Pemeriksaan kode: format, analisis, dan 60 tes otomatis (diulang setelah perbaikan lembar kosong) | Lulus |
| Arah geser antartab, Daftar, Masuk, dan Keluar; tab diketuk cepat | Lulus (emulator) |
| Tambah Cepat: simpan lewat tombol dan keyboard, pilihan dipertahankan, kalender, empat kategori, dibuka dari Weekly | Lulus |
| Sub-tugas: tambah, centang, ubah nama, hapus, seret urutan | Lulus |
| Rincian: prioritas, hari, kesulitan, kategori, tenggat, catatan, judul | Lulus |
| Tawaran selesai setelah semua sub-tugas dicentang | Lulus, tombol **Belum** dan **Tandai selesai**. Setelah Tandai selesai, lembarnya tetap terbuka dengan tugas tercoret |
| Hapus tugas yang punya sub-tugas | Lulus (emulator). Isinya tetap tampil selagi lembar turun, dan Urungkan mengembalikan tugas beserta sub-tugasnya |
| Urungkan setelah hapus, juga terlihat di perangkat lain | Lulus |
| Offline di emulator, lalu terkirim setelah online | Lulus |
| Chrome lebar HP dan 1440 piksel | Lulus |
| Sinkron dua arah, termasuk tugas dihapus saat detailnya terbuka di perangkat lain | Lulus. Lembar detail menutup sendiri |
| Tema gelap dan huruf 1,5 kali | Tidak ada yang terpotong. Layar 21 dan 22 versi gelap sesuai mockup, selain bagian yang memang belum dibuat |
| Galat di catatan aplikasi (emulator) dan konsol Chrome | Tidak ada |

Belum diuji: HP asli, staging, animasi yang dimatikan di perangkat, mengosongkan pilihan dengan mengetuknya lagi, dan tombol simpan saat judul kosong (dua yang terakhir tidak dicoba dengan tangan).

Beda dengan mockup hanya yang memang direncanakan: baris Questline dan tulisan XP belum ada.

### Perbaikan selama pengujian

- **Lembar kosong saat menghapus (sudah diperbaiki).** Dulu lembar detail turun dalam keadaan kosong. Sekarang isi terakhirnya tetap tampil sampai lembar tertutup (`task_detail_sheet.dart`).
- **Belum diubah:** sesaat setelah Masuk atau saat Keluar, sempat muncul tulisan "Offline", dan kartu akun kosong sebentar. Tulisan "Offline" dibereskan bersama fitur [loading](todo-list.md).

## Cara mencobanya

1. Nyalakan Docker Desktop, Supabase lokal, dan PowerSync seperti biasa, lalu jalankan aplikasi di emulator dan Chrome dengan akun yang sama.
2. Ketuk tab secara bergantian dan perhatikan arah gesernya.
3. Ketuk **+**, tulis judul, lalu simpan. Coba catat dua tugas berturut-turut.
4. Ketuk satu tugas, tambah beberapa sub-tugas, seret urutannya, lalu ubah rinciannya.
5. Hapus tugas, lalu ketuk **Urungkan** sebelum 5 detik.
6. Nyalakan mode pesawat di emulator, ubah sesuatu, matikan lagi, lalu lihat Chrome.
