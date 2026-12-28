# Penjelasan Wireframe

Satu dokumen untuk semua section. Setiap section baru ditambahkan di bawah section sebelumnya. Layar dan alurnya mengacu pada [daftar-layar.md](../docs/rancangan-aplikasi/daftar-layar.md) dan [alur-pengguna.md](../docs/rancangan-aplikasi/alur-pengguna.md).

## Wireframe dan mockup

Mockup hi-fi semua layar sudah disetujui Ryal pada 24 Desember 2026. Pembagian tugasnya:

- **Dokumen ini** diikuti untuk fungsi, alur, dan kondisi khusus tiap layar.
- **Mockup** diikuti untuk tampilan. Tautannya ada di bawah judul tiap layar.
- Jika letak atau warnanya berbeda, mockup yang berlaku. Perbedaan yang penting ditulis di baris **Di mockup**, dan daftarnya ada di [mockup-hi-fi.md](../docs/rancangan-aplikasi/mockup-hi-fi.md).
- Kata "hitam" di dokumen ini berarti warna wireframe. Di mockup, warnanya menjadi biru (tema terang) atau hijau giok (tema gelap).

## Daftar section

Urutan sesuai urutan pengerjaan.

| Section | Layar | Script | Status |
| --- | --- | --- | --- |
| [B. Hari Ini dan tugas](#section-b-hari-ini-dan-tugas) | 4, 5, 21, 22 | [section-b-hari-ini.ts](script-figma/section-b-hari-ini.ts) | Revisi disetujui Ryal, 24 Desember 2026 |
| [C. Minggu](#section-c-minggu) | 8, 9, 10 | [section-c-minggu.ts](script-figma/section-c-minggu.ts) | Revisi disetujui Ryal, 24 Desember 2026 |
| [D. Questline](#section-d-questline) | 11, 12, 13 | [section-d-questline.ts](script-figma/section-d-questline.ts) | Revisi disetujui Ryal, 24 Desember 2026 |
| [E. Habit dan Karakter](#section-e-habit-dan-karakter) | 14, 15, 17 | [section-e-habit-karakter.ts](script-figma/section-e-habit-karakter.ts) | Revisi disetujui Ryal, 24 Desember 2026 |
| [A. Awal](#section-a-awal) | 24, 1, 2 | [section-a-awal.ts](script-figma/section-a-awal.ts) | Revisi disetujui Ryal, 24 Desember 2026 |
| [F. Pendukung dan web](#section-f-pendukung-dan-web) | 3, 6, 7, 16, 18, 19, 20, 23, web 4, 8, 13 | [section-f-pendukung-web.ts](script-figma/section-f-pendukung-web.ts) | Revisi disetujui Ryal, 24 Desember 2026 |

## Cara menjalankan script

1. Buka file Figma, lalu jalankan plugin **Scripter**.
2. Tekan tombol **+** di kiri atas Scripter untuk membuat script baru. Jangan memakai "Introduction" atau salinannya, karena contoh bawaan itu bisa memunculkan error `expecting ';'`.
3. Hapus isi yang ada, jika ada. Salin seluruh isi file script dari folder `script-figma/`, tempel, lalu tekan **Run** (ikon segitiga).
4. Tunggu pesan "... layar jadi". Kalau section itu belum ada, hasilnya menjadi section baru di bawah yang lain. Kalau sudah ada, isinya ditimpa di tempat yang sama.
5. Untuk mencoba alurnya, pilih layar awal section itu, lalu tekan **Present**.

Untuk menjalankan section B dan D sekaligus, pakai [section-b-dan-d.ts](script-figma/section-b-dan-d.ts). Isinya sama dengan kedua script itu, hanya dijadikan satu.

Hal yang berlaku untuk semua section:

- Saat menimpa, letak section dan letak setiap layar tidak berubah. Hanya isi layarnya yang diganti, jadi versi lama tidak perlu dihapus dulu.
- Perubahan yang dibuat sendiri **di dalam** layar ikut tertimpa. Catatan atau gambar di luar layar tidak disentuh.
- Section lama dikenali dari namanya, termasuk nama dari versi sebelumnya. Misalnya, script "D. Questline" menimpa section "D. Project" lalu mengganti namanya. Kalau namanya sudah kamu ganti sendiri, atau ada dua section bernama sama, klik dulu section yang ingin ditimpa sebelum menekan Run.
- Jalankan semua section di halaman yang sama. Tombol menuju layar di section lain tersambung sendiri setelah section itu dibuat.
- Wireframe hanya memindahkan layar. Mencentang tugas atau memilih tombol pilihan belum mengubah gambar.
- Warna latar di belakang layar adalah `#EFE7C7`, sama dengan warna workspace Figma Ryal. Warnanya bisa diganti di baris `WARNA_LATAR` pada awal script.
- Mulai section C, judul section digambar sebagai kotak hitam dengan tulisan tebal dan garis tepi berwarna `#EFE7C7`.

---

## Section B: Hari Ini dan tugas

9 gambar untuk 4 layar. Layar awal: 05-1. Pratinjau: [section-b-pratinjau.png](section-b-pratinjau.png).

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

Mockup: [terang](../mockup-hi-fi/section-b/04-1-hari-ini-terisi.png), [gelap](../mockup-hi-fi/section-b/gelap/04-1-hari-ini-terisi-gelap.png), [web](../mockup-hi-fi/section-b/w04-1-web-hari-ini.png)

- **Fungsi:** menjawab "apa yang harus aku kerjakan sekarang?"
- **Fokus:** daftar Fokus, maksimal 3 tugas terpenting, diletakkan paling atas setelah baris level.
- **Isi:**
  - Judul, dengan ikon daftar (buka lagi Rencanakan Hari Ini) dan ikon cari.
  - Kartu karakter: level, XP, Api semangat, Daily Quest. Dibuat ringkas supaya memotivasi tanpa mengalahkan tugas.
  - Fokus, Terlambat, Tugas lain, Habit hari ini, dan Selesai yang terlipat.
- **Di mockup:** kartu karakter menjadi satu baris pendek tanpa angka XP: Api semangat, level dan Class, lalu Daily Quest. Terlambat, Tugas lain, dan Habit hari ini berada dalam satu bingkai, dan masing-masing bisa diciutkan. Tidak ada "Lihat semua".
- **Alur:** centang kotak untuk menyelesaikan, ketuk nama tugas untuk melihat detail, geser kartunya ke kiri untuk menghapus, ketuk tombol dropdown untuk melihat sub-tugas, tekan + atau - pada habit. Pada Ikrar, tombol + berada di atas tombol -, sama seperti di layar 14.
- **Koneksi:**
  - Datang dari 05-3, atau dari tombol Lewati.
  - Tugas ke 22, tombol + ke 21, ikon daftar ke 05-1.
  - Tarik judul "Hari Ini" ke bawah ke 04-3.
  - Label "Skripsi" ke 13 Detail Questline, kartu karakter ke 17, ikon cari ke 7.
- **Kondisi khusus:** bagian Terlambat hilang jika tidak ada tugas telat. Jika isinya lebih panjang dari layar, daftar bisa digulir, sedangkan menu bawah dan tombol + tetap di tempat.

### 04-2 Hari Ini: kosong

Mockup: [terang](../mockup-hi-fi/section-b/04-2-hari-ini-kosong.png), [gelap](../mockup-hi-fi/section-b/gelap/04-2-hari-ini-kosong-gelap.png), [web](../mockup-hi-fi/section-b/w04-2-web-hari-ini-kosong.png)

- **Fungsi:** membantu pengguna yang bingung harus mulai dari mana.
- **Fokus:** pertanyaan "Apa satu hal terpenting hari ini?"
- **Isi:** pertanyaan pemandu, isian satu tugas, tombol Rencanakan Hari Ini, dan tombol Ambil dari Papan Quest.
- **Alur:** pilih salah satu dari tiga jalan: tulis satu tugas, dipandu langkah demi langkah, atau ambil quest ringan untuk hari ini.
- **Koneksi:** isian ke 21, Rencanakan Hari Ini ke 05-1, Ambil dari Papan Quest ke 6 (Paket Harian).
- **Kondisi khusus:** contoh ini memakai pengguna baru (level 1, 0 XP). Di mockup, angka XP tidak ditulis.

### 04-3 Hari Ini: tarik untuk refresh

Mockup: [terang](../mockup-hi-fi/section-b/04-3-hari-ini-tarik-refresh.png), [gelap](../mockup-hi-fi/section-b/gelap/04-3-hari-ini-tarik-refresh-gelap.png), [web](../mockup-hi-fi/section-b/w04-3-web-menyinkronkan.png)

**Di mockup:** "Menyinkronkan..." masuk dari atas layar ke dalam header, bukan di bawah judul. Lihat [tema-ui.md](../docs/rancangan-aplikasi/tema-ui.md).

- **Fungsi:** memaksa sinkronisasi, misalnya setelah mengubah tugas di web.
- **Fokus:** tanda "Menyinkronkan..." yang muncul di antara judul dan kartu karakter.
- **Isi:** sama dengan 04-1, tetapi isinya turun karena sedang ditarik.
- **Alur:** tarik layar ke bawah, lalu lepas. Setelah selesai, isinya naik kembali dan data terbaru tampil.
- **Koneksi:** dibuka dari 04-1. Di prototype, ketuk "Menyinkronkan..." untuk kembali ke 04-1.
- **Kondisi khusus:**
  - Berlaku di layar utama keempat tab (04, 08, 14, 17), serta daftar dan detail questline (11, 13, 13-2). Hanya layar ini yang digambar.
  - Saat offline, muncul pesan singkat di bawah layar: "Kamu sedang offline. Data tetap tersimpan di perangkat."
  - Di web, gerakan ini diganti tombol refresh di dekat status sinkron.
  - Perubahan sehari-hari tetap terkirim sendiri, jadi pengguna tidak wajib menarik layar.

### 04-4 Petunjuk: Daily Quest

Mockup: [terang](../mockup-hi-fi/section-b/04-4-petunjuk-daily-quest.png), [gelap](../mockup-hi-fi/section-b/gelap/04-4-petunjuk-daily-quest-gelap.png), [web](../mockup-hi-fi/section-b/w04-4-web-petunjuk-daily-quest.png)

- **Fungsi:** menjelaskan Daily Quest tepat setelah pengguna merasakan tugas pertamanya selesai.
- **Fokus:** kotak putih dengan panah ke kartu karakter yang disorot, karena angka Daily Quest ada di kartu itu.
- **Isi:** satu kalimat penjelasan, tiga langkah menuju hadiah (satu sudah selesai), bonus 30 XP dan Api semangat, serta tombol Mengerti.
- **Alur:** baca, lalu ketuk Mengerti. Mengetuk bagian redup juga menutupnya.
- **Koneksi:** Mengerti ke 04-1. Di aplikasi, petunjuk ini muncul sendiri. Di prototype, pilih layar ini lalu tekan Present.
- **Kondisi khusus:** hanya muncul sekali per akun, setelah satu tugas selesai untuk pertama kali. Karena itu, latarnya menunjukkan pengguna baru: level 1, 25 / 50 XP, dan Daily Quest 1/3.

### 04-5 sampai 04-11: tambahan di mockup

Tidak ada di wireframe Figma. Ditambahkan di mockup atas permintaan Ryal, 25 Desember 2026, khusus HP. Aturan lengkapnya ada di [tema-ui.md](../docs/rancangan-aplikasi/tema-ui.md), bagian "Gerakan di Hari Ini".

| Gambar | Yang diperlihatkan |
| --- | --- |
| 04-5 [terang](../mockup-hi-fi/section-b/04-5-sub-tugas-terbuka.png), [gelap](../mockup-hi-fi/section-b/gelap/04-5-sub-tugas-terbuka-gelap.png), [web](../mockup-hi-fi/section-b/w04-5-web-sub-tugas-terbuka.png) | Sub-tugas dibuka lewat tombol dropdown |
| 04-6 [terang](../mockup-hi-fi/section-b/04-6-geser-hapus.png), [gelap](../mockup-hi-fi/section-b/gelap/04-6-geser-hapus-gelap.png), [animasi](../mockup-hi-fi/section-b/04-6-geser-hapus-animasi.gif), [web](../mockup-hi-fi/section-b/w04-6-web-hapus-tugas.png) | Kartu digeser ke kiri untuk menghapus |
| 04-6-2 [terang](../mockup-hi-fi/section-b/04-6-2-tugas-dihapus.png), [gelap](../mockup-hi-fi/section-b/gelap/04-6-2-tugas-dihapus-gelap.png), [web](../mockup-hi-fi/section-b/w04-6-2-web-tugas-dihapus.png) | Pesan "Tugas dihapus" dengan tombol Urungkan |
| 04-7 [terang](../mockup-hi-fi/section-b/04-7-petunjuk-geser-hapus.png), [gelap](../mockup-hi-fi/section-b/gelap/04-7-petunjuk-geser-hapus-gelap.png) | Petunjuk pertama kali untuk menggeser |
| 04-8 [terang](../mockup-hi-fi/section-b/04-8-daftar-panjang-atas.png), [gelap](../mockup-hi-fi/section-b/gelap/04-8-daftar-panjang-atas-gelap.png), [tengah](../mockup-hi-fi/section-b/04-8-2-daftar-panjang-tengah.png), [bawah](../mockup-hi-fi/section-b/04-8-3-daftar-panjang-bawah.png), [animasi](../mockup-hi-fi/section-b/04-8-daftar-panjang-animasi.gif), [web](../mockup-hi-fi/section-b/w04-8-web-daftar-panjang.png) | Daftar panjang yang digulir, dengan header yang mengecil |
| 04-9 [terang](../mockup-hi-fi/section-b/04-9-bagian-diciutkan.png), [gelap](../mockup-hi-fi/section-b/gelap/04-9-bagian-diciutkan-gelap.png), [animasi](../mockup-hi-fi/section-b/04-9-bagian-diciutkan-animasi.gif), [web](../mockup-hi-fi/section-b/w04-9-web-bagian-diciutkan.png) | Bagian yang diciutkan |
| 04-10 [terang](../mockup-hi-fi/section-b/04-10-selesai-terbuka.png), [gelap](../mockup-hi-fi/section-b/gelap/04-10-selesai-terbuka-gelap.png), [web](../mockup-hi-fi/section-b/w04-10-web-selesai-terbuka.png) | Bagian Selesai saat dibuka |
| 04-11 [animasi](../mockup-hi-fi/section-b/04-11-tugas-selesai-animasi.gif) | Tugas tercoret lalu pindah ke Selesai |
| 04-12 [terang](../mockup-hi-fi/section-b/04-12-ajakan-minggu.png), [gelap](../mockup-hi-fi/section-b/gelap/04-12-ajakan-minggu-gelap.png), [web](../mockup-hi-fi/section-b/w04-12-web-ajakan-minggu.png) | Notifikasi mengambang hari Minggu, membuka Review Minggu |
| 04-12-2 [terang](../mockup-hi-fi/section-b/04-12-2-ajakan-minggu-digeser.png), [gelap](../mockup-hi-fi/section-b/gelap/04-12-2-ajakan-minggu-digeser-gelap.png) | Notifikasi yang sama saat digeser untuk ditutup |
| 04-13 [terang](../mockup-hi-fi/section-b/04-13-bonus-daily-quest.png), [gelap](../mockup-hi-fi/section-b/gelap/04-13-bonus-daily-quest-gelap.png), [web](../mockup-hi-fi/section-b/w04-13-web-bonus-daily-quest.png) | Kotak bonus Daily Quest, hilang sendiri setelah 3 detik |
| 04-12-en [terang](../mockup-hi-fi/section-b/04-12-en-sunday-invite.png), [gelap](../mockup-hi-fi/section-b/gelap/04-12-en-sunday-invite-gelap.png) | Contoh bahasa Inggris: "Your weekly review is ready!", "See how you did this week.", tombol "Review" |
| 05-0 [terang](../mockup-hi-fi/section-b/05-0-ajakan-senin.png), [gelap](../mockup-hi-fi/section-b/gelap/05-0-ajakan-senin-gelap.png), [web](../mockup-hi-fi/section-b/w05-0-web-ajakan-senin.png) | Halaman pembuka hari Senin, saat minggu lalu belum di-review. Membuka Review Minggu |
| 05-0-2 [terang](../mockup-hi-fi/section-b/05-0-2-ajakan-senin-tanpa-review.png), [gelap](../mockup-hi-fi/section-b/gelap/05-0-2-ajakan-senin-tanpa-review-gelap.png), [web](../mockup-hi-fi/section-b/w05-0-2-web-ajakan-senin-tanpa-review.png) | Halaman pembuka hari Senin, saat tidak ada yang perlu di-review. Membuka Rencanakan Minggu |
| 05-0-3 [terang](../mockup-hi-fi/section-b/05-0-3-info-review-minggu.png), [gelap](../mockup-hi-fi/section-b/gelap/05-0-3-info-review-minggu-gelap.png), [web](../mockup-hi-fi/section-b/w05-0-3-web-info-review-minggu.png) | Baris info hari Minggu di langkah pertama Rencanakan Hari Ini. Membuka Review Minggu |

### 05-1 Rencanakan Hari Ini: bereskan kemarin

Mockup: [terang](../mockup-hi-fi/section-b/05-1-bereskan-kemarin.png), [gelap](../mockup-hi-fi/section-b/gelap/05-1-bereskan-kemarin-gelap.png), [web](../mockup-hi-fi/section-b/w05-1-web-bereskan-kemarin.png)

- **Fungsi:** memastikan tugas kemarin tidak tercecer.
- **Fokus:** tiga pilihan di setiap tugas: Hari ini, Pindah hari, atau Hapus.
- **Isi:** tugas kemarin yang belum selesai, dan Ikrar kemarin yang belum diisi, dengan tombol + di atas tombol -.
- **Alur:** beri satu keputusan untuk tiap tugas, isi habit, lalu Lanjut.
- **Koneksi:** terbuka sendiri saat aplikasi pertama dibuka hari itu. Lanjut ke 05-2, Lewati ke 04-1.
- **Kondisi khusus:** langkah ini tidak muncul jika tidak ada sisa kemarin.

### 05-2 Rencanakan Hari Ini: pilih tugas

Mockup: [terang](../mockup-hi-fi/section-b/05-2-pilih-tugas.png), [gelap](../mockup-hi-fi/section-b/gelap/05-2-pilih-tugas-gelap.png), [web](../mockup-hi-fi/section-b/w05-2-web-pilih-tugas.png)

- **Fungsi:** memilih tugas hari ini dari rencana minggu, bukan mengarang dari nol.
- **Fokus:** kotak centang pada daftar "Dari rencana minggu ini".
- **Isi:** tugas dari rencana minggu, tugas yang tenggatnya dekat, tombol Tambah tugas baru, dan jumlah tugas terpilih.
- **Alur:** centang secukupnya. Jumlah di bawah membantu pengguna sadar kalau terlalu banyak.
- **Koneksi:** Tambah tugas baru ke 21, Kembali ke 05-1, Lanjut ke 05-3, Lewati ke 04-1.
- **Kondisi khusus:** jika minggu ini belum direncanakan, bagian atas berisi tautan "Rencanakan minggu dulu" ke 9. Kondisi ini belum digambar.

### 05-3 Rencanakan Hari Ini: pilih fokus

Mockup: [terang](../mockup-hi-fi/section-b/05-3-pilih-fokus.png), [gelap](../mockup-hi-fi/section-b/gelap/05-3-pilih-fokus-gelap.png), [web](../mockup-hi-fi/section-b/w05-3-web-pilih-fokus.png)

- **Fungsi:** memilih maksimal 3 tugas terpenting.
- **Fokus:** nomor 1, 2, 3 yang muncul sesuai urutan ketukan.
- **Isi:** semua tugas hari ini, dan pengingat habit hari ini.
- **Alur:** ketuk tugas untuk memberi nomor, ketuk lagi untuk membatalkan, lalu Mulai hari ini.
- **Koneksi:** Mulai hari ini ke 04-1, Kembali ke 05-2.
- **Kondisi khusus:** jika sudah 3, tugas lain tidak bisa dipilih sampai salah satunya dibatalkan. Boleh memilih kurang dari 3.

### 21 Tambah Cepat

Mockup: [terang](../mockup-hi-fi/section-b/21-tambah-cepat.png), [gelap](../mockup-hi-fi/section-b/gelap/21-tambah-cepat-gelap.png), [web](../mockup-hi-fi/section-b/w21-web-tambah-cepat.png), [setelah ditambahkan](../mockup-hi-fi/section-b/21-2-tugas-ditambahkan.png), [web setelah ditambahkan](../mockup-hi-fi/section-b/w21-2-web-tugas-ditambahkan.png)

- **Fungsi:** mencatat tugas dalam beberapa detik sebelum lupa.
- **Fokus:** isian judul. Keyboard langsung terbuka.
- **Isi:** isian judul, tombol simpan, dan pilihan hari, tenggat, kategori, kesulitan, serta questline. Di mockup ada juga prioritas.
- **Alur:** ketik judul, tekan simpan. Kotak tetap terbuka untuk tugas berikutnya.
- **Koneksi:** dibuka dari tombol + di semua tab, kecuali Habit. Ketuk bagian redup untuk menutup dan kembali ke layar sebelumnya.
- **Kondisi khusus:** hanya judul yang wajib. Tombol simpan tidak aktif selama judul kosong. "Hari ini" terpilih otomatis jika dibuka dari Hari Ini. Tenggat awalnya kosong, dan berbeda dari hari dikerjakan.

### 22 Detail Tugas

Mockup: [terang](../mockup-hi-fi/section-b/22-detail-tugas.png), [gelap](../mockup-hi-fi/section-b/gelap/22-detail-tugas-gelap.png), [web](../mockup-hi-fi/section-b/w22-web-detail-tugas.png)

- **Fungsi:** melengkapi tugas dan memecahnya menjadi langkah kecil.
- **Fokus:** judul dan daftar sub-tugas.
- **Isi:** judul, sub-tugas dengan batang kemajuan, lalu hari dikerjakan, tenggat, prioritas, kesulitan, kategori, questline, dan catatan.
- **Alur:** centang sub-tugas satu per satu, geser untuk mengubah urutan, ketuk rincian untuk mengubahnya. XP diberikan saat tugas utamanya ditandai selesai.
- **Di mockup:** tombol besar di bawah adalah Simpan, yang menutup lembar. Setelah tugas ditandai selesai, tombolnya menjadi Selesai berwarna putih ([gambar](../mockup-hi-fi/section-b/22-2-detail-tugas-selesai.png), [web](../mockup-hi-fi/section-b/w22-2-web-detail-tugas-selesai.png)). Perubahan sudah tersimpan otomatis. Tugas diselesaikan lewat lingkaran di kiri judul.
- **Koneksi:** dibuka dari tugas mana pun. Questline ke 13, Kategori ke 19, Simpan ke 04-1, tanda silang kembali ke layar sebelumnya.
- **Kondisi khusus:** jika semua sub-tugas selesai, aplikasi menawarkan untuk menandai tugasnya selesai. Setelah menghapus tugas, ada pilihan Urungkan beberapa detik.

### Catatan section B

- Angka XP mengikuti [fitur.md](../docs/rancangan-aplikasi/fitur.md): level 1 ke 2 butuh 50 XP, dan level 4 ke 5 butuh 400 XP.
- Tombol menuju layar di section lain tersambung setelah semua section dijalankan.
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

Mockup: [terang](../mockup-hi-fi/section-c/08-minggu.png), [gelap](../mockup-hi-fi/section-c/gelap/08-minggu-gelap.png), [web](../mockup-hi-fi/section-c/w08-web-minggu.png)

**Di mockup:** bulan diganti rentang tanggal di header. Paket Persiapan pindah ke ikon daftar di kiri atas, dan kanan atas berisi ikon cari (ke 07). Tombol Review Minggu ditulis "Review".

- **Fungsi:** menjawab "bagaimana mingguku?" dan menjadi pintu ke perencanaan serta review.
- **Fokus:** deretan hari dan tanggal. Tanggal hari ini berada dalam lingkaran.
- **Isi:**
  - Tombol Paket Persiapan di kanan atas, untuk paket beberapa hari seperti Minggu Ujian.
  - Pilihan `Minggu | Questline`.
  - Bulan, dan deretan hari Senin sampai Minggu dengan tanggalnya.
  - Fokus minggu ini beserta kemajuannya.
  - Tombol Rencanakan Minggu dan Review Minggu.
  - Tujuh hari dengan ringkasan tugas. Hari yang sudah lewat dibuat redup.
  - Belum dijadwalkan: tugas yang belum punya hari.
- **Alur:** lihat kondisi minggu, lalu buka hari ini atau mulai merencanakan. Geser deretan tanggal ke kiri untuk minggu berikutnya, atau ke kanan untuk minggu sebelumnya. Bulan, fokus, dan daftar hari di bawahnya ikut berganti.
- **Koneksi:** geser tanggal ke 08-2, Rencanakan Minggu ke 09-1, Review Minggu ke 10-1, hari ini ke 04-1, Questline ke 11, Paket Persiapan ke 6, tugas ke 22, tombol + ke 21.
- **Kondisi khusus:** tombol hitam (yang ditonjolkan) menyesuaikan waktu. Mulai Sabtu, yang hitam adalah Review Minggu. Untuk minggu yang belum direncanakan, lihat 08-2. Tab Weekly mengingat pilihan terakhir: jika terakhir membuka Questline, tab ini langsung menampilkan layar 11. Ini memudahkan pengguna membuka daftar tugas saat musim ujian.

### 08-2 Minggu: digeser ke minggu depan

Mockup: [terang](../mockup-hi-fi/section-c/08-2-minggu-depan.png), [gelap](../mockup-hi-fi/section-c/gelap/08-2-minggu-depan-gelap.png), [web](../mockup-hi-fi/section-c/w08-2-web-minggu-depan.png)

- **Fungsi:** menunjukkan tampilan setelah deretan tanggal digeser satu minggu.
- **Fokus:** tanggal 28 sampai 3, dan ajakan memilih fokus.
- **Isi:** susunannya sama dengan 08. Tidak ada tanggal yang dilingkari karena hari ini tidak berada di minggu tersebut.
- **Alur:** lihat minggu depan, lalu mulai merencanakan atau kembali.
- **Koneksi:** geser ke kanan atau ketuk "Ke minggu ini" untuk kembali ke 08. Rencanakan Minggu ke 09-1.
- **Kondisi khusus:** Review Minggu tidak tampil untuk minggu yang belum dijalani. Jika minggu melewati pergantian bulan, kedua bulan ditulis.

### 09-1 Rencanakan Minggu: sisa minggu lalu

Mockup: [terang](../mockup-hi-fi/section-c/09-1-sisa-minggu-lalu.png), [gelap](../mockup-hi-fi/section-c/gelap/09-1-sisa-minggu-lalu-gelap.png), [web](../mockup-hi-fi/section-c/w09-1-web-sisa-minggu-lalu.png)

- **Fungsi:** memulai minggu tanpa membawa tugas yang terlupakan.
- **Fokus:** tiga pilihan di setiap tugas: Minggu ini, Simpan dulu, atau Hapus.
- **Isi:** daftar tugas minggu lalu yang belum selesai, dengan keterangan jika sudah sering dipindah.
- **Alur:** beri satu keputusan untuk tiap tugas, lalu Lanjut.
- **Koneksi:** Lanjut ke 09-2, Lewati ke 08.
- **Kondisi khusus:** langkah ini dilewati jika Review Minggu sudah selesai atau tidak ada sisa. "Simpan dulu" memindahkan tugas ke Belum dijadwalkan.

### 09-2 Rencanakan Minggu: pilih fokus

Mockup: [terang](../mockup-hi-fi/section-c/09-2-pilih-fokus.png), [gelap](../mockup-hi-fi/section-c/gelap/09-2-pilih-fokus-gelap.png), [web](../mockup-hi-fi/section-c/w09-2-web-pilih-fokus.png)

- **Fungsi:** menentukan hal yang harus beres minggu ini.
- **Fokus:** nomor 1, 2, 3 pada pilihan. Caranya sama dengan memilih fokus harian (05-3), supaya pengguna tidak perlu belajar lagi.
- **Isi:** questline yang sedang berjalan, tugas yang bisa dipilih, dan tombol Tulis tugas baru.
- **Alur:** pilih 1 sampai 3, lalu Lanjut.
- **Koneksi:** Tulis tugas baru ke 21, Kembali ke 09-1, Lanjut ke 09-3.
- **Kondisi khusus:** jika belum punya questline, kelompok Questline tidak tampil.

### 09-3 Rencanakan Minggu: sebar ke hari

Mockup: [terang](../mockup-hi-fi/section-c/09-3-sebar-ke-hari.png), [gelap](../mockup-hi-fi/section-c/gelap/09-3-sebar-ke-hari-gelap.png), [web](../mockup-hi-fi/section-c/w09-3-web-sebar-ke-hari.png)

- **Fungsi:** memberi hari untuk setiap tugas.
- **Fokus:** tugas yang sedang dipilih (hitam) dan tempat menaruhnya (garis putus-putus).
- **Isi:** tugas yang belum dijadwalkan, dan tujuh hari dengan tugasnya masing-masing. Angka di kanan menunjukkan jumlah tugas agar satu hari tidak terlalu penuh.
- **Alur:** ketuk tugas, ketuk harinya, ulangi, lalu Simpan rencana.
- **Koneksi:** Simpan rencana ke 08, Kembali ke 09-2.
- **Kondisi khusus:** yang diubah adalah hari dikerjakan. Tenggat tidak ikut berubah. Tugas boleh dibiarkan tanpa hari.

### 10-1 Review Minggu: yang selesai

Mockup: [terang](../mockup-hi-fi/section-c/10-1-yang-selesai.png), [gelap](../mockup-hi-fi/section-c/gelap/10-1-yang-selesai-gelap.png), [web](../mockup-hi-fi/section-c/w10-1-web-yang-selesai.png)

Mockup hari Minggu, dengan info "tetap dihitung": [terang](../mockup-hi-fi/section-c/10-1-2-yang-selesai-hari-minggu.png), [gelap](../mockup-hi-fi/section-c/gelap/10-1-2-yang-selesai-hari-minggu-gelap.png), [web](../mockup-hi-fi/section-c/w10-1-2-web-yang-selesai-hari-minggu.png)

- **Fungsi:** menunjukkan hasil kerja seminggu, supaya pengguna merasa ada kemajuan.
- **Fokus:** tiga angka besar: tugas selesai, XP, dan Daily Quest.
- **Isi:** tiga angka, fokus yang beres, dan tugas lain yang selesai.
- **Alur:** baca sebentar, lalu Lanjut.
- **Koneksi:** Lanjut ke 10-2, Lewati ke 08.
- **Kondisi khusus:** jika tidak ada yang selesai, kalimatnya menyemangati, bukan menghakimi.

### 10-2 Review Minggu: yang tertunda

Mockup: [terang](../mockup-hi-fi/section-c/10-2-yang-tertunda.png), [gelap](../mockup-hi-fi/section-c/gelap/10-2-yang-tertunda-gelap.png), [web](../mockup-hi-fi/section-c/w10-2-web-yang-tertunda.png)

- **Fungsi:** memutuskan nasib tugas yang belum selesai.
- **Fokus:** tiga pilihan di setiap tugas: Minggu depan, Simpan dulu, atau Hapus.
- **Isi:** kartu tugas yang sama bentuknya dengan 05-1 dan 09-1.
- **Alur:** beri satu keputusan untuk tiap tugas, lalu Lanjut.
- **Koneksi:** Lanjut ke 10-3, Kembali ke 10-1.
- **Kondisi khusus:** langkah ini dilewati jika semua tugas selesai.

### 10-3 Review Minggu: rekap habit

Mockup: [terang](../mockup-hi-fi/section-c/10-3-rekap-habit.png), [gelap](../mockup-hi-fi/section-c/gelap/10-3-rekap-habit-gelap.png), [web](../mockup-hi-fi/section-c/w10-3-web-rekap-habit.png)

- **Fungsi:** melihat kebiasaan seminggu dan menutup review.
- **Fokus:** hasil tiap habit, lalu bonus XP.
- **Isi:** rekap menurut tiga tipe habit berupa angka tanpa grafik, dan kartu bonus.
- **Alur:** baca rekap, lalu lanjut merencanakan minggu depan atau selesai.
- **Koneksi:** Rencanakan minggu depan ke 09-2, Selesai ke 08.
- **Kondisi khusus:** jika belum punya habit, bagian rekap diganti ajakan singkat membuat habit.

### Catatan section C

- Di 10-1, 14 tugas selesai menghasilkan paling banyak 4 Daily Quest, karena satu Daily Quest butuh 3 tugas dalam sehari.
- Tarik ke bawah untuk refresh juga berlaku di 08. Contoh gambarnya ada di 04-3.
- Deretan tanggal di 08 mengikuti usulan Ryal. Di mockup, tanggal hari ini berada di dalam segi delapan berwarna aksen.
- Bonus 50 XP di 10-3 sudah diputuskan. Lihat [fitur.md](../docs/rancangan-aplikasi/fitur.md).
- Contoh isinya memakai tanggal berbeda: 08 pada Rabu 23 Desember, 10 pada akhir minggu itu, dan 09 untuk minggu berikutnya.
- Tombol menuju layar di section lain tersambung setelah semua section dijalankan.

---

## Section D: Questline

11 gambar untuk 3 layar. Layar awal: 11. Pratinjau: [section-d-pratinjau.png](section-d-pratinjau.png).

Questline punya dua bentuk:

| Bentuk | Cocok untuk | Contoh di gambar |
| --- | --- | --- |
| Bertahap | Pekerjaan yang harus berurutan | Skripsi: Bab 1, lalu Bab 2, dan seterusnya |
| Daftar | Kumpulan tugas tanpa urutan | UAS Semester 5: tugas dikelompokkan per mata kuliah |

### Gambaran alur

```
08 Minggu <-> 11 Questline -> 12-1 Tujuan dan bentuk
                                 |
              Bertahap <---------+---------> Daftar
                  |                             |
             12-2 Tenggat                 (12-2 Tenggat)
             12-3 Milestone               12-3b Kelompok
             12-4 Tugas kecil             12-4b Tugas dan tenggat
                  |                             |
             13 Detail Questline          13-2 Detail Questline
                  |                             |
             Kirim ke minggu ini          13-3 Popup hapus kelompok
                  |
             08 Minggu
```

Langkah 12-2 sama untuk kedua bentuk, jadi hanya digambar sekali. Di prototype, mengetuk kartu Daftar di 12-1 langsung menuju 12-3b.

### 11 Questline

Mockup: [terang](../mockup-hi-fi/section-d/11-questline.png), [gelap](../mockup-hi-fi/section-d/gelap/11-questline-gelap.png), [web](../mockup-hi-fi/section-d/w11-web-questline.png)

**Di mockup:** tombol Buat Questline ada di bawah daftar, bukan di kanan atas.

- **Fungsi:** melihat semua pekerjaan besar dan kemajuannya.
- **Fokus:** batang kemajuan, dan baris abu-abu di bawah kartu yang menunjukkan apa yang perlu diperhatikan.
- **Isi:**
  - Tombol Buat Questline di kanan atas, di tempat yang sama dengan Paket Persiapan di layar 08.
  - Pilihan `Minggu | Questline`.
  - Kartu tiap questline: nama, bentuk, kategori, tenggat, dan batang kemajuan. Bentuk Bertahap menampilkan langkah berikutnya, sedangkan bentuk Daftar menampilkan tenggat terdekat.
  - Questline selesai, dilipat di bawah.
- **Alur:** lihat kemajuan, lalu buka satu questline atau buat yang baru.
- **Koneksi:** kartu Skripsi dan Laporan akhir tahun ke 13, kartu UAS Semester 5 ke 13-2, Buat Questline ke 12-1, Minggu ke 08, tombol + ke 21.
- **Kondisi khusus:** saat belum ada questline, tampil contoh singkat dan tombol Buat Questline. Kartu diurutkan dari tenggat terdekat, dan yang tanpa tenggat di bawah.

### 11-2 Petunjuk: Questline

Mockup: [terang](../mockup-hi-fi/section-d/11-2-petunjuk-questline.png), [gelap](../mockup-hi-fi/section-d/gelap/11-2-petunjuk-questline-gelap.png), [web](../mockup-hi-fi/section-d/w11-2-web-petunjuk-questline.png)

- **Fungsi:** menjelaskan apa itu questline dan dua bentuknya, sebelum pengguna membuat yang pertama.
- **Fokus:** kotak putih dengan panah ke pilihan Questline yang disorot.
- **Isi:** satu kalimat penjelasan, dua kartu kecil bergambar (Bertahap dan Daftar), dan tombol Mengerti. Gambarnya sama dengan kartu pilihan di 12-1, supaya langsung dikenali nanti.
- **Alur:** baca, lalu ketuk Mengerti. Mengetuk bagian redup juga menutupnya.
- **Koneksi:** Mengerti ke 11. Di aplikasi, petunjuk ini muncul sendiri. Di prototype, pilih layar ini lalu tekan Present.
- **Kondisi khusus:** hanya muncul sekali per akun, saat subtab Questline pertama kali dibuka. Karena itu, latarnya menunjukkan daftar yang masih kosong.

### 12-1 Buat Questline: tujuan

Mockup: [terang](../mockup-hi-fi/section-d/12-1-tujuan.png), [gelap](../mockup-hi-fi/section-d/gelap/12-1-tujuan-gelap.png), [web](../mockup-hi-fi/section-d/w12-1-web-tujuan.png)

- **Fungsi:** menetapkan hasil akhir dan memilih bentuk sebelum memikirkan caranya.
- **Fokus:** pertanyaan "Apa hasil akhirnya?"
- **Isi:** nama questline, hasil akhir, kategori, dua kartu bentuk dengan gambar kecil, dan satu contoh hasil akhir untuk yang bingung.
- **Alur:** isi nama dan hasil akhir, pilih kategori dan bentuk, lalu Lanjut.
- **Koneksi:** Lanjut ke 12-2, kartu Daftar ke 12-3b (khusus prototype), Batal ke 11.
- **Kondisi khusus:** nama wajib diisi. Hasil akhir boleh kosong. Jika sudah ada isian, Batal bertanya dulu sebelum membuangnya.

### 12-2 Buat Questline: tenggat

Mockup: [terang](../mockup-hi-fi/section-d/12-2-tenggat.png), [gelap](../mockup-hi-fi/section-d/gelap/12-2-tenggat-gelap.png), [web](../mockup-hi-fi/section-d/w12-2-web-tenggat.png)

- **Fungsi:** memberi batas waktu pada questline.
- **Fokus:** kalender, dengan tanggal terpilih di dalam lingkaran hitam.
- **Isi:** pilihan Tanpa tenggat atau Pilih tanggal, kalender, dan sisa waktu dalam minggu.
- **Alur:** pilih tanggal atau Tanpa tenggat, lalu Lanjut.
- **Koneksi:** Lanjut ke 12-3, Kembali ke 12-1, Batal ke 11.
- **Kondisi khusus:** jika Tanpa tenggat dipilih, kalender disembunyikan. Tanggal yang sudah lewat tidak bisa dipilih.

### 12-3 Buat Questline: milestone

Mockup: [terang](../mockup-hi-fi/section-d/12-3-milestone.png), [gelap](../mockup-hi-fi/section-d/gelap/12-3-milestone-gelap.png), [web](../mockup-hi-fi/section-d/w12-3-web-milestone.png)

- **Fungsi:** memecah questline menjadi 2 sampai 5 tahap besar.
- **Fokus:** daftar bernomor, karena urutannya menjadi urutan pengerjaan.
- **Isi:** milestone dengan tombol hapus dan pegangan geser, isian milestone baru, dan penjelasan singkat arti milestone.
- **Alur:** tulis tahap besar, geser jika urutannya salah, lalu Lanjut.
- **Koneksi:** Lanjut ke 12-4, Kembali ke 12-2, Batal ke 11.
- **Kondisi khusus:** Lanjut baru aktif setelah ada 2 milestone. Isian baru hilang setelah ada 5.

### 12-4 Buat Questline: tugas kecil

Mockup: [terang](../mockup-hi-fi/section-d/12-4-tugas-kecil.png), [gelap](../mockup-hi-fi/section-d/gelap/12-4-tugas-kecil-gelap.png), [web](../mockup-hi-fi/section-d/w12-4-web-tugas-kecil.png)

- **Fungsi:** membuat langkah pertama yang cukup kecil untuk langsung dikerjakan.
- **Fokus:** tugas untuk milestone pertama saja, supaya pengguna tidak harus merencanakan semuanya sekarang.
- **Isi:** daftar tugas dengan tingkat kesulitan (menentukan XP), isian tugas baru, dan milestone lain yang boleh diisi nanti.
- **Alur:** tulis tugas, ketuk kesulitan untuk mengubahnya, lalu Buat questline.
- **Koneksi:** Buat questline ke 13, Kembali ke 12-3, Batal ke 11.
- **Kondisi khusus:** tugas baru otomatis berkesulitan Mudah. Tugas belum punya hari sampai dikirim ke minggu ini.

### 12-3b Buat Questline: kelompok (bentuk Daftar)

Mockup: [terang](../mockup-hi-fi/section-d/12-3b-kelompok.png), [gelap](../mockup-hi-fi/section-d/gelap/12-3b-kelompok-gelap.png), [web](../mockup-hi-fi/section-d/w12-3b-web-kelompok.png)

- **Fungsi:** membuat kelompok untuk menata tugas, misalnya nama mata kuliah.
- **Fokus:** daftar kelompok dengan ikon folder, bukan nomor, karena tidak ada urutan pengerjaan.
- **Isi:** kelompok dengan tombol hapus dan pegangan geser, isian kelompok baru, dan contoh kelompok.
- **Alur:** tulis nama kelompok, lalu Lanjut.
- **Koneksi:** Lanjut ke 12-4b, Kembali ke 12-1, Batal ke 11.
- **Kondisi khusus:** pegangan geser hanya mengatur urutan tampil. Lanjut baru aktif setelah ada 1 kelompok.

### 12-4b Buat Questline: tugas dan tenggat (bentuk Daftar)

Mockup: [terang](../mockup-hi-fi/section-d/12-4b-tugas-dan-tenggat.png), [gelap](../mockup-hi-fi/section-d/gelap/12-4b-tugas-dan-tenggat-gelap.png), [web](../mockup-hi-fi/section-d/w12-4b-web-tugas-dan-tenggat.png)

- **Fungsi:** mencatat tugas beserta tenggatnya, seperti daftar tugas di grup WhatsApp.
- **Fokus:** tugas di kelompok pertama, dengan tenggat di sebelah namanya.
- **Isi:** daftar tugas, tombol tenggat, isian tugas baru, dan kelompok lain beserta jumlah tugasnya.
- **Alur:** tulis tugas, ketuk Tenggat untuk memilih tanggal, buka kelompok lain, lalu Buat questline.
- **Koneksi:** Buat questline ke 13-2, Kembali ke 12-3b, Batal ke 11.
- **Kondisi khusus:** tenggat boleh kosong. Tugas baru otomatis berkesulitan Mudah dan mengikuti kategori questline. Kesulitan bisa diubah di Detail Tugas.

### 13 Detail Questline

Mockup: [terang](../mockup-hi-fi/section-d/13-detail-bertahap.png), [gelap](../mockup-hi-fi/section-d/gelap/13-detail-bertahap-gelap.png), [web](../mockup-hi-fi/section-d/w13-web-questline-bertahap.png)

**Di mockup:** Kirim ke minggu ini berada di dalam panel Langkah berikutnya.

- **Fungsi:** menjalankan questline, dari melihat kemajuan sampai mengerjakan langkah berikutnya.
- **Fokus:** kartu "Langkah berikutnya", yaitu tugas pertama yang belum selesai.
- **Isi:**
  - Nama, kategori, tenggat, dan hasil akhir.
  - Batang kemajuan: tugas selesai dibagi semua tugas.
  - Langkah berikutnya, bisa langsung dicentang.
  - Tombol Kirim ke minggu ini.
  - Milestone yang bisa dibuka-tutup beserta tugasnya, tombol tambah tugas, dan tombol tambah milestone.
  - Menu tiga titik: ubah, tandai selesai, hapus.
- **Alur:** kerjakan langkah berikutnya, atau kirim tugas ke minggu ini supaya muncul di Weekly dan Hari Ini.
- **Koneksi:** tugas ke 22, Kirim ke minggu ini ke 08, Tambah tugas ke 21, panah kembali ke 11. Label Skripsi di 04-1 dan baris Questline di 22 juga menuju ke sini.
- **Kondisi khusus:** jika satu milestone selesai, aplikasi mengajak mengisi tugas milestone berikutnya. Jika semua tugas selesai, aplikasi bertanya apakah questline sudah selesai.

### 13-2 Detail Questline: bentuk Daftar

Mockup: [terang](../mockup-hi-fi/section-d/13-2-detail-daftar.png), [gelap](../mockup-hi-fi/section-d/gelap/13-2-detail-daftar-gelap.png), [web](../mockup-hi-fi/section-d/w13-2-web-questline-daftar.png)

**Di mockup:** kemajuan tampil sebagai tulisan, garis, dan persen, bukan angka besar.

- **Fungsi:** melihat semua tugas, yang selesai dan yang belum, dalam satu layar.
- **Fokus:** angka besar "6 dari 9" di kartu hitam.
- **Isi:**
  - Kartu kemajuan: nama, kategori, tenggat, jumlah selesai, dan batangnya.
  - Satu kartu per kelompok: jumlah selesai, tombol tambah tugas, dan menu tiga titik.
  - Tugas dengan tenggatnya. Yang selesai tetap terlihat dan tercoret.
  - Tombol Tambah kelompok.
- **Alur:** centang tugas, atau screenshot layarnya untuk dibagikan ke grup WhatsApp.
- **Koneksi:** tugas ke 22, tombol + di kartu ke 21, tiga titik di Basis Data ke 13-3, panah kembali ke 11.
- **Kondisi khusus:** tidak ada Langkah berikutnya dan Kirim ke minggu ini, karena bentuk ini tidak punya milestone yang sedang berjalan. Hari mengerjakan dipilih di Detail Tugas atau Rencanakan Minggu.

### 13-3 Popup hapus kelompok

Mockup: [terang](../mockup-hi-fi/section-d/13-3-hapus-kelompok.png), [gelap](../mockup-hi-fi/section-d/gelap/13-3-hapus-kelompok-gelap.png), [web](../mockup-hi-fi/section-d/w13-3-web-hapus-kelompok.png)

- **Fungsi:** mencegah tugas terhapus tanpa sengaja.
- **Fokus:** jumlah tugas yang ikut terhapus.
- **Isi:** pertanyaan, penjelasan bahwa XP dan level tetap, tombol Batal, dan tombol Hapus.
- **Alur:** baca jumlahnya, lalu pilih Batal atau Hapus.
- **Koneksi:** semua tombol kembali ke 13-2.
- **Kondisi khusus:** popup yang sama dipakai untuk menghapus questline, milestone, dan kelompok. Nama dan jumlah tugasnya menyesuaikan.

### Catatan section D

- **Disetujui Ryal:** Kirim ke minggu ini hanya mengirim tugas yang belum punya hari dari milestone yang sedang berjalan. Tugasnya masuk ke Belum dijadwalkan di layar 08, lalu harinya dipilih di sana. Jumlahnya tertulis di tombol.
- Isian Hasil akhir di 12-1 terpisah dari nama, supaya tujuannya tetap terlihat di 13.
- Layar 13 menunjukkan questline Skripsi setelah berjalan beberapa waktu, bukan sesaat setelah dibuat. Pada questline baru, kemajuannya 0%.
- Tiga titik di 13-2 aslinya membuka menu kecil berisi ubah nama dan hapus. Di prototype, menu itu dilewati dan langsung menuju popup 13-3.
- Tarik ke bawah untuk refresh berlaku di 11, 13, dan 13-2. Contoh gambarnya ada di section B.

---

## Section E: Habit dan Karakter

5 gambar untuk 3 layar. Layar awal: 14. Pratinjau: [section-e-pratinjau.png](section-e-pratinjau.png).

### Gambaran alur

```
14 Habit -> 15 Tambah Habit -> kembali ke 14
   |
   '- ketuk satu habit -> 16 Detail Habit (section F)

17 Karakter -> 04-1 Hari Ini (lewat Daily Quest)
   |- 18 Pilih Class (section F)
   |- 19 Kategori (section F)
   |- 17-2 Tampilan
   |- 17-3 Tentang Aplikasi (hanya ada di mockup)
   |- 14-2 Petunjuk (di aplikasi muncul sendiri)
   '- 20 Akun dan Sinkronisasi (section F)
```

### 14 Habit

Mockup: [terang](../mockup-hi-fi/section-e/14-habit.png), [gelap](../mockup-hi-fi/section-e/gelap/14-habit-gelap.png), [web](../mockup-hi-fi/section-e/w14-web-habit.png)

**Di mockup:** tombol tambah habit ada di tengah menu bawah.

- **Fungsi:** mencatat habit hari ini dan melihat apakah kebiasaan sedang terjaga.
- **Fokus:** kartu ringkasan "Hari ini 1 dari 4 habit", lalu angka streak besar di setiap kartu.
- **Isi:**
  - Kartu ringkasan: lingkaran progres hari ini dan streak terpanjang.
  - Deretan Senin sampai Minggu seperti layar 08. Centang kecil berarti semua habit hari itu tercapai.
  - Tiga kelompok habit: Latihan (+), Ikrar (- dan +), dan Godaan (-), masing-masing dengan petunjuk singkat.
  - Kartu tiap habit: ikon pilihan pengguna, nama, tanda tujuh hari terakhir, rekor, angka streak dengan lambang api, dan tombolnya. Pada Ikrar, tombol + berada di atas tombol -.
- **Tanda tujuh hari:** hitam berarti tercapai, kosong berarti tidak atau belum diisi, dan - berarti tombol - ditekan. Paling kanan adalah hari ini.
- **Alur:** tekan tombol sesuai kejadian hari ini. Tombol yang sudah ditekan menjadi hitam. Tekan sekali lagi untuk membatalkan.
- **Koneksi:** kartu habit ke 16, tombol + di kanan bawah ke 15.
- **Kondisi khusus:**
  - Jika kemarin lupa diisi, tandanya putus-putus dan muncul "Isi kemarin" di kartunya.
  - Godaan tidak dihitung di ringkasan, karena tidak ada yang harus dikerjakan.
  - Saat belum ada habit, tampil beberapa contoh yang tinggal dipilih.

### 14-2 Petunjuk: tiga jenis habit

Mockup: [terang](../mockup-hi-fi/section-e/14-2-petunjuk-jenis-habit.png), [gelap](../mockup-hi-fi/section-e/gelap/14-2-petunjuk-jenis-habit-gelap.png), [web](../mockup-hi-fi/section-e/w14-2-web-petunjuk-jenis-habit.png)

- **Fungsi:** menjelaskan Latihan, Ikrar, dan Godaan tepat saat dibutuhkan, seperti tutorial di game.
- **Fokus:** kotak putih dengan panah ke tombol + yang disorot. Bagian lain diredupkan.
- **Isi:** satu kalimat penjelasan, tiga jenis habit beserta tombolnya, dan tombol Mengerti.
- **Alur:** baca, lalu ketuk Mengerti. Mengetuk bagian redup juga menutupnya.
- **Koneksi:** Mengerti ke 14. Di prototype, layar ini dibuka dari baris Petunjuk di 17.
- **Kondisi khusus:** hanya muncul sekali per akun, saat tab Habit pertama kali dibuka. Karena itu, latarnya menunjukkan tab Habit yang masih kosong, dengan tiga contoh habit yang tinggal dipilih.

### 15 Tambah Habit

Mockup: [terang](../mockup-hi-fi/section-e/15-tambah-habit.png), [gelap](../mockup-hi-fi/section-e/gelap/15-tambah-habit-gelap.png), [web](../mockup-hi-fi/section-e/w15-web-tambah-habit.png)

- **Fungsi:** membuat habit baru. Layar yang sama dipakai untuk mengubah habit.
- **Fokus:** pilihan tipe, karena tipe menentukan tombol dan aturan streak-nya.
- **Isi:** ikon dan nama, tiga tipe dengan satu kalimat penjelasan dan contoh tombolnya, kategori, dan jadwal.
- **Alur:** tulis nama, pilih tipe dan kategori, atur jadwal jika perlu, lalu Simpan habit.
- **Koneksi:** dibuka dari 14. Simpan habit ke 14. Tanda silang atau bagian redup untuk menutup.
- **Kondisi khusus:** jadwal hanya tampil untuk Ikrar. Nama wajib diisi. Saat mengubah habit, judulnya menjadi "Ubah Habit".

### 17 Karakter

Mockup: [terang](../mockup-hi-fi/section-e/17-karakter.png), [gelap](../mockup-hi-fi/section-e/gelap/17-karakter-gelap.png), [web](../mockup-hi-fi/section-e/w17-web-karakter.png)

**Di mockup:** bingkai level dikelilingi empat angka: Api semangat, rekor, tugas selesai, dan XP ke level 5. Ada baris Tentang Aplikasi yang membuka 17-3, dan panel Lanjutkan di web berisi alamat versi web di paling bawah. Isi yang di bawah terlihat setelah [digulir](../mockup-hi-fi/section-e/17-1-karakter-digulir.png).

- **Fungsi:** menunjukkan perkembangan pengguna, dan menjadi pintu ke pengaturan.
- **Fokus:** karakter dan batang XP, supaya terasa sudah dekat ke level berikutnya.
- **Isi:**
  - Gambar karakter, nama, level, class, dan XP.
  - Api semangat (hari beruntun menyelesaikan Daily Quest) dan rekornya.
  - Daily Quest hari ini, dengan tiga batang untuk tiga tugas.
  - Pengaturan: Pilih Class, Kategori, Tampilan, Petunjuk, serta Akun dan Sinkronisasi.
- **Alur:** lihat perkembangan, lalu kembali mengerjakan tugas atau buka pengaturan.
- **Koneksi:** Daily Quest ke 04-1, Pilih Class ke 18, Kategori ke 19, Tampilan ke 17-2, Petunjuk ke 14-2, Akun dan Sinkronisasi ke 20, tombol + ke 21.
- **Kondisi khusus:** sebelum level 5, class tertulis Novice dan Pilih Class menampilkan syaratnya. Saat offline, baris Akun menampilkan jumlah perubahan yang menunggu.

### 17-2 Tampilan: pilih tema

Mockup: [terang](../mockup-hi-fi/section-e/17-2-tampilan.png), [gelap](../mockup-hi-fi/section-e/gelap/17-2-tampilan-gelap.png), [web](../mockup-hi-fi/section-e/w17-2-web-tampilan.png)

- **Fungsi:** mengganti tema terang atau gelap.
- **Fokus:** tiga kartu bergambar HP kecil, sehingga pilihannya terlihat tanpa dibaca.
- **Isi:** Ikuti perangkat (pilihan awal), Terang, dan Gelap.
- **Alur:** ketuk salah satu. Tema langsung berubah dengan halus, tanpa tombol Simpan.
- **Koneksi:** dibuka dari baris Tampilan di 17. Tanda silang dan bagian redup kembali ke 17.
- **Kondisi khusus:** pilihan disimpan per perangkat, jadi HP dan web boleh berbeda. Rinciannya di [tema-ui.md](../docs/rancangan-aplikasi/tema-ui.md).

### Catatan section E

- Di 17, daftar menu diberi judul Pengaturan dan ditambah dua baris: Tampilan dan Petunjuk. Baris Petunjuk membuat semua petunjuk pertama kali muncul lagi.
- Aturan petunjuk pertama kali ada di [fitur.md](../docs/rancangan-aplikasi/fitur.md), bagian Petunjuk pertama kali. Petunjuk lainnya digambar di 04-4 (Daily Quest), 11-2 (Questline), dan 18-2 (Class).
- Tarik ke bawah untuk refresh juga berlaku di 14 dan 17. Contoh gambarnya ada di 04-3.
- Layar 14 direvisi atas persetujuan Ryal supaya tidak terasa datar. Tombol + di tab Habit sekarang menambah habit, bukan tugas.
- Nama tiga tipe habit dipilih Ryal: Latihan, Ikrar, dan Godaan. Penjelasan singkat tiap nama ada di layar 15.
- Isi kemarin di 14 muncul jika Rencanakan Hari Ini dilewati. Kalau sudah diisi di 05-1, tulisan ini tidak tampil.
- Nama karakter, angka XP, dan rekor hanya contoh. Di mockup, karakter ditunjukkan dengan lambang class. Ilustrasi karakter belum dibuat.
- Tombol menuju layar 16, 18, 19, dan 20 tersambung setelah section F dijalankan.
- Mockup punya satu layar tambahan tanpa wireframe, yaitu 17-3 Tentang Aplikasi: [terang](../mockup-hi-fi/section-e/17-3-tentang-aplikasi.png), [gelap](../mockup-hi-fi/section-e/gelap/17-3-tentang-aplikasi-gelap.png), [web](../mockup-hi-fi/section-e/w17-3-web-tentang-aplikasi.png).

---

## Section A: Awal

8 gambar untuk 3 layar. Layar awal: 24-1. Pratinjau: [section-a-pratinjau.png](section-a-pratinjau.png).

### Gambaran alur

```
24-1 -> 24-2 -> 24-3 -> 24-4 -> 24-5 -> 02 Daftar -> 3 Selamat Datang (section F)
                                  |        ^
                                  |        | saling terhubung
                                  |        v
                                  '--> 01 Masuk  -> 04-1 Hari Ini
```

Perkenalan (24) hanya muncul sekali di Android. Di web, isinya menjadi bagian dari halaman home, yang dijelaskan di [daftar-layar.md](../docs/rancangan-aplikasi/daftar-layar.md).

Kelima halaman perkenalan punya susunan yang sama: gambar, judul, satu kalimat, titik penanda halaman, Lewati, dan Lanjut. Lewati selalu menuju 24-5, karena pilihan Daftar atau Masuk ada di sana. Titik penanda bisa diketuk.

**Di mockup:** tombol Lanjut tidak ada lagi. Baris bawah berisi tombol kiri, lima titik penanda, dan tombol kanan, jadi "Lanjut" di penjelasan 24-1 sampai 24-4 berarti tombol kanan. Tombol kiri kembali ke halaman sebelumnya. Di 24-5, tombol Daftar dan Masuk berada di atas baris itu.

Animasi: [terang](../mockup-hi-fi/section-a/24-animasi-perkenalan.gif), [gelap](../mockup-hi-fi/section-a/gelap/24-animasi-perkenalan-gelap.gif). Rinciannya di [tema-ui.md](../docs/rancangan-aplikasi/tema-ui.md), bagian Animasi Perkenalan.

### 24-1 Perkenalan: selesaikan yang penting

Mockup: [terang](../mockup-hi-fi/section-a/24-1-selesaikan-yang-penting.png), [gelap](../mockup-hi-fi/section-a/gelap/24-1-selesaikan-yang-penting-gelap.png)

**Di mockup:** logo aplikasi tampil di atas kartu.

- **Fungsi:** menjelaskan inti aplikasi, yaitu membantu pengguna menyelesaikan tugas.
- **Fokus:** kartu hitam, satu tugas penting yang tersisa hari ini.
- **Isi:** lingkaran progres 2/3, dua tugas yang sudah beres, dan satu tugas berikutnya.
- **Alur:** geser gambar ke kiri atau ketuk Lanjut.
- **Koneksi:** Lanjut dan geser ke 24-2.
- **Kondisi khusus:** hanya muncul sekali. Setelah keluar akun, pengguna langsung ke 01.

### 24-2 Perkenalan: rencanakan minggumu

Mockup: [terang](../mockup-hi-fi/section-a/24-2-rencanakan-minggumu.png), [gelap](../mockup-hi-fi/section-a/gelap/24-2-rencanakan-minggumu-gelap.png)

- **Fungsi:** menunjukkan bantuan bagi yang bingung harus mulai dari mana.
- **Fokus:** kartu minggu dengan tugas yang sudah tersusun.
- **Isi:** deretan hari dan tiga tugas.
- **Alur:** geser gambar ke kiri atau ketuk Lanjut.
- **Koneksi:** Lanjut dan geser ke 24-3.
- **Kondisi khusus:** tidak ada.

### 24-3 Perkenalan: pecah pekerjaan besar

Mockup: [terang](../mockup-hi-fi/section-a/24-3-pecah-pekerjaan-besar.png), [gelap](../mockup-hi-fi/section-a/gelap/24-3-pecah-pekerjaan-besar-gelap.png)

- **Fungsi:** memperkenalkan fitur Questline tanpa memakai istilahnya. Kalimatnya tetap memakai kata "project besar", karena pengguna baru belum mengenal istilah Questline.
- **Fokus:** bagan dari satu pekerjaan besar menjadi bagian, lalu tugas yang bisa selesai hari ini.
- **Isi:** satu project besar, tiga bagian, dan dua tugas kecil.
- **Alur:** geser gambar ke kiri atau ketuk Lanjut.
- **Koneksi:** Lanjut dan geser ke 24-4.
- **Kondisi khusus:** tidak ada.

### 24-4 Perkenalan: naik level

Mockup: [terang](../mockup-hi-fi/section-a/24-4-naik-level.png), [gelap](../mockup-hi-fi/section-a/gelap/24-4-naik-level-gelap.png)

- **Fungsi:** menunjukkan sisi permainan yang membuat pengguna tetap semangat.
- **Fokus:** karakter di tengah dengan hadiah di sekelilingnya.
- **Isi:** karakter, kenaikan level, XP (380 dari 400, hampir naik dari level 4 ke 5), Api semangat, dan habit.
- **Alur:** geser gambar ke kiri atau ketuk Lanjut.
- **Koneksi:** Lanjut dan geser ke 24-5.
- **Kondisi khusus:** tidak ada.

### 24-5 Perkenalan: satu akun, di mana saja

Mockup: [terang](../mockup-hi-fi/section-a/24-5-satu-akun.png), [gelap](../mockup-hi-fi/section-a/gelap/24-5-satu-akun-gelap.png)

- **Fungsi:** menjelaskan alasan membuat akun: data tersinkron di Android dan web, dan data tiap pengguna terpisah.
- **Fokus:** web dan HP yang menampilkan daftar tugas yang sama, dihubungkan lambang sinkron.
- **Isi:** gambar web dan Android, dua contoh akun dengan gembok masing-masing, serta tombol Daftar dan Masuk.
- **Alur:** pengguna baru memilih Daftar. Yang sudah punya akun memilih Masuk.
- **Koneksi:** Daftar ke 02, Sudah punya akun? Masuk ke 01, geser ke kanan kembali ke 24-4.
- **Kondisi khusus:** Lewati tidak tampil karena ini halaman terakhir.

### 01 Masuk

Mockup: [terang](../mockup-hi-fi/section-a/01-masuk.png), [gelap](../mockup-hi-fi/section-a/gelap/01-masuk-gelap.png), [web](../mockup-hi-fi/section-a/w01-web-masuk.png)

- **Fungsi:** membuka akun yang sudah ada.
- **Fokus:** isian email dan password, lalu tombol Masuk.
- **Isi:** logo dan nama aplikasi (RN Quest Log), email kampus, password dengan tombol lihat, tombol Masuk, info internet, dan tautan Daftar.
- **Alur:** isi email dan password, lalu Masuk.
- **Koneksi:** Masuk ke 04-1, Daftar ke 02.
- **Kondisi khusus:**
  - Jika salah, muncul pesan "Email atau password salah" di bawah isian password. Pesannya tidak menyebut mana yang salah, demi keamanan.
  - Jika tidak ada internet, muncul penjelasan dan tombol Coba lagi.
  - Belum ada "Lupa password", karena rilis pertama tidak mengirim email.

### 02 Daftar

Mockup: [terang](../mockup-hi-fi/section-a/02-daftar.png), [gelap](../mockup-hi-fi/section-a/gelap/02-daftar-gelap.png), [web](../mockup-hi-fi/section-a/w02-web-daftar.png)

- **Fungsi:** membuat akun sekaligus karakter pertama.
- **Fokus:** kartu karakter di atas. Namanya ikut berubah saat pengguna mengetik, supaya mendaftar terasa seperti memulai permainan.
- **Isi:** kartu karakter, nama karakter, email kampus, password, konfirmasi password, peringatan password, tombol Daftar, dan tautan Masuk.
- **Alur:** isi empat kolom, baca peringatan, lalu Daftar.
- **Koneksi:** Daftar ke 3, Masuk ke 01, panah kembali ke layar sebelumnya.
- **Syarat password (keputusan Ryal):** minimal 8 karakter, serta wajib ada huruf dan angka. Syaratnya ditulis sebagai teks samar di dalam kolom password, jadi terbaca sebelum pengguna mengetik.
- **Kondisi khusus:** jika password belum memenuhi syarat, muncul popup di 02-2. Jika kedua password berbeda, popup yang sama muncul di kolom konfirmasi dengan tulisan "Password belum sama." Jika email sudah terdaftar, muncul pesan dan tautan ke Masuk. Jika tidak ada internet, sama seperti di 01.

### 02-2 Daftar: password belum memenuhi syarat

Mockup: [terang](../mockup-hi-fi/section-a/02-2-password-belum-sesuai.png), [gelap](../mockup-hi-fi/section-a/gelap/02-2-password-belum-sesuai-gelap.png), [web](../mockup-hi-fi/section-a/w02-2-web-password-belum-sesuai.png)

**Di mockup:** popup berwarna merah.

- **Fungsi:** memberi tahu apa yang kurang, tepat di kolom yang bermasalah.
- **Fokus:** popup hitam di bawah kolom password.
- **Isi:** sama dengan 02, ditambah popup "Minimal 8 karakter, berisi huruf dan angka."
- **Alur:** popup muncul saat pengguna pindah ke kolom lain atau menekan Daftar, bukan saat masih mengetik. Popup hilang saat password diperbaiki.
- **Koneksi:** di Figma, ketuk kolom password di 02 untuk membuka popup. Ketuk popup atau kolomnya untuk kembali ke 02.
- **Kondisi khusus:** akun tidak dibuat selama syarat belum terpenuhi. Isian lain tidak terhapus.

### Catatan section A

- Nama aplikasi sudah final: RN Quest Log. Di wireframe, logonya masih berupa tempat kosong. Logo final ada di mockup, dan aturannya di [logo.md](../docs/rancangan-aplikasi/logo.md).
- Gambar di 24 memakai bentuk sederhana. Gambar akhirnya ada di mockup.
- Halaman 24-1 dan 24-5 ditambahkan atas permintaan Ryal.
- Di Figma, 24-2 sampai 24-4 hanya bisa digeser maju. Untuk mundur, ketuk titik penanda. Di aplikasi nanti, geser berfungsi dua arah.
- Tombol Daftar di 02 tersambung ke layar 3 setelah section F dijalankan.

---

## Section F: Pendukung dan web

16 gambar: 12 layar HP di baris atas, dan 4 layar web di baris bawah. Layar awal: 03. Pratinjau: [section-f-pratinjau.png](section-f-pratinjau.png).

Setelah section ini dijalankan, sambungan antar layar HP di section A sampai F sudah lengkap.

### Gambaran alur

```
02 Daftar -> 03 Selamat Datang -> 05-2 Pilih tugas, 06 Papan Quest, atau 04-2 Hari Ini
04-2 Hari Ini  -> 06 Papan Quest     -> 04-1
08 Minggu      -> 06-2 Paket Persiapan -> 08-2
04-1 Hari Ini  -> 07 Cari            -> 22 Detail Tugas
14 Habit       -> 16 Detail Habit    -> 15 Ubah Habit
17 Karakter    -> 18 Pilih Class, 19 Kategori, 20 Akun dan Sinkronisasi
20 Akun        -> Keluar -> 01 Masuk (lewat popup 20-3 kalau ada yang belum tersimpan)
23 Naik Level  -> 18 Pilih Class

Web: W04 Hari Ini <-> W08 Minggu <-> W13 Detail Questline <-> W13-2 bentuk Daftar
```

### 03 Selamat Datang

Mockup: [terang](../mockup-hi-fi/section-f/03-selamat-datang.png), [gelap](../mockup-hi-fi/section-f/gelap/03-selamat-datang-gelap.png), [web](../mockup-hi-fi/section-f/w03-web-selamat-datang.png)

- **Fungsi:** menyambut pengguna baru dan mengajaknya membuat tugas pertama.
- **Fokus:** karakter baru, lalu kartu hitam "Rencanakan hari ini".
- **Isi:** karakter level 1, sapaan, dan dua pilihan untuk memulai.
- **Alur:** pilih salah satu, atau Nanti saja.
- **Koneksi:** Rencanakan hari ini ke 05-2, Ambil dari Papan Quest ke 06, Nanti saja ke 04-2.
- **Kondisi khusus:** hanya muncul sekali setelah mendaftar. Langkah 05-1 dilewati karena belum ada sisa kemarin.

### 06 Papan Quest: Paket Harian

Mockup: [terang](../mockup-hi-fi/section-f/06-papan-quest.png), [gelap](../mockup-hi-fi/section-f/gelap/06-papan-quest-gelap.png), [web](../mockup-hi-fi/section-f/w06-web-papan-quest.png)

- **Fungsi:** memberi ide tugas saat hari terasa kosong.
- **Fokus:** kartu quest yang ditempel di papan, seperti papan guild di game RPG.
- **Isi:** pilihan paket, enam kartu quest dengan XP, dan ringkasan pilihan.
- **Alur:** ketuk kartu yang mau diambil, lalu Ambil quest.
- **Koneksi:** dibuka dari 04-2 dan 03. Ambil quest ke 04-1.
- **Kondisi khusus:** tombolnya tidak aktif jika belum ada yang dipilih. Paketnya tersimpan di aplikasi, jadi bisa dipakai offline.

### 06-2 Paket Persiapan

Mockup: [terang](../mockup-hi-fi/section-f/06-2-paket-persiapan.png), [gelap](../mockup-hi-fi/section-f/gelap/06-2-paket-persiapan-gelap.png), [web](../mockup-hi-fi/section-f/w06-2-web-paket-persiapan.png)

- **Fungsi:** menyiapkan kegiatan besar selama beberapa hari, misalnya ujian.
- **Fokus:** garis waktu yang menunjukkan quest tiap hari.
- **Isi:** pilihan paket, tanggal mulai, dan lima quest di lima hari.
- **Alur:** pilih paket, atur tanggal mulai, hapus centang yang tidak perlu, lalu Tambahkan quest.
- **Koneksi:** dibuka dari 08. Tambahkan quest ke 08-2, karena contohnya untuk minggu depan.
- **Kondisi khusus:** saat tanggal mulai diubah, semua hari ikut bergeser.

### 07 Cari dan Filter

Mockup: [terang](../mockup-hi-fi/section-f/07-cari-dan-filter.png), [gelap](../mockup-hi-fi/section-f/gelap/07-cari-dan-filter-gelap.png), [web](../mockup-hi-fi/section-f/w07-web-cari-dan-filter.png)

- **Fungsi:** menemukan tugas tanpa membuka layar satu per satu.
- **Fokus:** kotak pencarian yang langsung aktif.
- **Isi:** kotak pencarian, empat filter, hasil yang belum dan sudah selesai, dan pencarian terakhir.
- **Alur:** ketik sebagian nama tugas. Hasil muncul saat mengetik.
- **Koneksi:** dibuka dari 04-1. Hasil ke 22.
- **Kondisi khusus:** jika tidak ketemu, tampil pesan singkat dan tombol hapus filter. Filter yang aktif berwarna hitam dan menampilkan pilihannya, misalnya Kuliah.

### 16 Detail Habit

Mockup: [terang](../mockup-hi-fi/section-f/16-detail-habit.png), [gelap](../mockup-hi-fi/section-f/gelap/16-detail-habit-gelap.png), [web](../mockup-hi-fi/section-f/w16-web-detail-habit.png)

- **Fungsi:** melihat perjalanan satu habit selama sebulan.
- **Fokus:** kartu hitam dengan angka streak.
- **Isi:** streak, rekor, jarak ke bonus XP berikutnya, kalender bulan ini, isian kemarin, dan pesan penyemangat.
- **Alur:** lihat riwayat, isi kemarin jika lupa, atau ubah habit.
- **Koneksi:** dibuka dari 14. Ubah habit ke 15.
- **Kondisi khusus:** tombol + dan - disusun atas bawah seperti di 14. Jika tombol - ditekan, pesannya menyemangati dan rekor tetap tersimpan. Hapus selalu meminta konfirmasi.

### 18 Pilih Class

Mockup: [terang](../mockup-hi-fi/section-f/18-pilih-class.png), [gelap](../mockup-hi-fi/section-f/gelap/18-pilih-class-gelap.png), [web](../mockup-hi-fi/section-f/w18-web-pilih-class.png)

- **Fungsi:** memilih class sesuai kebiasaan pengguna.
- **Fokus:** empat kartu besar. Yang dipilih berwarna hitam.
- **Isi:** Scholar, Warrior, Monk, dan Druid dengan kategori tugasnya, lalu kartu keuntungan: bonus XP 20% untuk tugas yang kategorinya sesuai.
- **Alur:** pilih satu kartu, lalu tekan tombol di bawah. Kategori di kartu keuntungan mengikuti class yang dipilih.
- **Koneksi:** dibuka dari 17 dan 23. Jadi Scholar ke 17.
- **Kondisi khusus:** gambar ini menunjukkan keadaan setelah level 5. Sebelum itu, kartunya redup dan tombolnya diganti tulisan "Terbuka di level 5".

### 18-2 Petunjuk: Class

Mockup: [terang](../mockup-hi-fi/section-f/18-2-petunjuk-class.png), [gelap](../mockup-hi-fi/section-f/gelap/18-2-petunjuk-class-gelap.png), [web](../mockup-hi-fi/section-f/w18-2-web-petunjuk-class.png)

- **Fungsi:** menjelaskan keuntungan class sebelum pengguna memilih.
- **Fokus:** kotak putih dengan panah ke kartu keuntungan yang disorot.
- **Isi:** satu kalimat penjelasan, contoh hitungan (tugas Kuliah yang sulit, dari 50 menjadi 60 XP), dan tombol Mengerti.
- **Alur:** baca, lalu ketuk Mengerti. Mengetuk bagian redup juga menutupnya.
- **Koneksi:** Mengerti ke 18. Di aplikasi, petunjuk ini muncul sendiri. Di prototype, pilih layar ini lalu tekan Present.
- **Kondisi khusus:** hanya muncul sekali per akun, saat Pilih Class pertama kali dibuka.

### 19 Kategori

Mockup: [terang](../mockup-hi-fi/section-f/19-kategori.png), [gelap](../mockup-hi-fi/section-f/gelap/19-kategori-gelap.png), [web](../mockup-hi-fi/section-f/w19-web-kategori.png)

- **Fungsi:** mengatur kategori dan class pasangannya, yang menentukan tugas mana yang mendapat bonus XP.
- **Fokus:** empat kategori bawaan dengan ikon class-nya.
- **Isi:** kategori bawaan, kategori buatan sendiri, dan tombol tambah.
- **Alur:** tambah kategori, lalu pasangkan ke salah satu class.
- **Koneksi:** dibuka dari 17 dan 22.
- **Kondisi khusus:** kategori bawaan tidak bisa dihapus. Jika kategori buatan sendiri dihapus, tugasnya pindah ke kategori bawaan dengan class yang sama.

### 20 Akun dan Sinkronisasi: tersimpan

Mockup: [terang](../mockup-hi-fi/section-f/20-akun-tersimpan.png), [gelap](../mockup-hi-fi/section-f/gelap/20-akun-tersimpan-gelap.png), [web](../mockup-hi-fi/section-f/w20-web-akun-tersimpan.png)

- **Fungsi:** memastikan data aman dan sama di semua perangkat.
- **Fokus:** gambar Android dan web yang terhubung, dengan tulisan "Semua tersimpan".
- **Isi:** nama dan email, status sinkronisasi, keterangan data pribadi, dan tombol Keluar.
- **Alur:** cek status, atau keluar dari akun.
- **Koneksi:** dibuka dari 17. Keluar langsung ke 01, karena semua sudah tersimpan. Di Figma, ketuk kartu status untuk melihat 20-2.
- **Kondisi khusus:** saat data sedang dikirim, tulisannya menjadi "Menyinkronkan".

### 20-2 Akun dan Sinkronisasi: offline

Mockup: [terang](../mockup-hi-fi/section-f/20-2-akun-offline.png), [gelap](../mockup-hi-fi/section-f/gelap/20-2-akun-offline-gelap.png), [web](../mockup-hi-fi/section-f/w20-2-web-akun-offline.png)

- **Fungsi:** menenangkan pengguna bahwa perubahan tidak hilang saat tidak ada internet.
- **Fokus:** "Offline, 3 perubahan menunggu".
- **Isi:** tanda Offline di atas layar, garis yang terputus, dan daftar perubahan yang belum terkirim.
- **Alur:** tidak perlu melakukan apa pun. Perubahan terkirim sendiri saat internet kembali.
- **Koneksi:** ketuk kartu status untuk kembali ke 20. Keluar ke 20-3.
- **Kondisi khusus:** tanda Offline hilang sendiri saat internet kembali.

### 20-3 Popup Keluar: perubahan belum tersimpan

Mockup: [terang](../mockup-hi-fi/section-f/20-3-popup-keluar.png), [gelap](../mockup-hi-fi/section-f/gelap/20-3-popup-keluar-gelap.png), [web](../mockup-hi-fi/section-f/w20-3-web-popup-keluar.png)

- **Fungsi:** mencegah perubahan hilang tanpa sengaja saat keluar dari akun.
- **Fokus:** kalimat "3 perubahan belum tersimpan di server".
- **Isi:** akibatnya kalau tetap keluar, tombol utama Batal, dan pilihan "Tetap keluar dan buang perubahan".
- **Alur:** pilih Batal, sambungkan internet, lalu keluar setelah semua tersimpan.
- **Koneksi:** dibuka dari Keluar di 20-2. Batal ke 20-2, Tetap keluar ke 01.
- **Kondisi khusus:** hanya muncul kalau masih ada perubahan yang belum terkirim. Kalau semua sudah tersimpan, seperti di 20, Keluar langsung ke 01 tanpa popup.

### 23 Naik Level

Mockup: [terang](../mockup-hi-fi/section-f/23-naik-level.png), [gelap](../mockup-hi-fi/section-f/gelap/23-naik-level-gelap.png), [web](../mockup-hi-fi/section-f/w23-web-naik-level.png)

- **Fungsi:** merayakan kenaikan level.
- **Fokus:** karakter dan tulisan "Naik level!"
- **Isi:** level lama dan baru, hal baru yang terbuka, dan dua tombol.
- **Alur:** muncul sendiri setelah menyelesaikan tugas yang membuat XP cukup.
- **Koneksi:** Pilih Class ke 18, Nanti saja ke 04-1.
- **Kondisi khusus:** Pilih Class hanya tampil saat mencapai level 5. Di level lain, tombolnya "Lanjut".

### W04 Web: Hari Ini

Mockup: [tanpa panel](../mockup-hi-fi/section-b/w04-1-web-hari-ini.png), [dengan panel Detail Tugas](../mockup-hi-fi/section-b/w22-web-detail-tugas.png)

**Di mockup:** menu kiri bisa diperkecil jadi ikon. Berlaku di semua layar web.

- **Fungsi:** sama dengan 04-1, dengan ruang yang lebih luas.
- **Fokus:** daftar fokus di tengah dan detail tugas di kanan, terlihat bersamaan.
- **Isi:** menu di kiri, fokus dan tugas di tengah, lalu karakter dan habit di kanan. Panel Detail Tugas menutupi bagian kanan.
- **Alur:** klik tugas di tengah, rinciannya muncul di panel kanan.
- **Koneksi:** Weekly ke W08, label Skripsi dan baris Questline ke W13.
- **Kondisi khusus:** status sinkron selalu terlihat di kiri bawah. Tombol refresh di sebelahnya menggantikan gerakan tarik ke bawah di HP, dan ada di semua layar web.

### W08 Web: Minggu

Mockup: [terang](../mockup-hi-fi/section-c/w08-web-minggu.png), [menu diperkecil](../mockup-hi-fi/section-c/w08-web-minggu-menu-kecil.png)

**Di mockup:** hari yang sudah lewat hanya menampilkan jumlah tugas selesai, dan kolom hari ini lebih lebar. Sisa tugas ditulis "3 tugas lagi".

- **Fungsi:** sama dengan 08, tetapi tujuh hari tampil berdampingan.
- **Fokus:** kolom hari ini dengan garis tebal.
- **Isi:** fokus minggu ini, tujuh kolom hari, dan tugas yang belum dijadwalkan.
- **Alur:** tarik tugas ke hari lain untuk memindahkannya.
- **Koneksi:** kolom hari ini ke W04, tugas Skripsi dan pilihan Questline ke W13.
- **Kondisi khusus:** jika tugas satu hari terlalu banyak, sisanya ditulis "+ 2 lainnya".

### W13 Web: Detail Questline

Mockup: [terang](../mockup-hi-fi/section-d/w13-web-questline-bertahap.png)

- **Fungsi:** sama dengan 13, tetapi semua milestone terlihat sekaligus.
- **Fokus:** kartu hitam Langkah berikutnya.
- **Isi:** kemajuan, langkah berikutnya, dan empat kolom milestone.
- **Alur:** kerjakan milestone dari kiri ke kanan.
- **Koneksi:** Weekly dan Kirim ke minggu ini ke W08. Di Figma, ketuk kartu kemajuan untuk melihat W13-2.
- **Kondisi khusus:** jika milestone lebih dari empat, kolomnya bisa digeser ke samping.

### W13-2 Web: Detail Questline bentuk Daftar

Mockup: [terang](../mockup-hi-fi/section-d/w13-2-web-questline-daftar.png)

- **Fungsi:** sama dengan 13-2. Semua tugas kuliah dan tenggatnya terlihat dalam satu layar, jadi mudah di-screenshot.
- **Fokus:** angka besar 6 dari 9, lalu satu kolom untuk tiap mata kuliah.
- **Isi:** kemajuan, tenggat terdekat, dan tiga kolom kelompok. Tugas selesai tetap tampil dengan tulisan dicoret.
- **Alur:** centang tugas, atau tambah tugas dan kelompok.
- **Koneksi:** Weekly ke W08. Di Figma, ketuk kartu kemajuan untuk membandingkannya dengan W13.
- **Kondisi khusus:** tidak ada tombol Kirim ke minggu ini, sama dengan versi HP. Jika kelompoknya banyak, kolomnya bisa digeser ke samping.

### Catatan section F

- Layar 20-2 dan 06-2 adalah tambahan. 20-2 dibuat karena sinkronisasi menjadi nilai tambah untuk tugas kuliah.
- Isi paket quest, nama paket "Teman Belajar" dan "Rapikan Rumah", serta pencarian terakhir adalah contoh usulan.
- Layar 17 menunjukkan level 4, sedangkan 18 menunjukkan keadaan setelah level 5. Keduanya sengaja berbeda supaya pilihan class bisa terlihat.
- 23 tidak punya tombol pembuka, karena di aplikasi muncul sendiri. Untuk mencobanya, mulai Present langsung dari 23.
- Di web, Habit dan Karakter tidak digambar karena susunannya hampir sama dengan versi HP. Daftar questline versi web juga tidak digambar, jadi pilihan Questline di W08 langsung menuju W13.
- Tombol web yang tujuannya hanya digambar di HP, misalnya Tambah tugas dan Rencanakan Minggu, belum bisa diklik di gambar web.
