# Revisi tahap 9 setelah uji staging

Status: disetujui Ryal, 27 Desember 2026. Kodenya selesai dan lolos uji di emulator dan Chrome. Menunggu Ryal mencobanya di HP lewat staging.

Revisi ini datang dari Ryal setelah mencoba APK staging di HP. Nomor 4 dan 5 menyusul di hari yang sama.

## 1. Tombol Keluar di halaman Karakter

**Sekarang:** tombol Keluar sudah ada, tetapi tersembunyi di Karakter > Akun dan Sinkronisasi.

**Menjadi:**

- HP: tombol **Keluar** selebar halaman, paling bawah, setelah kotak "Lanjutkan di web".
- Web: tombol yang sama di bagian bawah kotak Pengaturan.
- Tombol di Akun dan Sinkronisasi tetap ada.
- Peringatan "ada perubahan yang belum terkirim" tetap muncul seperti sekarang.

**Keputusan Ryal:** selalu bertanya "Keluar dari akun?" sebelum keluar, karena tombolnya sekarang lebih mudah tersentuh, dan masuk lagi butuh internet. Ini mengubah keputusan lama, yaitu peringatan hanya muncul kalau ada perubahan yang belum terkirim.

## 2. Animasi garis XP

**Penyebab:** garis XP di lingkaran level digambar langsung di posisi barunya, tanpa animasi. Garis kecil di Hari Ini versi HP sudah punya animasi.

**Menjadi:**

- Garis di lingkaran level bergerak halus ke posisi baru selama 0,8 detik. Berlaku di Karakter (HP dan web) dan di karakter besar pada Hari Ini versi web.
- Di HP, XP biasanya bertambah saat tab lain terbuka. Karena itu gerakannya diputar saat tab Karakter dibuka lagi.
- Saat naik level, garis penuh dulu, lalu mulai lagi dari nol. Garis kecil di Hari Ini versi HP ikut aturan ini, karena sekarang ia bergerak mundur saat naik level.
- Saat centang dibatalkan, garisnya mundur dengan halus.
- Saat aplikasi baru dibuka, garis langsung di posisinya, kecuali XP bertambah sebelum Karakter dibuka.
- Kalau pengguna mematikan animasi di perangkatnya, garis langsung berpindah.

## 3. Alamat web di "Lanjutkan di web"

- Tombol salin dihapus. Tombol Buka tetap ada.
- Alamat selalu satu baris. Di layar sempit atau huruf besar, tulisannya mengecil sedikit.
- Menekan alamat menyalinnya ke clipboard (tempat sementara untuk teks yang disalin).
- Pemberitahuannya memakai bawaan Android, bukan kotak buatan aplikasi:
  - Android 13 ke atas: sistem sudah menampilkan popup salinnya sendiri, jadi aplikasi tidak menambah apa pun supaya tidak dobel.
  - Android 12 ke bawah: sistem tidak menampilkan apa pun, jadi aplikasi memunculkan Toast (pesan kecil bawaan Android) "Alamat disalin".
- Toast ditulis dengan beberapa baris kode Android di `MainActivity.kt`. Tidak ada paket baru.

## 4. Fokus minggu 0 sampai 5

- Di Rencanakan Minggu, batasnya naik dari 3 menjadi 5, gabungan tugas dan questline. Boleh juga tidak memilih sama sekali. Sebelumnya minimal 1.
- Panel Fokus minggu di web disusun paling banyak 3 per baris, supaya judulnya tetap terbaca.
- Kalau kosong, panelnya menulis "Belum ada fokus" dan tetap bisa diketuk.
- Ajakan "Rencanakan minggu dulu" tidak muncul lagi kalau minggu itu sudah berisi tugas.
- Fokus harian tetap maksimal 3. Aturan XP dan database tidak berubah.

## 5. Ikon aplikasi final

Ikon "Lembut" dengan latar cat air dipasang di Android (semua ukuran) dan di ikon web untuk layar utama. Ikon tab browser dan splash screen tetap. Aturannya ada di [logo.md](../rancangan-aplikasi/logo.md).

## Pengujian

- Tes otomatis untuk tiap perubahan kode, lalu semua tes dijalankan sekali.
- Emulator dan Chrome: keluar, garis XP naik, naik level, centang dibatalkan, dan menyalin alamat.
- Emulator memakai versi Android baru, jadi Toast untuk Android 12 ke bawah hanya bisa diperiksa lewat tes otomatis, kecuali ada HP lama.

## Hasil uji

Kelima revisi sudah diuji di emulator dan Chrome dengan server lokal, 27 Desember 2026:

| Bagian | Hasil |
| --- | --- |
| Tombol Keluar di Karakter, HP dan web | Lolos, termasuk peringatan saat offline |
| Garis XP naik dan mundur | Lolos di HP dan web, termasuk saat naik level |
| Alamat web | Lolos: satu baris, dan alamat lengkapnya tersalin |
| Fokus minggu 0 dan 5 | Lolos di HP dan web. Tugas keenam tidak bisa dipilih, dan pilihannya sampai ke perangkat lain |
| Ikon baru | Lolos di layar utama emulator dan di web |
| Popup salin bawaan Android | Belum terbukti. Emulator menahannya, jadi perlu dicoba di HP asli |
| Toast di Android 12 ke bawah | Belum diuji di perangkat |

Tes otomatis: 294 lulus.

Empat tes ternyata selalu gagal kalau dijalankan hari Minggu atau Senin, karena memakai tanggal hari itu dan ikut memunculkan ajakan review. Aplikasinya tidak salah. Tesnya diperbaiki dengan persetujuan Ryal, lalu semua tes dijalankan lagi dengan tanggal hari Senin dan lulus.

## Tidak termasuk

Kotak bonus Daily Quest dan notifikasi pengingat. Keduanya masuk tahap 10.

## Selesai jika

Ryal sudah mencoba semuanya di HP lewat staging dan menyatakannya lolos.
