# Rencana Tahap 9: Gamifikasi dan Habit Tracker

Status: **disetujui Ryal, 25 Desember 2026**, termasuk aturan tambahan. Langkah 9.0 sampai 9.6 sudah dikerjakan. Ryal sudah mencoba 9.6. Langkah 9.7 selesai di sisi Claude dan menunggu rilis staging serta uji Ryal, lihat [gamifikasi-habit-9-7.md](gamifikasi-habit-9-7.md).

Aturan gamenya sudah disetujui dan ada di [fitur.md](../rancangan-aplikasi/fitur.md). Susunan layarnya ada di [daftar-layar.md](../rancangan-aplikasi/daftar-layar.md), gambarnya di `mockup-hi-fi/`. Dokumen ini hanya menjelaskan urutan pengerjaannya.

## Hasil akhir tahap ini

Menyelesaikan tugas memberi XP dan level naik. Daily Quest dan Api semangat jalan. Habit bisa dibuat dan dicatat. Tab Karakter lengkap. Semuanya jalan di Android dan web, termasuk saat offline.

## Revisi dan tambahan dari Ryal

Permintaan Ryal, 25 Desember 2026. Dikerjakan paling dulu (langkah 9.0).

### R1. Panel Tambah Cepat di web ikut tertutup saat klik area kosong

- **Sekarang:** hanya tombol Esc yang menutup panel kanan.
- **Menjadi:** klik di area kosong halaman juga menutupnya. Perilakunya sama dengan Esc.
- Klik pada tombol, kotak centang, atau menu tetap menjalankan fungsinya dan tidak menutup panel.
- Usulan: berlaku juga untuk panel Detail Tugas, supaya kedua panel sama.

### R2. "Belum dijadwalkan" di Weekly hanya berisi tugas minggu itu

- **Sekarang:** semua tugas tanpa hari ikut tampil, termasuk tugas questline bentuk Daftar. Karena itu daftarnya penuh.
- **Menjadi:** hanya tugas yang direncanakan untuk minggu yang sedang dilihat, tetapi harinya belum dipilih. Sumbernya: tombol + di Weekly, **Kirim ke minggu ini**, fokus minggu, dan tugas yang ditarik dari satu hari ke "Belum dijadwalkan".
- Tugas tanpa minggu tetap bisa ditemukan di Questline, Cari, Rencanakan Minggu, dan Rencanakan Hari Ini. Datanya tidak diubah.
- Sisa dari minggu lalu tidak lagi ikut tampil di sini. Itu dibereskan lewat Review Minggu atau langkah pertama Rencanakan Minggu.
- Daftar pilihan di Rencanakan Minggu dan Rencanakan Hari Ini **tidak diubah**, karena di sana pengguna memang sedang memilih tugas.

### R3. Review Minggu dilakukan di hari Minggu

Aturan ini disetujui Ryal pada 25 Desember 2026, dan menggantikan aturan "terbuka setelah 7 hari" serta ajakan di hari Sabtu.

- Yang dinilai adalah satu minggu utuh, dari Senin sampai Minggu.
- Tombol Review di Weekly selalu bisa ditekan. Di hari Minggu isinya review minggu ini. Dari Senin sampai Sabtu isinya review minggu lalu, sampai tergantikan di hari Minggu berikutnya.
- Minggu yang sudah direview hanya menampilkan ringkasannya saat dibuka lagi.
- Bonus 50 XP didapat sekali untuk tiap minggu, dan masih bisa diambil sampai Sabtu.

**Kapan ajakan mingguan muncul:**

| Hari | Tempat | Isi |
| --- | --- | --- |
| Minggu | Hari Ini | Notifikasi mengambang di atas tombol tambah: "Review minggumu sudah siap!". Hilang setelah minggu ini direview, atau ditutup dengan digeser ke kiri atau ke kanan |
| Minggu | Rencanakan Hari Ini, langkah yang pertama terbuka | Baris info yang sama, dengan tulisan "Boleh sekarang atau nanti malam." Hilang setelah minggu ini direview |
| Senin | Rencanakan Hari Ini, sebelum langkah 1 | Halaman pembuka "Minggu baru dimulai!". Mengajak mereview minggu lalu kalau belum dilakukan, lalu merencanakan minggu ini kalau belum punya fokus. Bisa dilewati dengan "Nanti saja, langsung ke hari ini" |
| Selasa sampai Minggu | Rencanakan Hari Ini | Cukup tautan "Rencanakan minggu dulu", selama belum punya fokus |

**Setelah halaman pembuka hari Senin:**

