# Mockup Hi-Fi

Mockup hi-fi adalah gambar tampilan akhir aplikasi. Saat menulis kode, gambar ini yang diikuti untuk **tampilan**. Untuk **alur dan kondisi khusus** (misalnya apa yang terjadi saat offline), ikuti [penjelasan-wireframe.md](../../wireframe/penjelasan-wireframe.md). Di sana, tiap layar punya tautan langsung ke gambar mockup-nya. Warna dan ukurannya ada di [tema-ui.md](tema-ui.md).

Status: semua layar HP sudah digambar pada 24 Desember 2026, dan disetujui Ryal di hari yang sama. Easter egg ditambahkan sesudahnya.

## Isi folder `mockup-hi-fi/`

| Folder | Isi | Layar HP |
|---|---|---|
| `section-a` | Perkenalan (dengan animasi GIF), Masuk, Daftar | 8 |
| `section-b` | Hari Ini, Rencanakan Hari Ini, Tambah Cepat, Detail Tugas | 9 |
| `section-c` | Weekly, Rencanakan Minggu, Review Minggu | 8 |
| `section-d` | Questline | 11 |
| `section-e` | Habit, Karakter, Tampilan, Tentang Aplikasi | 6 |
| `section-f` | Papan Quest, Cari, Detail Habit, Class, Kategori, Akun, Naik Level | 12 |
| `loading` | Loading layar penuh (HP dan web), area isi, dalam tombol, dan gagal memuat. Aturannya di [tema-ui.md](tema-ui.md) | - |
| `easter-egg` | Siluet dan Balon Peta Tersesat, gambar diam dan animasi (GIF). Aturannya di [tema-ui.md](tema-ui.md) | - |
| `logo`, `ikon-aplikasi`, `splash-screen`, `sampul` | Logo dan turunannya. Aturannya di [logo.md](logo.md) | - |

- Versi gelap ada di folder `gelap/` di dalam tiap section, juga di `loading` dan `easter-egg`.
- `section-b` juga memuat satu contoh berbahasa Inggris.
- `section-f` juga memuat 5 gambar web, termasuk satu contoh menu samping yang diperkecil. Web baru digambar versi terang. Versi gelapnya memakai warna gelap yang sama dengan HP.

## Yang berbeda dari wireframe

| Layar | Di mockup | Alasan |
|---|---|---|
| 08, 08-2 Weekly | Judul bulan diganti rentang tanggal di header, dan tombol Review Minggu ditulis "Review" | Layar tidak penuh |
| Semua layar | Warna hitam di wireframe menjadi warna aksen: biru di tema terang, hijau giok di tema gelap | Mengikuti tema |
| 04-3 Tarik refresh | "Menyinkronkan..." masuk dari atas layar ke dalam header, bukan di bawah judul | Permintaan Ryal |
| 08, 11 Weekly | Paket Persiapan dibuka lewat ikon daftar di kiri atas, dan ada ikon cari di kanan atas | Header Hari Ini dan Weekly sama |
| 11 Questline | Tombol Buat Questline ada di bawah daftar | Mudah dijangkau jempol |
| 13 Detail Questline | Tombol Kirim ke minggu ini menyatu dengan panel Langkah berikutnya | Keduanya tentang hal yang dikerjakan sekarang |
| 13-2 Bentuk Daftar | Kemajuan ditampilkan sebagai tulisan, garis, dan persen, bukan angka besar | Sama dengan layar 13 |
| 17 Karakter | Kartu angka mengelilingi lingkaran level, ditambah jumlah tugas selesai, XP ke level berikutnya, dan baris Tentang Aplikasi. Karakter ditunjukkan dengan lambang class | Mengikuti tema yang sudah disetujui |
| Semua tab | Tombol + ada di tengah menu bawah | Mengikuti tema yang sudah disetujui |
| 24-1 sampai 24-5 Perkenalan | Tombol Lanjut diganti baris bawah: tombol kiri, lima titik, tombol kanan. Ada animasi masuk dan keluar | Permintaan Ryal |
| 17-3 Tentang Aplikasi | Layar baru, tidak ada di wireframe | Permintaan Ryal |
| 02-2 Daftar | Popup password berwarna merah | Merah menandai isian yang perlu diperbaiki |
| 02 Daftar | Tidak memakai logo | Tempatnya dipakai kartu karakter dan empat isian |

## Yang belum digambar

Kondisi berikut hanya dijelaskan dengan tulisan. Saat dikerjakan, pakai bentuk panel, tombol, dan popup yang sudah ada:

- **Pesan salah atau gagal:** email atau password salah, email sudah terdaftar, dan tidak ada internet saat masuk.
- **Keadaan kosong:** Questline tanpa isi (terlihat sebagian di balik petunjuk 11-2), dan pencarian yang tidak menemukan hasil.
- **Pilih Class sebelum level 5.**
- **Ajakan kecil:** Review Minggu di Hari Ini mulai Sabtu, dan "Rencanakan minggu dulu" di 05-2.
- **Pesan singkat di bawah layar:** saat offline, dan "Urungkan" setelah menghapus tugas.
- **Web:** Habit, Karakter, dan daftar Questline. Susunannya mengikuti versi HP.
