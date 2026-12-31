# Mockup Hi-Fi

Mockup hi-fi adalah gambar tampilan akhir aplikasi. Saat menulis kode, gambar ini yang diikuti untuk **tampilan**. Untuk **alur dan kondisi khusus** (misalnya apa yang terjadi saat offline), ikuti [penjelasan-wireframe.md](../../wireframe/penjelasan-wireframe.md). Di sana, tiap layar punya tautan langsung ke gambar mockup-nya. Warna dan ukurannya ada di [tema-ui.md](tema-ui.md).

Status: semua layar HP sudah digambar pada 24 Desember 2026, dan disetujui Ryal di hari yang sama. Easter egg ditambahkan sesudahnya.

## Isi folder `mockup-hi-fi/`

| Folder | Isi | Layar HP |
|---|---|---|
| `section-a` | Perkenalan (dengan animasi GIF), Izin Pengingat, Masuk, Daftar | 9 |
| `section-b` | Hari Ini, Rencanakan Hari Ini, Tambah Cepat, Detail Tugas | 25, ditambah 4 animasi GIF |
| `section-c` | Weekly, Rencanakan Minggu, Review Minggu | 9 |
| `section-d` | Questline | 11 |
| `section-e` | Habit, Karakter, Tampilan, Notifikasi, Tentang Aplikasi | 7 |
| `section-f` | Papan Quest, Cari, Detail Habit, Class, Kategori, Akun, Naik Level | 12 |
| `tahap-10` | Desain baru untuk tahap 10, HP dan web, terang dan gelap. Petunjuk pertama kali ada di `petunjuk/`. Daftar dan aturannya di [desain-tahap-10.md](desain-tahap-10.md) | 23 |
| `alur` | Flowchart halaman Review dan Rencana, [hari Minggu](../../mockup-hi-fi/alur/alur-hari-minggu.png) dan [hari Senin](../../mockup-hi-fi/alur/alur-hari-senin.png) | - |
| `loading` | Loading layar penuh (HP dan web), area isi, dalam tombol, dan gagal memuat. Aturannya di [tema-ui.md](tema-ui.md) | - |
| `notifikasi` | [Semua teks notifikasi pengingat](../../mockup-hi-fi/notifikasi/teks-notifikasi.png), Indonesia dan Inggris. Aturannya di [daftar-layar.md](daftar-layar.md#notifikasi-pengingat) | - |
| `easter-egg` | Siluet, Balon Peta Tersesat, kartunya, dan gelar "Sahabat Peta", untuk HP dan web (nama berawalan `w-`), terang dan gelap. Disetujui Ryal, 29 Desember 2026. Animasinya berkas GIF, hanya ada di PC dan tidak ikut Git. Aturannya di [tema-ui.md](tema-ui.md) | - |
| `logo`, `ikon-aplikasi`, `splash-screen`, `sampul` | Logo dan turunannya. Aturannya di [logo.md](logo.md) | - |

- **Kalau gambar di `tahap-10` berbeda dengan gambar lama untuk layar yang sama, yang berlaku adalah `tahap-10`.** Gambar lama dibiarkan karena aplikasi yang sekarang masih mengikutinya.
- Versi gelap ada di folder `gelap/` di dalam tiap section, juga di `loading` dan `easter-egg`.
- `section-b` juga memuat dua contoh berbahasa Inggris: `04-12-en` dan `05-1-en`.
- Gambar web namanya diawali `w`, misalnya `w01-web-masuk.png`, dan disimpan bersama gambar HP. Ryal meminta semua layar web digambar per section, tema terang saja (24 Desember 2026). Section A sampai D sudah disetujui. Section E sudah digambar, dan Karakter versi web dicukupkan dulu oleh Ryal. Section F disetujui Ryal, 25 Desember 2026.
- Hari Ini versi web pindah dari `section-f` ke `section-b`: `w04-1` tanpa panel, dan `w22` dengan panel Detail Tugas.
- Weekly versi web pindah dari `section-f` ke `section-c`, termasuk satu contoh menu samping yang diperkecil.
- Detail Questline versi web (`w13`, `w13-2`) pindah dari `section-f` ke `section-d`.
- Gambar siluet versi HP di `easter-egg` dan gambar di `loading` masih memperlihatkan Hari Ini dengan bingkai level yang lama. Yang berlaku adalah gambar di `section-b`.
- Hari Ini, Tambah Cepat, dan Detail Tugas versi web sudah mengikuti desain baru HP dan disetujui Ryal, 25 Desember 2026. Gambar di halaman home web (`w00`) dan `loading` masih memakai yang lama.
- Hari Ini versi web berubah menjadi tiga bagian (Ryal, 25 Desember 2026). Semua gambar `w04`, `w21`, `w22`, dan `w23` sudah digambar ulang dengan susunan ini, 26 Desember 2026.
- Habit versi web juga menjadi tiga bagian (Ryal, 25 Desember 2026). Gambar `w14`, `w14-2`, `w15`, dan `w16` sudah diganti dengan susunan baru, dengan nama file yang sama.
- Web baru digambar versi terang. Versi gelapnya memakai warna gelap yang sama dengan HP.

## Yang berbeda dari wireframe

| Layar | Di mockup | Alasan |
|---|---|---|
| 08, 08-2 Weekly | Judul bulan diganti rentang tanggal di header, dan tombol Review Minggu ditulis "Review" | Layar tidak penuh |
| Semua layar | Warna hitam di wireframe menjadi warna aksen: biru di tema terang, hijau giok di tema gelap | Mengikuti tema |
| 04 Hari Ini | Bingkai level besar diganti satu baris pendek di bawah header. Terlambat, Tugas lain, dan Habit hari ini menjadi satu bingkai dan bisa diciutkan. Menghapus dengan menggeser kartu, dan header mengecil saat digulir. Gambar tambahannya `04-5` sampai `04-11` | Permintaan Ryal, supaya fokus ke tugas |
| 04, 05 Ajakan mingguan | Hari Minggu: notifikasi mengambang di Hari Ini (`04-12`) dan baris info di Rencanakan Hari Ini (`05-0-3`). Hari Senin: halaman pembuka (`05-0`, `05-0-2`). Disetujui Ryal, 25 Desember 2026 | Permintaan Ryal |
| 04 Bonus Daily Quest | Gambar tambahan `04-13`: kotak kecil "+30 XP" saat Daily Quest selesai. Disetujui Ryal, 27 Desember 2026 | Supaya bonusnya terlihat |
| 10-1 Review Minggu | Hari Minggu ada tulisan bahwa tugas sampai malam tetap dihitung (`10-1-2`) | Minggunya belum selesai |
| 21 Tambah Cepat | Ada gambar tambahan `21-2`, saat tugas baru saja ditambahkan. Tulisannya di tengah. Ada pilihan Prioritas | Permintaan Ryal |
| 22 Detail Tugas | Tombol besar di bawah menjadi Simpan. Tugas diselesaikan lewat lingkaran di kiri judul. Setelah selesai, tombolnya menjadi Selesai berwarna putih (`22-2`) | Permintaan Ryal |
| 04-3 Tarik refresh | "Menyinkronkan..." masuk dari atas layar ke dalam header, bukan di bawah judul | Permintaan Ryal |
| 08, 11 Weekly | Paket Persiapan dibuka lewat ikon daftar di kiri atas, dan ada ikon cari di kanan atas | Header Hari Ini dan Weekly sama |
| 11 Questline | Tombol Buat Questline ada di bawah daftar | Mudah dijangkau jempol |
| 13 Detail Questline | Tombol Kirim ke minggu ini menyatu dengan panel Langkah berikutnya | Keduanya tentang hal yang dikerjakan sekarang |
| 13-2 Bentuk Daftar | Kemajuan ditampilkan sebagai tulisan, garis, dan persen, bukan angka besar | Sama dengan layar 13 |
| 17 Karakter | Kartu angka mengelilingi lingkaran level, ditambah jumlah tugas selesai, XP ke level berikutnya, dan baris Tentang Aplikasi. Karakter ditunjukkan dengan lambang class | Mengikuti tema yang sudah disetujui |
| Semua tab | Tombol + ada di tengah menu bawah | Mengikuti tema yang sudah disetujui |
| 24-1 sampai 24-5 Perkenalan | Tombol Lanjut diganti baris bawah: tombol kiri, lima titik, tombol kanan. Ada animasi masuk dan keluar | Permintaan Ryal |
| 17-3 Tentang Aplikasi | Layar baru, tidak ada di wireframe | Permintaan Ryal |
| 25 Izin Pengingat, 17-4 Notifikasi | Layar baru, tidak ada di wireframe. Disetujui Ryal, 27 Desember 2026 | Permintaan Ryal, untuk notifikasi pengingat |
| 02-2 Daftar | Popup password berwarna merah | Merah menandai isian yang perlu diperbaiki |
| 03, 17, 17-3, 24-5 | Ada alamat versi web. Karakter jadi lebih panjang dari layar, jadi ada gambar tambahan `17-1` saat digulir | Permintaan Ryal |
| 02 Daftar | Tidak memakai logo | Tempatnya dipakai kartu karakter dan empat isian |

## Yang belum digambar

Kondisi berikut hanya dijelaskan dengan tulisan. Saat dikerjakan, pakai bentuk panel, tombol, dan popup yang sudah ada:

- **Pesan salah atau gagal:** email atau password salah, email sudah terdaftar, dan tidak ada internet saat masuk.
- **Keadaan kosong:** Questline tanpa isi (terlihat sebagian di balik petunjuk 11-2), dan pencarian yang tidak menemukan hasil.
- **Pilih Class sebelum level 5.**
- **Tautan "Rencanakan minggu dulu"** di 05-2, untuk hari Selasa sampai Minggu.
- **Halaman pembuka hari Senin saat minggu ini sudah punya fokus tetapi minggu lalu belum di-review,** dan baris hasil akhir "Minggu lalu: 14 tugas selesai".
- **Pesan singkat di bawah layar:** saat offline. Bentuknya mengikuti pesan "Tugas dihapus" di `04-6-2`.
- **Web:** versi gelap semua layar, kecuali yang ada di `tahap-10`.
