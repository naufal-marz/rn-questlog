# Rencana Langkah 9.4: Habit

Status: **disetujui Ryal dan sudah dikerjakan, 26 Desember 2026**.

Aturan dasarnya sudah disetujui di [fitur.md](../rancangan-aplikasi/fitur.md), bagian Habit tracker. Susunan layarnya ada di [daftar-layar.md](../rancangan-aplikasi/daftar-layar.md), layar 14 sampai 16. Dokumen ini menjelaskan yang akan dikerjakan dan hal-hal yang belum diatur di sana.

## Yang dikerjakan

1. **Aturan habit** di `lib/game`: streak, rekor, hari bersih, dan bonus. Terpisah dari tampilan, dan punya tes otomatis.
2. **Penyimpanan**: habit, catatan harian, dan XP-nya disimpan bersamaan di perangkat. Jadi tetap jalan saat offline.
3. **Tab Habit (14)**: ringkasan hari ini, tanda tujuh hari, streak, tombol + dan -, dan "Isi kemarin". Saat masih kosong, tampil contoh habit yang tinggal dipilih.
4. **Tambah dan Ubah Habit (15)**: ikon, nama, tipe, kategori, dan jadwal.
5. **Detail Habit (16)**: streak, rekor, jarak ke bonus berikutnya, kalender sebulan, isi kemarin, ubah, dan hapus.
6. **Web tiga bagian**: menu, daftar habit, dan Ringkasan dengan kalender. Panel menutupi bagian kanan saja, dengan animasi memudar 0,25 detik.

Tombol tambah di tab Habit, baik di HP maupun di web, membuka Tambah Habit.

## Aturan yang diusulkan

| Hal | Usulan |
| --- | --- |
| Hari ini belum diisi | Belum memutus streak |
| Kemarin belum diisi | Streak masih aman sampai malam ini, sesuai aturan 1 hari ke belakang |
| Menekan tombol yang sama lagi | Catatannya dibatalkan. XP dan bonusnya ikut ditarik |
| Tombol - | Streak kembali 0. XP yang sudah didapat di hari lain tetap ada |
| XP | 5 tiap menekan +, untuk Latihan dan Ikrar. Ikut batas 200 XP per hari. Bonus class hanya untuk tugas |
| Isi kemarin | Dapat 5 XP juga, dicatat untuk hari kemarin |
| Bonus streak ke-7 dan ke-30 | 50 dan 200 XP, untuk Ikrar dan Godaan. Didapat lagi kalau streaknya putus lalu mencapai angka itu lagi. Latihan tidak punya bonus, sesuai fitur.md |
| Godaan | Hari bersih dihitung setelah harinya lewat, dan hanya hari saat aplikasi dibuka. Hari saat aplikasi tidak dibuka tidak menambah dan tidak memutus |
| Streak Ikrar dengan hari tertentu | Dihitung per jadwal. Contoh: jadwal Senin dan Kamis yang selalu dipenuhi memberi streak 2 dalam seminggu |
| "Semua habit tercapai" di kalender | Semua Latihan, dan Ikrar yang terjadwal hari itu, sudah +. Godaan tidak dihitung |
| Mengubah tipe | Tidak bisa setelah habit dibuat, karena arti catatan lamanya akan berubah |
| Mengubah jadwal | Bisa. Streak dihitung ulang dengan jadwal baru. Kalau streaknya jadi turun, ada pemberitahuan sebelum disimpan |
| Menghapus habit | Lewat popup konfirmasi. Catatannya ikut terhapus, XP tetap ada |

## Yang tidak termasuk

- Habit di Hari Ini, Rencanakan Hari Ini, dan Review Minggu: langkah 9.5.
- Hari Ini versi web tiga bagian: bagian Habit di langkah 9.5, dan karakter besar di langkah 9.6.
- Petunjuk "Tiga jenis habit" (14-2): tahap 10, bersama petunjuk lainnya.

## Catatan teknis

- Database tidak perlu diubah, dan tidak ada paket Flutter baru.
- Kalau jendela web terlalu sempit untuk tiga bagian, Ringkasan pindah ke atas daftar seperti di HP.
- ID catatan dibentuk dari habit dan tanggalnya, jadi dua perangkat yang mencatat hal sama saat offline tidak membuat catatan ganda.

## Selesai jika

- Tiga jenis habit bisa dibuat, dicatat, diubah, dan dihapus di HP dan web, juga saat offline.
- Streak, rekor, XP, dan bonusnya benar, termasuk saat catatan dibatalkan dan saat berganti hari.
- Tampilannya sama dengan mockup, terang dan gelap.

## Tambahan dari Ryal: Weekly di HP

Diminta bersamaan dengan persetujuan rencana ini, dan ikut dikerjakan di langkah 9.4.

- Tulisan di tombol Review dan Rencanakan selalu satu baris. Kalau layarnya sempit, hurufnya mengecil sedikit.
- Header Weekly mengecil saat layar digulir, sama seperti di Hari Ini. Tab Habit juga begitu.

## Catatan setelah dikerjakan

- "Isi kemarin" di daftar hanya muncul untuk Ikrar, karena hanya Ikrar yang streak-nya terancam oleh janji yang terlewat. Untuk Latihan dan Godaan, kemarin diisi atau diperbaiki dari Detail Habit.
- Kemarin yang sudah diisi masih bisa diubah sampai malam ini, dari Detail Habit.
- Untuk Godaan, kalau aplikasi tidak dibuka kemarin, kemarin tidak dihitung dan tidak bisa diisi.
- Angka streak selalu dihitung ulang dari catatan harian. Jadi dua perangkat yang bergantian offline tetap menampilkan angka yang sama setelah tersambung lagi.
- Tombol tambah di HP dibacakan sebagai "Tambah habit" oleh pembaca layar saat berada di tab Habit.
