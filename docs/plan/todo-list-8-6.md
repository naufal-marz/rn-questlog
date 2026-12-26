# Langkah 8.6: Rencanakan Hari Ini dan ajakan mingguan

Status: **selesai. Sudah dicoba dan di-commit Ryal, dan lolos uji staging di HP asli dan Chrome** (25 Desember 2026).

## Yang sudah bisa dipakai

**Rencanakan Hari Ini (layar 05), tiga langkah:**

1. **Bereskan sisa kemarin.** Setiap tugas yang belum selesai diberi satu keputusan: Hari ini, Pindah hari, atau Hapus.
2. **Pilih tugas.** Dari rencana minggu ini, yang tenggatnya dekat, dan yang belum dijadwalkan. Bisa langsung menambah tugas baru.
3. **Pilih fokus.** Paling banyak tiga, bernomor sesuai urutan ketukan.

**Terbuka sendiri sekali sehari**, saat aplikasi dibuka atau dilihat lagi. Di hari pendaftaran tidak terbuka, karena hari itu milik halaman Selamat Datang. Catatannya ikut sinkron: kalau pagi ini sudah tampil di HP, di web tidak tampil lagi. Kapan pun bisa dibuka lewat ikon di kiri atas Hari Ini.

**Satu ajakan mingguan** (keputusan Ryal, 25 Desember 2026):

- Sabtu dan Minggu, di atas panel Fokus: "Tutup minggu ini, lalu rencanakan minggu depan". Membuka Review Minggu, yang langsung menuju rencana minggu depan.
- Senin, di dalam Rencanakan Hari Ini: "Minggu baru, rencanakan dulu?". Kalau minggu lalu masih menyisakan tugas, Review dibuka dulu.
- Hilang setelah minggunya punya fokus. Selalu bisa dilewati.
- Di hari lain, selama minggu ini belum punya fokus, ada tautan kecil "Rencanakan minggu dulu" di langkah kedua.

## Aturan yang kupilih sendiri

1. Sisa kemarin yang belum diputuskan tidak berubah dan tetap ada di bagian Terlambat.
2. "Tenggat dekat" berarti paling lama tiga hari lagi.
3. Tugas yang tenggatnya hari ini selalu tercentang dan tidak bisa dilepas, karena memang selalu tampil di Hari Ini.
4. Tugas yang centangnya dilepas kembali ke rencana minggu ini tanpa hari. Tidak hilang.
5. Kelompok "Belum dijadwalkan" tidak ada di mockup. Kutambahkan supaya langkah kedua tidak kosong saat minggunya belum direncanakan. Awalnya hanya tiga yang tampil.
6. Dari questline yang menjadi fokus minggu, hanya satu langkah berikutnya yang ditawarkan.
7. Kalau aplikasi terbuka melewati tengah malam, panduannya tidak tiba-tiba muncul. Baru tampil saat aplikasinya dilihat lagi.
8. Kalau sebuah lembar atau halaman lain sedang terbuka, panduannya menunggu.
9. Kalau data akun belum selesai disinkronkan, panduannya belum dibuka, supaya tidak tampil dua kali.
10. Ajakan akhir pekan punya tombol X yang menyembunyikannya sampai minggu berikutnya, di perangkat itu saja.

## Yang sengaja belum ada

- Ikrar kemarin dan pengingat habit: tahap 9, bersama habit.
- Halaman Selamat Datang: tahap 10.

## Cara mencobanya

1. Tutup aplikasi sampai benar-benar keluar, lalu buka lagi. Rencanakan Hari Ini terbuka sendiri. Kalau hari ini sudah pernah tampil, buka lewat ikon kiri atas.
2. Tutup dan buka lagi: kali ini tidak boleh muncul.
3. Kalau ada tugas yang belum selesai dari kemarin, coba ketiga pilihannya.
4. Di langkah kedua, lepas satu centang dan centang satu tugas lain. Setelah selesai, cek Hari Ini dan Weekly.
5. Pilih dua fokus, tekan **Mulai hari ini**, cek panel Fokus.
6. Hari Sabtu: ajakan menutup minggu harus ada di atas Fokus. Ikuti sampai rencana minggu depan tersimpan. Ajakannya harus hilang.
7. Hari Senin: ajakan minggu baru harus ada kalau minggunya belum punya fokus.

## Hasil tes

- 178 tes otomatis lulus, termasuk ajakan Sabtu, Minggu, dan Senin.
- Emulator Android: panduan terbuka sendiri, tidak muncul lagi setelah Lewati dan tutup paksa, dan hasil ketiga langkahnya benar di Hari Ini.
- Ajakan mingguan tidak muncul di hari Jumat, sesuai aturan.

**Belum diuji di perangkat:** ajakan di hari Sabtu, Minggu, dan Senin, karena tesnya berjalan hari Jumat. Juga HP asli dan staging. Catatan: setelah ini ditulis, Ryal menguji tahap 8 di HP asli dan staging, dan lolos. Lihat [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md).
