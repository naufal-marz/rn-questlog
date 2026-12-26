# Langkah 8.8: Tampilan komputer, Papan Quest, dan Paket Persiapan

Status: **selesai. Sudah dicoba dan di-commit Ryal, dan lolos uji staging di HP asli dan Chrome** (25 Desember 2026).

## Yang sudah bisa dipakai

**Tampilan komputer.** Aktif saat jendela browser selebar 1000 piksel atau lebih. Di bawah itu, tampilannya kembali seperti di HP.

- Menu di kiri menggantikan menu bawah, dan bisa diperkecil menjadi ikon saja. Pilihannya diingat di browser itu.
- Tambah Cepat dan Detail Tugas terbuka sebagai panel di kanan. Halamannya tetap bisa dipakai, jadi klik tugas lain langsung mengganti isi panel.
- **Weekly:** tujuh hari berdampingan. Tugas ditarik dengan mouse ke hari lain, atau ke "Belum dijadwalkan" untuk melepas harinya.
- **Sebar ke hari** (langkah 3 Rencanakan Minggu): bisa ditarik, atau klik tugas lalu klik harinya.
- **Detail Questline:** milestone atau kelompok menjadi kolom berdampingan.
- **Cari:** semua filter langsung terlihat di kanan. Kata yang dicari ditandai di hasilnya, di HP juga.
- Rencanakan Hari Ini, Rencanakan Minggu, Review Minggu, dan Buat Questline memakai dua kolom.

**Papan Quest (layar 06).** Dibuka dari Hari Ini saat harinya kosong, lewat tombol "Ambil dari Papan Quest". Ada tiga paket berisi enam quest. Yang dipilih masuk ke tugas hari ini.

**Paket Persiapan (layar 06-2).** Dibuka dari ikon daftar di kiri atas Weekly. Ada tiga paket: Minggu Ujian, Minggu Deadline, dan Akhir Pekan. Quest-nya tersebar ke beberapa hari sejak hari mulai.

Semua paket tersimpan di aplikasi, jadi bisa dipakai saat offline. Setelah diambil, quest menjadi tugas biasa.

## Aturan yang kupilih sendiri

1. Batas tampilan komputer adalah lebar 1000 piksel.
2. Tugas tidak bisa ditarik ke hari yang sudah lewat, dan tugas yang selesai tidak bisa ditarik.
3. Setiap hari di Weekly menampilkan enam tugas dulu. Sisanya dibuka lewat "3 tugas lagi".
4. Isi paket di luar contoh mockup kutulis sendiri: Teman Belajar, Rapikan Rumah, Minggu Deadline, dan Akhir Pekan. **Mohon dibaca, mungkin ada yang mau diganti.**
5. Di Papan Quest belum ada yang tercentang, dan boleh campur dari beberapa paket. Di Paket Persiapan semuanya tercentang sejak awal.
6. Hari mulai yang disarankan adalah Senin di minggu yang sedang dilihat. Kalau sudah lewat, Senin berikutnya. Untuk Akhir Pekan, hari Sabtu.
7. Quest otomatis mendapat kategori bawaan yang cocok, misalnya Kuliah untuk Minggu Ujian.
8. Kalimat "dihitung ke Daily Quest" belum ditampilkan, karena Daily Quest baru ada di tahap 9.

## Yang sengaja belum ada

- Angka XP di quest sudah tampil, tetapi XP-nya baru benar-benar diberikan di tahap 9.
- Kotak profil (nama dan level) di bawah menu samping: tahap 9. Sekarang isinya status sinkronisasi.
- Papan Quest dari layar Selamat Datang: tahap 10.
- Tampilan komputer untuk Hari Ini, Tambah Cepat, dan Detail Tugas masih desain lama. Mockup barunya sudah disetujui Ryal, tetapi kodenya belum dibuat.

## Cara mencobanya

Di Chrome, dengan jendela lebar:

1. Klik panah kecil di tepi menu kiri. Menunya mengecil, lalu melebar lagi.
2. Di Hari Ini, klik satu tugas, lalu klik tugas lain. Panel di kanan harus berganti isi.
3. Di Weekly, tarik satu tugas ke hari lain, lalu tarik ke "Belum dijadwalkan".
4. Buka questline. Milestone-nya harus berdampingan.
5. Kecilkan jendela. Tampilannya harus kembali seperti di HP.

Di HP atau emulator:

6. Buka Hari Ini di hari yang kosong, ketuk **Ambil dari Papan Quest**, pilih dua quest, lalu **Ambil 2 quest**.
7. Buka Weekly, ketuk ikon daftar di kiri atas, hapus satu centang, lalu **Tambahkan 4 quest**. Weekly harus terbuka di minggu quest-nya.

## Hasil tes

- 178 tes otomatis lulus, termasuk semua layar di jendela 1000 piksel dengan huruf besar.
- Tampilannya dicocokkan dengan mockup: HP dan web, terang dan gelap.
- Chrome (1280 dan 1440 piksel): menu samping, panel kanan, tarik tugas, kolom Questline, Cari, Papan Quest, Paket Persiapan, dan kembali ke tampilan HP di 800 piksel.
- Paket yang diambil saat offline di emulator sampai ke database setelah online.
- Empat hal ditemukan dan sudah diperbaiki: panel kanan tertinggal saat menekan Kembali di browser, panel menutupi layar saat jendela dikecilkan, potongan garis di paket Akhir Pekan, dan kolom Questline yang sulit digeser dengan mouse.

**Belum diuji saat itu:** HP asli, staging, Review Minggu di Chrome, dan offline di web. Catatan: setelah ini ditulis, Ryal menguji tahap 8 di HP asli dan staging, dan lolos. Lihat [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md).
