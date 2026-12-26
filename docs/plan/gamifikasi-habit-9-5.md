# Rencana Langkah 9.5: Habit di Layar Lain

Status: **disetujui Ryal dan sudah dikerjakan, 26 Desember 2026**.

Setelah langkah 9.4, habit baru bisa dicatat dari tab Habit. Langkah ini menampilkannya di Hari Ini, Rencanakan Hari Ini, dan Review Minggu. Catatannya satu, jadi menekan + di Hari Ini langsung terlihat juga di tab Habit.

Rancangan layarnya ada di [daftar-layar.md](../rancangan-aplikasi/daftar-layar.md), layar 4, 5, dan 10.

## Yang dikerjakan

1. **Hari Ini di HP:** bagian "Habit hari ini" di paling bawah bingkai tugas, dengan hitungan seperti "1 dari 2". Bisa diciutkan seperti bagian lain. Tombolnya 68% dari ukuran di tab Habit, tetapi area sentuhnya tetap besar.
2. **Hari Ini di web, tiga bagian:** menu, tugas, lalu karakter dan habit. Bagian tengah saja yang digulir. Panel Tambah Cepat, Detail Tugas, dan Detail Habit menutupi bagian kanan.
3. **Rencanakan Hari Ini, langkah 1:** Ikrar kemarin yang belum diisi, dengan tombol + dan -.
4. **Rencanakan Hari Ini, langkah 3:** daftar "Jangan lupa habit hari ini" sebagai pengingat.
5. **Review Minggu, langkah 3:** rekap habit menurut tipenya, di atas bonus XP.

## Satu perubahan dari rencana lama

Dulu karakter besar di Hari Ini versi web dijadwalkan di langkah 9.6. Usulannya **dikerjakan sekalian di 9.5**. Bingkai Habit letaknya tepat di bawah karakter, dan garisnya harus sejajar dengan bingkai tugas. Kalau karakternya menyusul, bagian kanan harus disusun dua kali dan sementara itu terlihat kosong.

Langkah 9.6 tetap mengerjakan tab Karakter, Pilih Class, Tampilan, serta Akun dan Sinkronisasi. Gambar karakternya tinggal dipakai lagi di sana.

## Aturan yang diusulkan

| Hal | Usulan |
| --- | --- |
| Habit yang tampil di Hari Ini | Latihan, Ikrar yang dijadwalkan hari itu, lalu Godaan |
| Hitungan "1 dari 4" | Latihan dan Ikrar saja, sama seperti di tab Habit. Godaan tidak dihitung |
| Setelah + ditekan | Tombolnya menyala dan barisnya tetap di tempat, supaya mudah dibatalkan |
| Nama habit ditekan | Membuka Detail Habit |
| Belum ada habit | Di HP bagiannya tidak tampil. Di web ada "Belum ada habit" dan tombol Tambah habit |
| Tidak ada tugas, tetapi ada habit | Ajakan "Apa satu hal terpenting hari ini?" tetap tampil, dan habitnya di bawahnya |
| Ikrar kemarin di langkah 1 | Disimpan saat menekan Lanjut, sama seperti keputusan untuk tugas. Yang dibiarkan kosong tidak berubah |
| Langkah 1 tampil | Kalau ada tugas yang tersisa **atau** Ikrar yang belum diisi |
| Pengingat di langkah 3 | Latihan dan Ikrar hari itu. Hanya pengingat, tidak bisa ditekan |
| Rekap Latihan dan Godaan | Jumlahnya dalam minggu itu, misalnya "5 kali" |
| Rekap Ikrar | Yang dijalankan dari jumlah jadwalnya, misalnya "6 dari 7 hari". Saat review di hari Minggu, Ikrar hari itu yang belum diisi belum ikut dihitung |
| Habit yang dibuat di tengah minggu | Dihitung sejak hari dibuat |
| Belum ada habit saat review | Rekapnya tidak tampil, hanya penutup dan bonus XP seperti sekarang |

## Yang tidak termasuk

- Petunjuk pertama kali, misalnya petunjuk Daily Quest: tahap 10.
- Tab Karakter dan Pilih Class: langkah 9.6. Di Hari Ini versi web, class-nya masih selalu Novice.
- Latar ikon aplikasi yang baru ("Cahaya dari tengah"): langkah 9.7, tepat sebelum rilis ke staging.

Database dan teknologinya tidak berubah.

## Cara mengujinya

- Tes otomatis untuk hitungan, Ikrar kemarin, dan rekap mingguan.
- Dibandingkan dengan mockup, terang dan gelap.
- Dicoba di Chrome dan emulator, termasuk saat offline, layar sempit, dan huruf besar.

Langkah ini selesai kalau catatan habit sama di semua layar.

## Catatan setelah dikerjakan

- Kalau habitnya lebih banyak daripada tinggi bingkainya di web, daftar habit bisa digulir sendiri. Garis atas dan bawah bingkainya tetap sejajar dengan bingkai tugas selama tugasnya muat satu layar.
- Tulisan tombol di bawah layar Rencanakan dan Review sekarang selalu satu baris, mengikuti permintaan Ryal untuk Weekly. Kalau sempit, hurufnya mengecil sedikit.
- Di langkah 1 versi web, tombol pilihan tugas pindah ke bawah nama tugas kalau kolomnya sempit atau hurufnya besar.
