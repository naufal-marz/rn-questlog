# Rencana Wireframe

Status: **disetujui Ryal** (23 Desember 2026). Urutan pengerjaan: **B, C, D, E, A, F**. Semua section sudah dibuat. Revisi besar mulai 24 Desember 2026 dikerjakan dengan urutan **D, B, C, E, A, F**. Revisi itu **selesai pada 24 Desember 2026**: semua section sudah dijalankan dan dites Ryal di Figma.

Wireframe adalah sketsa susunan layar. Tujuannya memeriksa apakah alurnya nyaman, bukan memilih warna atau gaya. Tampilan akhir dibahas di tahap Desain UI.

## Cara kerja

Wireframe dikerjakan per section, yaitu kelompok layar yang saling berhubungan. Satu section diselesaikan dan disetujui dulu, baru lanjut ke section berikutnya.

1. Ryal menyiapkan satu file Figma Design kosong dan plugin Scripter.
2. Claude menulis script satu section di folder `wireframe/script-figma/` (di root project), dan menambahkan penjelasan tiap layarnya ke satu dokumen: [penjelasan-wireframe.md](../../wireframe/penjelasan-wireframe.md).
3. Ryal menjalankan script di Scripter, lalu melihat hasilnya sambil membaca penjelasan.
4. Ryal memberi masukan dengan menyebut nomor layar. Claude memperbaiki script.
5. Setelah Ryal setuju, lanjut ke section berikutnya.

Script menambah section baru di halaman yang sedang dibuka. Kalau section yang sama sudah ada, isi layarnya ditimpa di tempat, termasuk perubahan yang dibuat sendiri di dalam layar itu. Gambar lain di file tidak diubah, kecuali tautan tombol: script section baru boleh menyambungkan tombol di section sebelumnya ke layar yang baru dibuat.

## Pembagian section

| Section | Layar | Gambar | Alasan dikelompokkan |
| --- | --- | --- | --- |
| A. Awal | 24 Perkenalan (5 halaman), 1 Masuk, 2 Daftar (biasa dan password belum sesuai) | 8 | Kesan pertama, dari pasang aplikasi sampai punya akun |
| B. Hari Ini dan tugas | 4 Hari Ini (terisi, kosong, tarik untuk refresh, dan petunjuk Daily Quest), 5 Rencanakan Hari Ini (3 langkah), 21 Tambah Cepat, 22 Detail Tugas | 9 | Inti pemakaian harian |
| C. Minggu | 8 Minggu (minggu ini dan minggu depan), 9 Rencanakan Minggu (3 langkah), 10 Review Minggu (3 langkah) | 8 | Satu putaran: rencana, jalani, review |
| D. Questline | 11 Questline (dan petunjuknya), 12 Buat Questline (4 langkah, ditambah versi Daftar untuk langkah 3 dan 4), 13 Detail Questline (Bertahap, Daftar, dan popup hapus) | 11 | Memecah pekerjaan besar |
| E. Habit dan Karakter | 14 Habit (dan petunjuk pertama kali), 15 Tambah/Ubah Habit, 17 Karakter (dan Tampilan) | 5 | Kebiasaan dan motivasi |
| F. Pendukung dan web | 3, 6, 7, 16, 18 (dan petunjuk Class), 19, 20 (dan popup Keluar), 23, dan versi web layar 4, 8, 13 (Bertahap dan Daftar) | 16 | Pelengkap setelah alur utama disetujui |

Total 57 gambar: 41 layar inti (A sampai E) dan 16 pelengkap (F).

## Penjelasan tiap layar

Setiap section disertai penjelasan per layar dengan susunan yang sama:

- **Fungsi:** untuk apa layar ini ada.
- **Fokus:** hal pertama yang harus dilihat pengguna.
- **Isi:** bagian-bagian di layar, dari atas ke bawah.
- **Alur:** apa yang dilakukan pengguna di layar ini.
- **Koneksi:** datang dari layar mana, dan tombol mana menuju layar mana.
- **Kondisi khusus:** saat kosong, salah isi, atau offline.

## Gaya gambar

Gaya ini sudah disetujui Ryal. Contohnya bisa dilihat di [pratinjau section B](../../wireframe/section-b-pratinjau.png).

- Ukuran HP Android 360 x 800.
- Layar berwarna hitam, putih, dan abu-abu saja. Latar di belakang layar `#EFE7C7`, sama dengan workspace Figma Ryal.
- Isi contoh berbahasa Indonesia, bukan teks acak, agar terasa seperti aplikasi sungguhan.
- Nama setiap gambar memakai nomor layar, misalnya "09-2 Rencanakan Minggu: pilih fokus".
- Tombol utama dihubungkan antar layar, sehingga alurnya bisa dicoba dengan tombol Present di Figma.