- Selesai atau keluar dari Review Minggu kembali ke halaman pembuka. Isinya lalu berganti ke ajakan merencanakan minggu ini.
- Kalau keduanya sudah beres, halaman pembuka langsung berganti ke langkah harian.
- Sisa tugas yang sudah dibereskan di Review Minggu tidak ditanyakan lagi di langkah pertama.

**Pengguna baru:**

- Daftar Senin sampai Sabtu: review pertamanya di hari Minggu itu juga, dengan data sejak ia mendaftar.
- Daftar di hari Minggu: review pertamanya di hari Minggu berikutnya. Hari Senin besoknya ia hanya diajak merencanakan.
- Sebelum review pertama, tombolnya redup dengan tulisan "Review pertamamu hari Minggu, 27 Desember" (tanggalnya menyesuaikan).
- **Saat penilaian:** akun yang baru dibuat dosen belum tentu bisa mencoba Review. Sediakan akun demo yang sudah melewati satu hari Minggu.

**Kalau review dilakukan Minggu pagi:**

- Tugas untuk hari Minggu itu tidak ditanyakan sebagai "belum selesai", karena masih bisa dikerjakan.
- Tugas yang selesai sore atau malamnya tetap dihitung. Di layarnya tertulis "Tugas yang kamu selesaikan sampai malam ini tetap dihitung."
- Kalau ada tugas yang selesai setelah review, hasil akhirnya disebut di halaman pembuka hari Senin: "Minggu lalu kamu menyelesaikan 14 tugas." Kalau halaman pembukanya tidak perlu tampil, hasilnya menjadi satu baris kecil di langkah pertama.

**Supaya tidak dobel:** tanda "sudah direview" disimpan sebagai baris bonus di `xp_events`. ID-nya dibentuk dari akun dan tanggal Senin minggunya, jadi HP dan web yang sama-sama offline tetap menghasilkan satu catatan.

### R4. Tarik dan lepas tugas di Weekly versi HP

- Tekan dan tahan tugas, lalu seret ke hari lain atau ke "Belum dijadwalkan".
- Ditekan dan ditahan supaya tidak bentrok dengan menggulir layar dan geser untuk hapus.
- Daftar hari yang tertutup bisa langsung menerima tugas. Layar ikut bergulir saat tugas dibawa ke tepi atas atau bawah.
- Hari yang sudah lewat dan tugas yang sudah selesai tidak bisa dipakai, sama seperti di web.
- Cara lama (ketuk tugas, lalu pilih hari di Detail Tugas) tetap bisa.
- **HP bergetar ringan sekali** saat tugas terangkat dan siap diseret.

### R5. Getar saat geser untuk hapus

- **Sekarang:** getarnya sudah ada di kode (sekali, saat kartu mentok), tetapi Ryal belum merasakannya. Belum diuji ulang di HP asli.
- Ryal memastikan getaran sentuh di HP-nya menyala, jadi kemungkinan besar jenis getarnya terlalu halus untuk HP itu (belum dibuktikan).
- **Perbaikan:** ganti ke getar yang lebih kuat (jenis "tekan lama" bawaan Android), dipakai juga untuk R4. Tidak perlu paket tambahan. Lolos jika Ryal merasakannya di HP asli.

### R6. Ikon aplikasi Android dan ikon tab browser

- **Sekarang:** keduanya masih ikon bawaan Flutter.
- **Menjadi:** memakai ikon yang sudah dibuat di `mockup-hi-fi/ikon-aplikasi/` ([logo.md](../rancangan-aplikasi/logo.md)).
- Android: ikon adaptif (depan, belakang, dan monokrom) untuk berbagai bentuk ikon HP.
- Ikon tab browser diberi latar gading dan bingkai emas, supaya tetap terlihat di tab gelap (permintaan Ryal, 25 Desember 2026).
- Web: ikon tab browser, ikon saat dipasang di layar utama, dan ikon Apple.
- Animasi splash screen tetap di tahap 10.

## Langkah kerja

Satu langkah demi satu langkah. Tiap langkah dicoba dulu sebelum lanjut.

