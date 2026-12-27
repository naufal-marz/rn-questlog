# Rancangan tugas "Terlewat"

Status: aturan dan alurnya **disetujui Ryal, 28 Desember 2026**. Tampilannya ditetapkan di hari yang sama. **Sudah dibuat di langkah 10.2 (28 Desember 2026)**, menunggu Ryal mencoba dan commit. Petunjuk pertama kalinya menyusul di langkah 10.8. Hasil ujinya ada di [tahap-10.md](tahap-10.md).

## Masalahnya

Tugas kuliah yang tenggatnya lewat dan tidak bisa dikumpulkan lagi terus tampil di bagian Terlambat setiap hari. Sekarang hanya ada tiga cara menghilangkannya, dan ketiganya kurang pas:

| Cara sekarang | Akibatnya |
| --- | --- |
| Dicentang | Tercatat selesai dan mendapat XP, padahal tidak dikerjakan |
| Dihapus | Catatan bahwa tugas itu pernah ada ikut hilang |
| Tenggatnya diganti atau dihapus | Tanggal aslinya hilang, dan tugasnya tetap menunggu dikerjakan |

## Intinya

- Bagian Terlambat, tampilannya, dan cara kerjanya **tidak berubah**.
- Ditambah satu pilihan untuk pengguna: **Biarkan terlewat**. Aplikasi tidak pernah menandai sendiri, karena tidak tahu apakah tugasnya masih diterima.
- Tugas yang terlewat tetap tersimpan sebagai catatan, tetapi tidak meminta dikerjakan lagi.

## Nama di aplikasi

| Bahasa Indonesia | Bahasa Inggris | Dipakai untuk |
| --- | --- | --- |
| Terlewat | Missed | Nama keadaannya |
| Biarkan terlewat | Mark as missed | Tombol untuk menandai |
| Buka lagi | Reopen | Tombol untuk membatalkan |

## Alur pengguna

1. Tenggat tugas lewat. Besoknya tugas itu tampil di Terlambat, sama seperti sekarang.
2. Pengguna menandainya terlewat di salah satu dari tiga tempat: **Detail Tugas**, **Review Minggu**, atau **Rencanakan Hari Ini** langkah 1 (Bereskan sisa kemarin).
3. Tugasnya hilang dari Hari Ini dan semua layar perencanaan.
4. Tugasnya tetap terlihat di Weekly dan questline dengan tanda Terlewat.
5. Kalau berubah pikiran, misalnya dosen memberi perpanjangan, ada dua cara: tekan **Buka lagi**, atau ganti tenggatnya ke hari ini atau sesudahnya. Tugasnya kembali seperti biasa.

## Aturannya

- Pilihan Terlewat hanya ada untuk tugas yang belum selesai dan tenggatnya sudah lewat, mulai sehari setelah tenggat. Tugas yang hanya terlambat dari hari rencananya tidak mendapat pilihan ini.
- Di Review Minggu dan Rencanakan Hari Ini, bentuknya **sakelar** (tombol geser nyala-mati) di pojok kanan atas kartu tugas (keputusan Ryal, 28 Desember 2026). Saat dinyalakan, tugasnya menjadi Terlewat dan tulisannya meredup. Saat dimatikan lagi, batal.
- Tombol **Hapus** di kedua layar itu tetap ada.
- Rencanakan Minggu **tidak** punya pilihan ini.
- Tugas yang terlewat tidak bisa dicentang. Buka lagi dulu, baru centang.
- Tugas yang terlewat tidak bisa ditarik ke hari lain di Weekly.
- Tugas terlambat yang **belum** ditandai tetap bisa ditarik seperti sekarang. Kalau tenggatnya sudah lewat, tulisan merah di bawah judulnya tetap ada setelah dipindah.

## Dampaknya di tiap bagian

| Bagian | Yang terjadi |
| --- | --- |
| Hari Ini | Tidak tampil. Kalau sedang menjadi fokus hari ini, tempat fokusnya kosong lagi |
| Rencanakan Hari Ini dan Rencanakan Minggu | Tidak ditawarkan lagi setelah ditandai |
| Weekly | Tetap di hari rencananya. Kalau tidak punya hari, tampil di hari tenggatnya |
| Fokus Minggu | Tetap tampil dan dihitung belum selesai, misalnya "2 dari 3 beres" |
| Review Minggu | Tidak ditanya lagi setelah ditandai |
| Questline | Tetap di kelompok atau milestone-nya |
| Cari | Tetap bisa ditemukan |
| XP | Tidak mendapat XP dan tidak dikurangi |
| Daily Quest, streak, dan pengingat | Tidak berubah |

### Di questline

Berlaku untuk bentuk Daftar maupun Bertahap.

- **Langkah berikutnya** melompati tugas yang terlewat, sehingga milestone-nya tidak macet.
- Persennya tetap jujur. Misalnya 8 selesai dan 1 terlewat dari 9 tugas: "8 dari 9 selesai, 1 terlewat", dan persennya 89%, bukan 100%.
- Kalau tugas lainnya sudah selesai, questline tetap bisa ditandai selesai.

## Yang berubah di sistem

| Bagian sistem | Perubahan | Biaya |
| --- | --- | --- |
| Database | Satu kolom baru di tabel tugas, `missed_at`: kapan tugas dibiarkan terlewat. Kosong berarti tidak terlewat. Data lama tidak perlu diubah | Kecil |
| Sinkronisasi | Aturannya tidak berubah karena sudah mengambil semua kolom. Bentuk database di aplikasi ditambah kolom yang sama | Kecil |
| Daftar dan hitungan | Semua tempat yang bertanya "belum selesai?" juga harus bertanya "terlewat?" | Sedang |
| Layar | Tombol di Detail Tugas, sakelar di Review Minggu dan Rencanakan Hari Ini, dan tanda Terlewat di daftar | Sedang |
| XP, Daily Quest, streak, pengingat | Tidak ada | Nol |

Biaya layanan tidak bertambah.

Risiko:

- **Ada daftar yang lupa disesuaikan**, sehingga tugas terlewat muncul lagi di satu tempat. Dicegah dengan satu aturan bersama di kode dan tes otomatis untuk tiap layar.
- **Dua perangkat offline bersamaan.** Kalau di HP dicentang dan di web dibiarkan terlewat, yang dipakai adalah selesai.
- **Aplikasi versi lama** tidak mengenal kolom ini, jadi di sana tugasnya masih tampil Terlambat. Tidak ada data yang rusak.
- **Urutan rilis.** Database staging harus diperbarui sebelum aplikasinya. Alur rilis staging sudah mengerjakannya dalam urutan itu.

## Tampilannya

Ditetapkan Ryal, 28 Desember 2026. Gambar, warna, dan rinciannya ada di [desain-tahap-10.md](../rancangan-aplikasi/desain-tahap-10.md), bagian Tugas Terlewat. Singkatnya:

- Kartunya redup seperti tugas selesai, tetapi judulnya tidak dicoret. Tandanya lingkaran merah redup dengan garis pendek di tengah.
- Saat sakelar menyala, tombol pindah jadwal di kartu itu ikut redup dan tidak bisa ditekan. Tombol Hapus tetap bisa ditekan.
- Di Cari ada bagian Terlewat sendiri, dan pilihan status di filter (diputuskan Ryal dibuat, 28 Desember 2026).
- Ada petunjuk pertama kali yang menjelaskan sakelarnya. Gambar dan waktu munculnya disetujui Ryal.

## Urutan mengerjakan

Dikerjakan di awal tahap 10, bersama ikon questline yang juga membutuhkan kolom baru, supaya database cukup diperbarui sekali.
