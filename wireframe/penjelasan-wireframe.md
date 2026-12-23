# Penjelasan Wireframe

Satu dokumen untuk semua section. Setiap section baru ditambahkan di bawah section sebelumnya. Layar dan alurnya mengacu pada [daftar-layar.md](../docs/rancangan-aplikasi/daftar-layar.md) dan [alur-pengguna.md](../docs/rancangan-aplikasi/alur-pengguna.md).

## Daftar section

Urutan sesuai urutan pengerjaan.

| Section | Layar | Script | Status |
| --- | --- | --- | --- |
| [B. Hari Ini dan tugas](#section-b-hari-ini-dan-tugas) | 4, 5, 21, 22 | [section-b-hari-ini.ts](script-figma/section-b-hari-ini.ts) | Tata letak disetujui Ryal, 24 Desember 2026 |
| [C. Minggu](#section-c-minggu) | 8, 9, 10 | [section-c-minggu.ts](script-figma/section-c-minggu.ts) | Sudah dijalankan Ryal di Figma, 24 Desember 2026 |
| [D. Project](#section-d-project) | 11, 12, 13 | [section-d-project.ts](script-figma/section-d-project.ts) | Menunggu review Ryal |
| E. Habit dan Karakter | 14, 15, 17 | - | Belum dimulai |
| A. Awal | 24, 1, 2 | - | Belum dimulai |
| F. Pendukung dan web | 3, 6, 7, 16, 18, 19, 20, 23, web 4, 8, 13 | - | Belum dimulai |

## Cara menjalankan script

1. Buka file Figma, lalu jalankan plugin **Scripter**.
2. Tekan tombol **+** di kiri atas Scripter untuk membuat script baru. Jangan memakai "Introduction" atau salinannya, karena contoh bawaan itu bisa memunculkan error `expecting ';'`.
3. Hapus isi yang ada, jika ada. Salin seluruh isi file script dari folder `script-figma/`, tempel, lalu tekan **Run** (ikon segitiga).
4. Tunggu pesan "... layar jadi". Kalau section itu belum ada, hasilnya menjadi section baru di bawah yang lain. Kalau sudah ada, isinya ditimpa di tempat yang sama.
5. Untuk mencoba alurnya, pilih layar awal section itu, lalu tekan **Present**.

Hal yang berlaku untuk semua section:

- Saat menimpa, letak section dan letak setiap layar tidak berubah. Hanya isi layarnya yang diganti, jadi versi lama tidak perlu dihapus dulu.
- Perubahan yang dibuat sendiri **di dalam** layar ikut tertimpa. Catatan atau gambar di luar layar tidak disentuh.
- Section lama dikenali dari namanya. Kalau namanya sudah diganti, atau ada dua section bernama sama, klik dulu section yang ingin ditimpa sebelum menekan Run.
- Jalankan semua section di halaman yang sama. Tombol menuju layar di section lain tersambung sendiri setelah section itu dibuat.
- Wireframe hanya memindahkan layar. Mencentang tugas atau memilih tombol pilihan belum mengubah gambar.
- Warna latar di belakang layar adalah `#EFE7C7`, sama dengan warna workspace Figma Ryal. Warnanya bisa diganti di baris `WARNA_LATAR` pada awal script.
- Mulai section C, judul section digambar sebagai kotak hitam dengan tulisan tebal dan garis tepi berwarna `#EFE7C7`.

---

## Section B: Hari Ini dan tugas

7 gambar untuk 4 layar. Layar awal: 05-1. Pratinjau: [section-b-pratinjau.png](section-b-pratinjau.png).

### Gambaran alur

```
Buka aplikasi pertama kali hari itu
        |
        v
05-1 Bereskan kemarin -> 05-2 Pilih tugas -> 05-3 Pilih fokus -> 04-1 Hari Ini
        |                     |                    |                 |
        +------- Lewati ------+--------------------+---------------->|
                                                                     |- ketuk tugas -> 22 Detail Tugas
                                                                     '- tombol +    -> 21 Tambah Cepat
```

Jika hari ini belum punya tugas, yang tampil adalah 04-2 (kosong).

### 04-1 Hari Ini: terisi

- **Fungsi:** menjawab "apa yang harus aku kerjakan sekarang?"
- **Fokus:** daftar Fokus, maksimal 3 tugas terpenting, diletakkan paling atas setelah kartu karakter.
- **Isi:**
  - Judul, dengan ikon daftar (buka lagi Rencanakan Hari Ini) dan ikon cari.
  - Kartu karakter: level, XP, Api semangat, Daily Quest. Dibuat ringkas supaya memotivasi tanpa mengalahkan tugas.
  - Fokus, Terlambat, Tugas lain, Habit hari ini, dan Selesai yang terlipat.
- **Alur:** centang kotak untuk menyelesaikan, ketuk nama tugas untuk melihat detail, tekan + atau - pada habit.
- **Koneksi:**
  - Datang dari 05-3, atau dari tombol Lewati.
  - Tugas ke 22, tombol + ke 21, ikon daftar ke 05-1.
  - Label "Skripsi" ke 13 Detail Project, kartu karakter ke 17, ikon cari ke 7, "Lihat semua" ke 14.
- **Kondisi khusus:** bagian Terlambat hilang jika tidak ada tugas telat. Jika isinya lebih panjang dari layar, daftar bisa digulir, sedangkan menu bawah dan tombol + tetap di tempat.

### 04-2 Hari Ini: kosong

- **Fungsi:** membantu pengguna yang bingung harus mulai dari mana.
- **Fokus:** pertanyaan "Apa satu hal terpenting hari ini?"
- **Isi:** pertanyaan pemandu, isian satu tugas, tombol Rencanakan Hari Ini, dan tombol Ambil dari Papan Quest.
- **Alur:** pilih salah satu dari tiga jalan: tulis satu tugas, dipandu langkah demi langkah, atau ambil quest ringan untuk hari ini.
- **Koneksi:** isian ke 21, Rencanakan Hari Ini ke 05-1, Ambil dari Papan Quest ke 6 (Paket Harian).
- **Kondisi khusus:** contoh ini memakai pengguna baru (level 1, 0 XP).

### 05-1 Rencanakan Hari Ini: bereskan kemarin

- **Fungsi:** memastikan tugas kemarin tidak tercecer.
- **Fokus:** tiga pilihan di setiap tugas: Hari ini, Pindah hari, atau Hapus.
- **Isi:** tugas kemarin yang belum selesai, dan Habit Penting kemarin yang belum diisi.
- **Alur:** beri satu keputusan untuk tiap tugas, isi habit, lalu Lanjut.
- **Koneksi:** terbuka sendiri saat aplikasi pertama dibuka hari itu. Lanjut ke 05-2, Lewati ke 04-1.
- **Kondisi khusus:** langkah ini tidak muncul jika tidak ada sisa kemarin.

### 05-2 Rencanakan Hari Ini: pilih tugas

- **Fungsi:** memilih tugas hari ini dari rencana minggu, bukan mengarang dari nol.
- **Fokus:** kotak centang pada daftar "Dari rencana minggu ini".
- **Isi:** tugas dari rencana minggu, tugas yang tenggatnya dekat, tombol Tambah tugas baru, dan jumlah tugas terpilih.
- **Alur:** centang secukupnya. Jumlah di bawah membantu pengguna sadar kalau terlalu banyak.
- **Koneksi:** Tambah tugas baru ke 21, Kembali ke 05-1, Lanjut ke 05-3, Lewati ke 04-1.
- **Kondisi khusus:** jika minggu ini belum direncanakan, bagian atas berisi tautan "Rencanakan minggu dulu" ke 9. Kondisi ini belum digambar.

### 05-3 Rencanakan Hari Ini: pilih fokus

- **Fungsi:** memilih maksimal 3 tugas terpenting.
- **Fokus:** nomor 1, 2, 3 yang muncul sesuai urutan ketukan.
- **Isi:** semua tugas hari ini, dan pengingat habit hari ini.
- **Alur:** ketuk tugas untuk memberi nomor, ketuk lagi untuk membatalkan, lalu Mulai hari ini.
- **Koneksi:** Mulai hari ini ke 04-1, Kembali ke 05-2.
- **Kondisi khusus:** jika sudah 3, tugas lain tidak bisa dipilih sampai salah satunya dibatalkan. Boleh memilih kurang dari 3.

### 21 Tambah Cepat

- **Fungsi:** mencatat tugas dalam beberapa detik sebelum lupa.
- **Fokus:** isian judul. Keyboard langsung terbuka.
- **Isi:** isian judul, tombol simpan, dan pilihan hari, kategori, kesulitan, serta project.
- **Alur:** ketik judul, tekan simpan. Kotak tetap terbuka untuk tugas berikutnya.
- **Koneksi:** dibuka dari tombol + di semua tab. Ketuk bagian redup untuk menutup dan kembali ke layar sebelumnya.
- **Kondisi khusus:** hanya judul yang wajib. Tombol simpan tidak aktif selama judul kosong. "Hari ini" terpilih otomatis jika dibuka dari Hari Ini.

### 22 Detail Tugas

- **Fungsi:** melengkapi tugas dan memecahnya menjadi langkah kecil.
- **Fokus:** judul dan daftar sub-tugas.
- **Isi:** judul, sub-tugas dengan batang kemajuan, lalu hari dikerjakan, tenggat, prioritas, kesulitan, kategori, project, dan catatan.
- **Alur:** centang sub-tugas satu per satu, geser untuk mengubah urutan, ketuk rincian untuk mengubahnya. XP diberikan saat tugas utamanya ditandai selesai.
- **Koneksi:** dibuka dari tugas mana pun. Project ke 13, Kategori ke 19, Tandai selesai ke 04-1, tanda silang kembali ke layar sebelumnya.
- **Kondisi khusus:** jika semua sub-tugas selesai, aplikasi menawarkan untuk menandai tugasnya selesai. Setelah menghapus tugas, ada pilihan Urungkan beberapa detik.

### Catatan section B

- Tombol menuju layar 6, 7, 13, 14, 17, dan 19 menunggu section lain. Tab Weekly (layar 8) tersambung setelah section C dijalankan.
- Ikon daftar di 04 adalah tambahan baru, supaya Rencanakan Hari Ini bisa dibuka lagi setelah dilewati.

---

## Section C: Minggu

8 gambar untuk 3 layar. Layar awal: 08. Pratinjau: [section-c-pratinjau.png](section-c-pratinjau.png).

### Gambaran alur

```
             Awal minggu                                Akhir minggu
08 Minggu -> 09-1 Sisa minggu lalu     08 Minggu -> 10-1 Yang selesai
             09-2 Pilih fokus                       10-2 Yang tertunda
             09-3 Sebar ke hari                     10-3 Rekap habit
                  |                                      |
                  v                                      v
             08 Minggu                 09-2 Pilih fokus (minggu depan), atau 08
```

Setelah review, pengguna langsung ke 09-2. Langkah 09-1 dilewati karena sisa minggu lalu sudah dibereskan di 10-2.

### 08 Minggu

- **Fungsi:** menjawab "bagaimana mingguku?" dan menjadi pintu ke perencanaan serta review.
- **Fokus:** deretan hari dan tanggal. Tanggal hari ini berada dalam lingkaran.
- **Isi:**
  - Tombol Paket Persiapan di kanan atas, untuk paket beberapa hari seperti Minggu Ujian.
  - Pilihan `Minggu | Project`.
  - Bulan, dan deretan hari Senin sampai Minggu dengan tanggalnya.
  - Fokus minggu ini beserta kemajuannya.
  - Tombol Rencanakan Minggu dan Review Minggu.
  - Tujuh hari dengan ringkasan tugas. Hari yang sudah lewat dibuat redup.
  - Belum dijadwalkan: tugas yang belum punya hari.
- **Alur:** lihat kondisi minggu, lalu buka hari ini atau mulai merencanakan. Geser deretan tanggal ke kiri untuk minggu berikutnya, atau ke kanan untuk minggu sebelumnya. Bulan, fokus, dan daftar hari di bawahnya ikut berganti.
- **Koneksi:** geser tanggal ke 08-2, Rencanakan Minggu ke 09-1, Review Minggu ke 10-1, hari ini ke 04-1, Project ke 11, Paket Persiapan ke 6, tugas ke 22, tombol + ke 21.
- **Kondisi khusus:** tombol hitam (yang ditonjolkan) menyesuaikan waktu. Mulai Sabtu, yang hitam adalah Review Minggu. Untuk minggu yang belum direncanakan, lihat 08-2.

### 08-2 Minggu: digeser ke minggu depan

- **Fungsi:** menunjukkan tampilan setelah deretan tanggal digeser satu minggu.
- **Fokus:** tanggal 28 sampai 3, dan ajakan memilih fokus.
- **Isi:** susunannya sama dengan 08. Tidak ada tanggal yang dilingkari karena hari ini tidak berada di minggu tersebut.
- **Alur:** lihat minggu depan, lalu mulai merencanakan atau kembali.
- **Koneksi:** geser ke kanan atau ketuk "Ke minggu ini" untuk kembali ke 08. Rencanakan Minggu ke 09-1.
- **Kondisi khusus:** Review Minggu tidak tampil untuk minggu yang belum dijalani. Jika minggu melewati pergantian bulan, kedua bulan ditulis.

### 09-1 Rencanakan Minggu: sisa minggu lalu

- **Fungsi:** memulai minggu tanpa membawa tugas yang terlupakan.
- **Fokus:** tiga pilihan di setiap tugas: Minggu ini, Simpan dulu, atau Hapus.
- **Isi:** daftar tugas minggu lalu yang belum selesai, dengan keterangan jika sudah sering dipindah.
- **Alur:** beri satu keputusan untuk tiap tugas, lalu Lanjut.
- **Koneksi:** Lanjut ke 09-2, Lewati ke 08.
- **Kondisi khusus:** langkah ini dilewati jika Review Minggu sudah selesai atau tidak ada sisa. "Simpan dulu" memindahkan tugas ke Belum dijadwalkan.

### 09-2 Rencanakan Minggu: pilih fokus

- **Fungsi:** menentukan hal yang harus beres minggu ini.
- **Fokus:** nomor 1, 2, 3 pada pilihan. Caranya sama dengan memilih fokus harian (05-3), supaya pengguna tidak perlu belajar lagi.
- **Isi:** project yang sedang berjalan, tugas yang bisa dipilih, dan tombol Tulis tugas baru.
- **Alur:** pilih 1 sampai 3, lalu Lanjut.
- **Koneksi:** Tulis tugas baru ke 21, Kembali ke 09-1, Lanjut ke 09-3.
- **Kondisi khusus:** jika belum punya project, kelompok Project tidak tampil.

### 09-3 Rencanakan Minggu: sebar ke hari

- **Fungsi:** memberi hari untuk setiap tugas.
- **Fokus:** tugas yang sedang dipilih (hitam) dan tempat menaruhnya (garis putus-putus).
- **Isi:** tugas yang belum dijadwalkan, dan tujuh hari dengan tugasnya masing-masing. Angka di kanan menunjukkan jumlah tugas agar satu hari tidak terlalu penuh.
- **Alur:** ketuk tugas, ketuk harinya, ulangi, lalu Simpan rencana.
- **Koneksi:** Simpan rencana ke 08, Kembali ke 09-2.
- **Kondisi khusus:** yang diubah adalah hari dikerjakan. Tenggat tidak ikut berubah. Tugas boleh dibiarkan tanpa hari.

### 10-1 Review Minggu: yang selesai

- **Fungsi:** menunjukkan hasil kerja seminggu, supaya pengguna merasa ada kemajuan.
- **Fokus:** tiga angka besar: tugas selesai, XP, dan Daily Quest.
- **Isi:** tiga angka, fokus yang beres, dan tugas lain yang selesai.
- **Alur:** baca sebentar, lalu Lanjut.
- **Koneksi:** Lanjut ke 10-2, Lewati ke 08.
- **Kondisi khusus:** jika tidak ada yang selesai, kalimatnya menyemangati, bukan menghakimi.

### 10-2 Review Minggu: yang tertunda

- **Fungsi:** memutuskan nasib tugas yang belum selesai.
- **Fokus:** tiga pilihan di setiap tugas: Minggu depan, Simpan dulu, atau Hapus.
- **Isi:** kartu tugas yang sama bentuknya dengan 05-1 dan 09-1.
- **Alur:** beri satu keputusan untuk tiap tugas, lalu Lanjut.
- **Koneksi:** Lanjut ke 10-3, Kembali ke 10-1.
- **Kondisi khusus:** langkah ini dilewati jika semua tugas selesai.

### 10-3 Review Minggu: rekap habit

- **Fungsi:** melihat kebiasaan seminggu dan menutup review.
- **Fokus:** hasil tiap habit, lalu bonus XP.
- **Isi:** rekap menurut tiga tipe habit berupa angka tanpa grafik, dan kartu bonus.
- **Alur:** baca rekap, lalu lanjut merencanakan minggu depan atau selesai.
- **Koneksi:** Rencanakan minggu depan ke 09-2, Selesai ke 08.
- **Kondisi khusus:** jika belum punya habit, bagian rekap diganti ajakan singkat membuat habit.

### Catatan section C

- Deretan tanggal di 08 mengikuti usulan Ryal. Warna lingkaran hari ini ditentukan di tahap Desain UI.
- Bonus 50 XP di 10-3 hanya contoh. Angkanya belum diputuskan.
- Contoh isinya memakai tanggal berbeda: 08 pada Rabu 23 Desember, 10 pada akhir minggu itu, dan 09 untuk minggu berikutnya.
- Tombol menuju layar 6, 11, 14, dan 17 menunggu section lain.

---

## Section D: Project

6 gambar untuk 3 layar. Layar awal: 11. Pratinjau: [section-d-pratinjau.png](section-d-pratinjau.png).

### Gambaran alur

```
08 Minggu <-> 11 Project -> 12-1 Tujuan
                  |         12-2 Tenggat
                  |         12-3 Milestone
                  |         12-4 Tugas kecil
                  v              |
              13 Detail Project <-
                  |
                  v
              Kirim ke minggu ini -> 08 Minggu
```

Susunannya: project dipecah menjadi milestone (tahap besar), lalu tugas kecil, lalu sub-tugas jika perlu.

### 11 Project

- **Fungsi:** melihat semua pekerjaan besar dan kemajuannya.
- **Fokus:** batang kemajuan dan baris "Berikutnya" di setiap kartu, supaya pengguna langsung tahu langkah selanjutnya.
- **Isi:**
  - Tombol Buat Project di kanan atas, di tempat yang sama dengan Paket Persiapan di layar 08.
  - Pilihan `Minggu | Project`.
  - Kartu tiap project: nama, kategori, tenggat, batang kemajuan, dan langkah berikutnya.
  - Project selesai, dilipat di bawah.
- **Alur:** lihat kemajuan, lalu buka satu project atau buat yang baru.
- **Koneksi:** kartu ke 13, Buat Project ke 12-1, Minggu ke 08, tombol + ke 21.
- **Kondisi khusus:** saat belum ada project, tampil contoh singkat dan tombol Buat Project. Kartu diurutkan dari tenggat terdekat, dan yang tanpa tenggat di bawah.

### 12-1 Buat Project: tujuan

- **Fungsi:** menetapkan hasil akhir sebelum memikirkan caranya.
- **Fokus:** pertanyaan "Apa hasil akhirnya?"
- **Isi:** nama project, hasil akhir, kategori, dan tiga contoh hasil akhir untuk yang bingung.
- **Alur:** isi nama dan hasil akhir, pilih kategori, lalu Lanjut.
- **Koneksi:** Lanjut ke 12-2, Batal ke 11.
- **Kondisi khusus:** nama wajib diisi. Hasil akhir boleh kosong. Jika sudah ada isian, Batal bertanya dulu sebelum membuangnya.

### 12-2 Buat Project: tenggat

- **Fungsi:** memberi batas waktu pada project.
- **Fokus:** kalender, dengan tanggal terpilih di dalam lingkaran hitam.
- **Isi:** pilihan Tanpa tenggat atau Pilih tanggal, kalender, dan sisa waktu dalam minggu.
- **Alur:** pilih tanggal atau Tanpa tenggat, lalu Lanjut.
- **Koneksi:** Lanjut ke 12-3, Kembali ke 12-1, Batal ke 11.
- **Kondisi khusus:** jika Tanpa tenggat dipilih, kalender disembunyikan. Tanggal yang sudah lewat tidak bisa dipilih.

### 12-3 Buat Project: milestone

- **Fungsi:** memecah project menjadi 2 sampai 5 tahap besar.
- **Fokus:** daftar bernomor, karena urutannya menjadi urutan pengerjaan.
- **Isi:** milestone dengan tombol hapus dan pegangan geser, isian milestone baru, dan penjelasan singkat arti milestone.
- **Alur:** tulis tahap besar, geser jika urutannya salah, lalu Lanjut.
- **Koneksi:** Lanjut ke 12-4, Kembali ke 12-2, Batal ke 11.
- **Kondisi khusus:** Lanjut baru aktif setelah ada 2 milestone. Isian baru hilang setelah ada 5.

### 12-4 Buat Project: tugas kecil

- **Fungsi:** membuat langkah pertama yang cukup kecil untuk langsung dikerjakan.
- **Fokus:** tugas untuk milestone pertama saja, supaya pengguna tidak harus merencanakan semuanya sekarang.
- **Isi:** daftar tugas dengan tingkat kesulitan (menentukan XP), isian tugas baru, dan milestone lain yang boleh diisi nanti.
- **Alur:** tulis tugas, ketuk kesulitan untuk mengubahnya, lalu Buat project.
- **Koneksi:** Buat project ke 13, Kembali ke 12-3, Batal ke 11.
- **Kondisi khusus:** tugas baru otomatis berkesulitan Mudah. Tugas belum punya hari sampai dikirim ke minggu ini.

### 13 Detail Project

- **Fungsi:** menjalankan project, dari melihat kemajuan sampai mengerjakan langkah berikutnya.
- **Fokus:** kartu "Langkah berikutnya", yaitu tugas pertama yang belum selesai.
- **Isi:**
  - Nama, kategori, tenggat, dan hasil akhir.
  - Batang kemajuan: tugas selesai dibagi semua tugas.
  - Langkah berikutnya, bisa langsung dicentang.
  - Tombol Kirim ke minggu ini.
  - Milestone yang bisa dibuka-tutup beserta tugasnya, tombol tambah tugas, dan tombol tambah milestone.
  - Menu tiga titik: ubah, tandai selesai, hapus.
- **Alur:** kerjakan langkah berikutnya, atau kirim tugas ke minggu ini supaya muncul di Weekly dan Hari Ini.
- **Koneksi:** tugas ke 22, Kirim ke minggu ini ke 08, Tambah tugas ke 21, panah kembali ke 11. Label Skripsi di 04-1 dan baris Project di 22 juga menuju ke sini.
- **Kondisi khusus:** jika satu milestone selesai, aplikasi mengajak mengisi tugas milestone berikutnya. Jika semua tugas selesai, aplikasi bertanya apakah project sudah selesai.

### Catatan section D

- **Usulan, perlu persetujuan Ryal:** Kirim ke minggu ini hanya mengirim tugas yang belum punya hari dari milestone yang sedang berjalan. Tugasnya masuk ke Belum dijadwalkan di layar 08, lalu harinya dipilih di sana. Jumlahnya tertulis di tombol.
- Isian Hasil akhir di 12-1 terpisah dari nama, supaya tujuannya tetap terlihat di 13.
- Layar 13 menunjukkan project Skripsi setelah berjalan beberapa waktu, bukan sesaat setelah dibuat. Pada project baru, kemajuannya 0%.
- Tombol menuju layar 14 dan 17 menunggu section E.