| Langkah | Isi | Selesai jika | Target |
| --- | --- | --- | --- |
| 9.0 Revisi | R1 sampai R6 | Semuanya lolos dicoba di HP dan web | 26 Des |
| 9.1 Desain web yang tertunda | Kode desain web baru untuk Hari Ini, Tambah Cepat, dan Detail Tugas (mockup sudah disetujui) | Sama dengan mockup web | 26 Des |
| 9.2 Aturan game | Hitungan XP, level, Daily Quest, dan Api semangat, terpisah dari tampilan (`lib/game`) | Tiap aturan punya tes otomatis | 27 Des |
| 9.3 XP di layar | XP saat tugas dicentang, baris level di Hari Ini, popup Naik Level (23), XP dan bonus di Review Minggu | XP bertambah dan bisa ditarik kembali, juga saat offline | 28 Des |
| 9.4 Habit | Layar Habit (14), Tambah dan Ubah (15), Detail (16), streak, XP habit, isi kemarin | Tiga jenis habit bisa dibuat, dicatat, dan streak-nya benar | 29 Des |
| 9.5 Habit di layar lain | Hari Ini (di web tiga bagian, dengan karakter besar), Rencanakan Hari Ini (termasuk Ikrar kemarin), rekap di Review Minggu | Catatan habit sama di semua layar | 30 Des |
| 9.6 Karakter | Layar 17, Pilih Class (18), Tampilan (17-2), Akun dan Sinkronisasi (20) | Class memberi bonus 20% dan tema bisa diganti | 31 Des |
| 9.7 Uji dan rilis | Latar ikon aplikasi baru, tata letak web layar baru, uji di emulator, Chrome, HP asli, lalu staging | Ryal menyatakan lolos | 1 Jan |

Target ini lebih awal dari [grandplan.md](grandplan.md) (2-3 Januari), supaya ada sisa waktu untuk uji teman sekitar 2 Januari dan uji penuh 4 Januari.

**Kalau tertinggal**, yang dikurangi berurutan: Detail Habit (16), Akun dan Sinkronisasi dibuat sederhana, lalu tata letak web untuk layar lebar.

## Aturan tambahan (disetujui)

Hal-hal ini belum tertulis di fitur.md, dan sudah disetujui Ryal.

1. Tugas yang sudah selesai sebelum tahap 9 tidak mendapat XP susulan.
2. Centang dibatalkan: XP tugas ditarik. Kalau tugas selesai hari itu jadi kurang dari 3, bonus Daily Quest ikut ditarik.
3. Besar XP ditentukan saat tugas dicentang. Mengubah kesulitan sesudahnya tidak mengubah XP.
4. Popup Naik Level hanya muncul sekali untuk tiap level di satu perangkat.
5. Hari ini yang belum selesai belum memutus Api semangat.
6. Bonus Review Minggu 50 XP hanya sekali untuk tiap minggu.

## Catatan teknis

- **Database tidak perlu diubah** untuk tahap ini. Tabel `habits`, `habit_logs`, `xp_events`, dan `daily_logs` sudah ada sejak Fondasi.
- Perkiraan saat ini tidak perlu paket Flutter baru dan tidak ada layanan berbayar.
- Aturan game ada di folder `lib/game`. Daily Quest dihitung dari riwayat XP, bukan dari daftar tugas. Jadi, menghapus tugas yang sudah selesai tidak mengurangi Daily Quest.
- XP dan centangnya disimpan bersamaan di perangkat, jadi tetap jalan saat offline dan dikirim ke server saat online.
- Kalau dua perangkat sama-sama offline lalu bertemu lagi, bonus Daily Quest yang belum tercatat dilengkapi otomatis. Bonusnya tidak pernah tercatat dua kali.
- Popup Naik Level tampil sekali untuk tiap level di tiap perangkat. Di perangkat yang baru dipakai masuk, level lama tidak dirayakan lagi.
- Tombol "Pilih Class" di popup level 5 sudah dipasang di langkah 9.6. Tombolnya hanya muncul saat baru mencapai level 5 dan belum punya class.
- Tepat setelah masuk akun, Rencanakan Hari Ini menunggu data selesai diunduh sebelum memilih langkahnya. Saat offline tidak menunggu. Kalau unduhannya baru selesai belakangan, langkahnya dipilih ulang selama belum ada yang diubah.
- Easter egg Tingle (siluet dan balon peta) dikerjakan di tahap 10. Mockup-nya sudah ada di `mockup-hi-fi/easter-egg/`.
- Petunjuk pertama kali tetap di tahap 10. Catatan untuk tahap itu: aturan kolom `seen_hints` di database belum menerima `swipe_delete`, jadi perlu satu perubahan kecil.

## Cara menguji tiap langkah

1. Tes otomatis untuk aturan baru.
2. Claude Code mencoba di emulator dan Chrome.
3. Ryal mendapat langkah singkat untuk mencobanya sendiri.
4. Tiap layar diperiksa: langsung berubah tanpa refresh, jalan saat offline, terang dan gelap.

Semua commit, push, dan merge tetap dikerjakan Ryal.
