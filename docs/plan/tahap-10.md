# Rencana tahap 10: fitur tambahan, perbaikan, dan uji penuh

Status: **urutan dan daftar yang boleh dilepas disetujui Ryal, 28 Desember 2026**, dengan dua perubahan urutan yang sudah dimasukkan. Belum ada kode yang dibuat.

Branch kerja: `build-tahap-10`. Flutter di PC sudah dicek: **3.47.9**, sama dengan proyek dan GitHub Actions.

Desainnya ada di [desain-tahap-10.md](../rancangan-aplikasi/desain-tahap-10.md), aturan tugas Terlewat di [tugas-terlewat.md](tugas-terlewat.md), dan layar lainnya di [daftar-layar.md](../rancangan-aplikasi/daftar-layar.md). Dokumen ini hanya mengatur urutan kerjanya.

## Ringkasan

Ada 10 langkah. Yang paling penting dikerjakan lebih dulu. Tanggalnya target, bukan janji.

| Langkah | Isi | Prioritas | Target |
| --- | --- | --- | --- |
| 10.1 | Perubahan database, sekali saja | Wajib | 28 Des |
| 10.2 | Tugas Terlewat (Missed) | Wajib | 29 Des |
| 10.3 | Questline | Tinggi | 30 Des |
| 10.4 | Weekly dan Rencanakan Minggu | Tinggi | 31 Des |
| 10.5 | Perbaikan kecil, kartu bonus, dan halaman home web | Tinggi | 1 Jan |
| 10.6 | Rilis dan uji staging pertama | Wajib | 1 Jan |
| 10.7 | Notifikasi pengingat | Tinggi | 2 Jan |
| 10.8 | Perkenalan, Selamat Datang, splash, petunjuk | Sedang | 3 Jan |
| 10.9 | Easter egg Tingle | Boleh dilepas | 3 Jan |
| 10.10 | Uji penuh dan rilis staging | Wajib | 4 Jan |

Rilis production (tahap 11) tetap 5 Januari, dengan 6 Januari sebagai cadangan.

## Cara kerjanya

- Satu langkah satu kali jalan. Sebelum menulis kode, rincian langkahnya dijelaskan dulu dan menunggu persetujuan Ryal.
- Tiap langkah diuji (tes otomatis, Chrome, dan emulator), lalu dilaporkan beserta cara mencobanya dan saran pesan commit.
- Semua Git dikerjakan Ryal.

## Isi tiap langkah

### 10.1 Perubahan database

*Migration* adalah berkas berisi perintah untuk mengubah bentuk database. Semua perubahan tahap 10 dikumpulkan dalam satu berkas:

| Perubahan | Untuk |
| --- | --- |
| Kolom `missed_at` di tabel tugas | Tugas Terlewat |
| Kolom `icon` di tabel questline | Ikon questline. Questline lama memakai ikon bawaan |
| Daftar petunjuk yang boleh dicatat di `seen_hints` ditambah `swipe_delete`, `drag_drop`, dan `missed` | Petunjuk pertama kali |

Data lama tidak diubah. Bentuk database di aplikasi ikut disesuaikan.

**Selesai kalau:** migration jalan di lokal, tes keamanan dua akun tetap lolos, dan sinkron jalan.

**Hasil uji (28 Desember 2026): selesai, menunggu Ryal commit.**

- Migration jalan di lokal tanpa mengulang database, jadi data lama tetap ada.
- 25 dari 25 tes database dan 298 tes aplikasi lulus. Pemeriksaan kode dan format bersih.
- Di Chrome dengan server lokal (Akun B): tugas uji tersimpan ke server, lalu `missed_at` yang diisi di server sampai ke database lokal browser. Tugas ujinya sudah dihapus.
- Belum diuji: emulator Android, sinkron ikon questline dan petunjuk baru ke aplikasi (baru diuji di database), dan staging.

### 10.2 Tugas Terlewat

1. Satu aturan bersama di kode untuk "tugas ini terlewat atau tidak", supaya tidak ada layar yang lupa.
2. Tombol Biarkan terlewat dan Buka lagi di Detail Tugas.
3. Sakelar di Rencanakan Hari Ini langkah 1 dan Review Minggu langkah 2.
4. Tandanya di Weekly, Fokus Minggu, questline, dan Cari (termasuk bagian dan filter Terlewat).
5. Disembunyikan dari Hari Ini dan semua perencanaan. Langkah berikutnya di questline melompatinya.

**Hasil uji (28 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

- Kelima poin di atas sudah dibuat. Bagian dan filter Terlewat di Cari diputuskan Ryal untuk dibuat.
- 318 tes aplikasi lulus (20 di antaranya tes baru). Pemeriksaan kode dan format bersih.
- Di Chrome (Akun B): sakelar di Review Minggu dan Rencanakan Hari Ini, Lewati membatalkan pilihan, Weekly, Fokus Minggu, questline, Cari, Detail Tugas, Buka lagi saat server dimatikan sementara lalu tersinkron, gelap berbahasa Indonesia, dan terang berbahasa Inggris.
- Di emulator Medium Phone (Akun A): sakelar di Rencanakan Hari Ini saat server dimatikan sementara lalu tersinkron, Hari Ini, Weekly minggu lalu, Cari, Detail Tugas, dan Buka lagi. Data di aplikasi tidak dihapus, dan tugas ujinya sudah dihapus.
- Belum diuji: Review Minggu, Fokus Minggu, dan questline di emulator, Rencanakan Minggu secara manual (hanya tes otomatis), HP asli, dan staging.

Pilihan yang belum diatur desain:

- Di Rencanakan Hari Ini dan Review Minggu, sakelar baru disimpan saat menekan Lanjut, sama seperti pilihan lain. Lewati membatalkannya.
- Menghapus tenggat juga membatalkan tanda Terlewat.
- Rencanakan Minggu tidak mencabut tugas terlewat dari Fokus Minggu, jadi isinya bisa lebih dari 5.
- Kalau sisa tugas questline hanya yang terlewat, tulisannya "Tidak ada tugas yang menunggu", bukan "Semua tugas selesai".
- Kartu di Cari menulis "Terlewat, tanggal" tanpa kategori.
- Tampilan baru Detail Questline (10.3), rekap hari lampau dan Fokus Minggu (10.4), dan petunjuk pertama kali (10.8) belum dikerjakan.

### 10.3 Questline

1. Pilih ikon saat membuat dan mengubah questline, lalu tampil di kartu tugas.
2. Tugas questline otomatis mengikuti kategori questline-nya, dan tetap bisa diganti per tugas.
3. Buat Questline langkah 4: nama kelompok tetap di tempatnya, yang diisi disorot.
4. Daftar questline versi web disamakan dengan mockup.
5. Detail Questline baru, HP dan web.

**Hasil uji (28 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

- Kelima poin di atas sudah dibuat. Database tidak diubah.
- 329 tes aplikasi lulus (11 di antaranya tes baru). Pemeriksaan kode dan format bersih.
- Di Chrome (Akun B): pilih ikon, Buat Questline sampai jadi, daftar, detail kedua bentuk, Weekly, Hari Ini, ubah ikon dan kategori saat server dimatikan sementara lalu tersinkron, gelap berbahasa Indonesia, dan terang.
- Di emulator Medium Phone (Akun A): ikon di kartu, daftar, detail kedua bentuk termasuk tugas Terlewat, ubah ikon dan kategori saat server dimatikan sementara lalu tersinkron, Buat Questline langkah 4, Review Minggu dan Fokus Minggu (tugas Terlewat tidak ikut ditawarkan), terang dan gelap, Indonesia dan Inggris. Data uji sudah dihapus.
- Belum diuji: HP asli, staging, pembaca layar (TalkBack), Review Minggu sampai disimpan, dan tampilan Chrome setelah dua perbaikan kecil terakhir.

**Revisi 10.3 (disetujui Ryal, 28 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

1. Tambah milestone atau kelompok pindah ke menu titik tiga halaman (web dan HP).
2. Isi milestone kosong di web berada di tengah, dengan lampu biru.
3. Tulisan "x dari y" di bawah persen dihapus.
4. Garis perjalanan digambar ulang mengikuti mockup, dan cahaya segi enam milestone dipertipis.
5. Bentuk Daftar di web: hitungan selesai, belum, dan terlewat ada di bawah garis.
6. 18 ikon diganti ikon garis baru. Kotak pilih ikon di web mengikuti mockup dan tetap terbuka setelah memilih.
7. Garis, persen, dan medali bergerak saat tugas dicentang (sebelumnya poin 8 di langkah 10.5).

Hasil uji revisi: 334 tes aplikasi lulus, pemeriksaan kode dan format bersih. Dicoba di Chrome (Akun B) dan emulator Medium Phone (Akun A), terang dan gelap. Belum diuji: HP asli, staging, pembaca layar (TalkBack), animasi di emulator, dan kotak pilih ikon versi gelap. Tangkapan layarnya ada di `build/tangkapan-10-3` (tidak ikut Git).

Pilihan yang belum diatur desain:

- Di HP, baris milestone tetap punya menu titik tiga dan Tambah tugas.
- Di HP bentuk Bertahap, tulisan "x dari y tasks" di bawah medali masih ada.
- Cari, Review, dan pemilih tugas tetap menulis nama questline, seperti mockup Cari.
- Titik kemajuan di garis perjalanan disembunyikan selama belum ada tugas selesai.

### 10.4 Weekly dan Rencanakan Minggu

1. Rencanakan Minggu langkah 2: panel Questline, Tenggat minggu ini, lalu Tugas lain.
2. Panel Fokus Minggu Ini yang lebih terlihat.
3. Hari yang sudah lewat diringkas menjadi tanda dan jumlah.
4. Tanggal yang sudah lewat bisa ditekan untuk melihat tugas hari itu. Di HP sudah bisa, di web dibuat. Gambarnya: `mockup-hi-fi/tahap-10/w08-4` sampai `w08-9` (versi gelap di folder `gelap/`), rinciannya di [desain-tahap-10.md](../rancangan-aplikasi/desain-tahap-10.md) bagian "Membuka hari yang sudah lewat (web)".

Nomor 3 dan 4 harus satu paket. Tanpa nomor 4, nama tugas di hari yang lewat tidak bisa dilihat lagi di web.

**Hasil uji (28 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

- Keempat poin sudah dibuat. Database tidak diubah dan tidak ada paket baru.
- 340 tes aplikasi lulus (6 di antaranya tes baru). Pemeriksaan kode dan format bersih.
- Di Chrome (Akun B): Weekly, hari yang sudah lewat (buka, pindah hari, Esc, lebar 1000 dan 1024), Rencanakan Minggu langkah 1 sampai 3, terang dan gelap, Indonesia dan Inggris.
- Di emulator Medium Phone (Akun A): Weekly, Rencanakan Minggu, menyimpan saat mode pesawat lalu tersinkron, gelap berbahasa Indonesia, dan huruf besar. Data uji sudah dihapus.
- "Simpan rencana" ditekan sampai selesai di Chrome dan emulator: tugas yang dicentang masuk ke harinya atau Belum dijadwalkan, yang dihilangkan centangnya kembali tanpa hari, dan tugas Ryal sendiri tidak berubah.
- Seret dengan mouse di Chrome: dari kartu hari lewat ke hari ini berhasil, ke hari yang sudah lewat ditolak. Karena 28 Desember hari Senin, jam di browser uji dimajukan dua hari supaya minggu ini punya hari yang sudah lewat.
- Belum diuji: HP asli, staging, dan pembaca layar (TalkBack).
- Masalah lama (sudah ada sebelum 10.4): di HP, angka tanggal di daftar hari tersembunyi mulai ukuran huruf 1,3 (Senin dan Rabu lebih dulu). Ukuran 1,15 masih aman. Belum diubah.
- Tangkapan layarnya ada di `build/tangkapan-10-4` (tidak ikut Git).

Pilihan dan perbedaan dari gambar:

- Keterangan "dari minggu lalu" hanya muncul untuk tugas yang baru dibawa di langkah 1. Data aplikasi tidak menyimpan asal tugas, jadi setelah itu yang tampil "belum dijadwalkan".
- Tanggal di kartu hari bahasa Inggris tertulis "due Dec 21" (gambar: "due 21 Dec").
- Area sentuh kotak centang di Fokus Minggu 40 x 32, sedikit di bawah ukuran nyaman 48, supaya jarak barisnya sama dengan gambar.

### 10.5 Perbaikan kecil, kartu bonus, dan home web

Langkah ini dipecah dua dan disetujui Ryal, 28 Desember 2026. Bagian B baru dikerjakan setelah Ryal mencoba dan commit Bagian A.

#### Bagian A: perbaikan dan kartu bonus

1. Pilihan "Minggu ini" di Detail Tugas.
2. Tulisan Fokus kosong di web dibuat di tengah.
3. Halaman pembuka hari Senin versi bahasa Inggris: bentuk tunggal kalau tugasnya hanya satu.
4. Pemilih tanggal dengan gaya aplikasi, dipakai di semua tempat.
5. Header mengecil di semua halaman HP yang bisa digulir.
6. Kartu bonus Daily Quest (+30 XP). Kalau sekaligus naik level, cukup popup Naik Level yang tampil (U1).
7. Weekly, web dan HP: minggu yang sudah lewat dan tidak punya fokus tetap menampilkan panel Fokus dengan tulisan "Tidak ada fokus minggu itu".
8. Di HP, angka tanggal di daftar hari Weekly tetap terlihat saat huruf diperbesar (U2).
9. Detail Questline web: judul milestone yang kosong menulis "Belum ada tugas" (U3).
10. Web: logo di kiri atas membuka Hari Ini (U4).
11. Web selebar HP: "Semua tersimpan" disembunyikan. Tulisan offline dan "sedang menyinkronkan" tetap tampil (U5).
12. Saat naik level, angka XP bergerak bersama garisnya (U6).

**Hasil uji (28 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

- Kedua belas poin sudah dibuat. Database tidak diubah dan tidak ada paket baru.
- 361 tes aplikasi lulus (21 di antaranya tes baru). Pemeriksaan kode dan format bersih.
- Di Chrome (Akun B): kartu bonus setelah tugas ketiga benar-benar dicentang, popup Naik Level, pemilih tanggal disimpan sampai ke server, "Minggu ini", fokus kosong di tengah, minggu lalu tanpa fokus, logo (termasuk pertanyaan buang draf di Buat Questline), milestone kosong, dan web selebar HP. Terang dan gelap, bahasa Inggris.
- Di emulator Medium Phone (Akun A): kartu bonus saat offline lalu tersinkron, angka XP di Karakter, huruf ukuran 2,0, header mengecil (Detail Questline, Cari, Rencanakan Minggu), pemilih tanggal disimpan, tombol kembali menutup pemilih, gelap berbahasa Indonesia.
- Tugas uji sudah dihapus. XP dan data kedua akun sama persis seperti sebelum uji.
- Belum diuji: HP asli, staging, TalkBack (pembaca layar), animasi dimatikan, halaman pembuka hari Senin secara manual (hanya tes otomatis), gerak angka XP secara manual (hanya tes otomatis), dan pemilih tanggal di HP kecil atau posisi melintang (hanya tes otomatis).
- Tangkapan layarnya ada di `build/tangkapan-10-5a` (tidak ikut Git).

Pilihan dan perbedaan dari gambar:

- Baris Tenggat di Detail Tugas sekarang langsung membuka kalender, tanpa tombol pilihan "Hari ini". Di kalender, hari ini sudah tersorot, jadi cukup tekan "Pakai tanggal ini".
- Di halaman yang punya kotak pencarian di header, kotaknya tidak ikut mengecil, hanya headernya yang memendek.
- Kolom milestone web yang sedang berjalan dan masih kosong menampilkan lampu biru di tengah dengan tulisan "Tulis tugas pertamanya di bawah.". "Belum ada tugas" cukup di judul kolomnya.
- Kartu bonus muncul sekali sehari di tiap perangkat, hanya dari centang di perangkat itu.

#### Bagian B: home web

1. Halaman home web saat belum masuk akun.
2. Web: alamat yang tidak dikenal diarahkan ke Hari Ini, menggantikan halaman "Page Not Found".

Keputusan Ryal (28 Desember 2026):

- U7: gambar di halaman home memakai gambar aplikasi yang sekarang.
- U8: di web selebar HP, halaman home satu kolom.
- U9: halaman home mengikuti bahasa dan tema perangkat.

**Hasil uji (28 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

Yang dibuat:

- Halaman home di web untuk yang belum masuk akun: header (Fitur, Tentang, Masuk, Daftar), judul, tombol Mulai gratis, gambar aplikasi, lima bagian perkenalan dengan garis bernomor, dan penutup dengan tautan kode sumber.
- Lima gambar perkenalan digambar langsung oleh aplikasi (bukan file gambar), supaya bisa dipakai lagi untuk perkenalan Android di 10.8.
- Animasi: tiap bagian bergerak sekali saat separuhnya terlihat, dan garis tengah memanjang mengikuti gulir. Kalau animasi perangkat dimatikan, semuanya langsung tampil.
- Gambar Hari Ini berisi data karangan (karakter "Arka"), empat versi (Indonesia dan Inggris, terang dan gelap), total sekitar 316 KB. Satu kunjungan hanya memuat satu gambar, sekitar 80 KB. Akun contoh untuk memotretnya sudah dihapus.
- Alamat web: setelah keluar akun kembali ke home, logo di Masuk dan Daftar membuka home, dan alamat yang tidak dikenal tidak lagi menampilkan "Page Not Found".
- Android tidak berubah: yang belum masuk tetap mulai dari Masuk.
- Database tidak diubah dan tidak ada paket baru.

Hasil uji:

- 385 tes aplikasi lulus (24 di antaranya tes baru untuk home dan alamat web). Pemeriksaan kode dan format bersih. Satu tes lama tentang data offline sempat gagal sekali karena soal waktu, lalu lulus saat diulang.
- Di Chrome: lebar 390, 768, 1024, 1280, dan 1920, terang dan gelap, Indonesia dan Inggris. Tombol Fitur, Tentang, Daftar, Masuk, logo, dan kode sumber. Tombol Kembali dan Maju browser. Alamat ngawur dan alamat dalam, saat belum dan sudah masuk. Masuk dan keluar dengan Akun B.
- Di emulator Medium Phone: aplikasi versi baru dipasang di atas yang lama, Akun A tetap masuk, dan Hari Ini tampil seperti biasa.
- Tangkapan layarnya ada di `build/tangkapan-10-5b` (tidak ikut Git).

Belum diuji: HP asli, Safari dan Firefox, pembaca layar, animasi dimatikan di browser sungguhan (hanya tes otomatis), Android tanpa akun di emulator (hanya tes otomatis), staging, dan lama memuat halaman.

Perbedaan dari gambar mockup:

- Gambar aplikasi di home tidak membuka panel Detail Tugas, supaya karakter, level, dan habit terlihat.
- Di layar sempit (di bawah 900) atau huruf besar, isinya satu kolom tanpa garis tengah.

Hal yang perlu diketahui:

- Panah kembali di layar Daftar membuka Masuk, juga kalau datangnya dari home. Tombol Kembali browser tetap ke home.
- Alamat questline atau habit yang tidak ada baru ditutup sekitar 4 detik setelah halaman dibuka, untuk memberi waktu data masuk.

#### Bagian C: tampilan Masuk dan Daftar

Tampilan Masuk dan Daftar disamakan dengan mockup. Pekerjaan ini sebenarnya sudah dijadwalkan untuk tahap 10 di [todo-list.md](todo-list.md), tetapi terlewat saat rencana tahap 10 ditulis. Ryal menyetujuinya sebagai Bagian C pada 29 Desember 2026. Yang berubah hanya tampilan: cara masuk, pemeriksaan isian, alamat, dan database tetap sama.

**Hasil uji (29 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

Yang dibuat:

- Web lebar: panel cat air di kiri (logo di Masuk; emblem level 1 dan nama yang ikut saat diketik di Daftar) dan panel isian bersudut ukiran di kanan.
- HP dan web sempit: header cat air, logo besar di Masuk, serta tombol kembali dan kartu karakter di Daftar.
- Kolom isian bersudut potong, popup pesan salah berwarna merah, tombol bergaya aplikasi, dan kotak keterangan, peringatan, serta gagal dengan bentuk yang sama.
- Tema gelap untuk semuanya.
- Daftar di web lebar tidak memakai logo, mengikuti mockup. Home tetap bisa dibuka lewat Masuk lalu logo, atau tombol Kembali browser.
- Gambar baru: cat air samping (terang dan gelap) dan logo Masuk (tiga warna), sekitar 300 KB. Tidak ada paket baru.

Hasil uji:

- 408 tes lulus (termasuk tes baru untuk dua layar ini). Pemeriksaan kode dan format bersih.
- Di Chrome: lebar 360, 390, 600, 1000, 1280, dan 1920, jendela pendek 1280x600, terang dan gelap, Indonesia dan Inggris. Password salah, server tidak terjangkau, masuk dan keluar dengan Akun B, tautan antar halaman, Tab, Enter, serta Kembali dan Maju browser.
- Di emulator Medium Phone: Masuk (terang dan gelap), Daftar, dan keyboard. Akun A sudah dalam keadaan keluar sebelum pekerjaan ini dimulai (keluar pukul 00.09 WIB), sehingga kedua layar bisa dilihat langsung. Akun tidak dimasukkan lagi.
- Tangkapan layarnya ada di `build/tangkapan-10-5c` (tidak ikut Git).

Belum diuji: HP asli, Safari dan Firefox, pembaca layar, mendaftar sungguhan sampai akun terbuat (supaya tidak menambah akun), isi otomatis password dari browser atau Android, dan staging.

Perbedaan dari mockup:

- Kolom konfirmasi password tetap punya tombol mata seperti sebelumnya.
- Popup pesan salah mendorong kolom di bawahnya, bukan menutupinya.
- Bentuk ikon memakai ikon bawaan Flutter.

### 10.6 Rilis dan uji staging pertama

1. Ryal merilis hasil 10.1 sampai 10.5 ke staging, sekaligus dengan revisi tahap 9.
2. Ryal mencoba di HP asli dan web, termasuk nomor 18 sampai 23 di [uji-staging-tahap-9.md](../pengujian/uji-staging-tahap-9.md). Daftar ujinya disiapkan Claude.

Database staging diperbarui lebih dulu daripada aplikasinya. Alur rilis staging sudah berurutan begitu.

Disetujui Ryal pada 29 Desember 2026, dibagi tiga bagian:

| Bagian | Isinya | Siapa |
| --- | --- | --- |
| A. Persiapan | Membetulkan tes yang goyah, cek lengkap, mencoba build rilis, dan menulis daftar uji | Claude |
| B. Rilis | Commit, pull request ke `development`, tombol Siapkan rilis staging, lalu pull request ke `staging` | Ryal, dipandu |
| C. Uji | Mencoba [uji-staging-tahap-10.md](../pengujian/uji-staging-tahap-10.md) di HP asli dan web | Ryal |

#### Hasil Bagian A (29 Desember 2026): selesai, menunggu Ryal commit

**Tes goyah.** Tes goyah adalah tes yang kadang lulus dan kadang gagal padahal kodenya sama. Penyebabnya ada di tesnya, bukan di aplikasi. Kode aplikasi tidak diubah.

| Tes (di `test/tugas_test.dart`) | Penyebab | Perbaikan |
| --- | --- | --- |
| perubahan langsung terlihat tanpa jaringan (yang gagal sekali di 10.5) | Menunggu 0,1 detik lalu menganggap data sudah terbaca. Di komputer sibuk, dua perubahan tergabung jadi satu kabar | Menunggu kabarnya benar-benar datang sebelum membuat perubahan berikutnya |
| daftar tugas membawa hitungan sub-tugasnya | Sama | Sama |
| fokus (mengikuti urutan pilihan) | Menganggap urutan daftar sama dengan urutan dibuat. Dua tugas bisa tercatat pada waktu yang persis sama, lalu urutannya acak | Memakai ID tugas yang baru dibuat |
| dua tes kabar offline | Batas waktunya hanya 0,2 sampai 0,3 detik | Batasnya jadi 2 detik |

Bukti: sebelum dibetulkan, tes fokus gagal 2 dari 10 kali jalan biasa. Dengan komputer lambat yang ditiru, tes pertama, fokus, dan dua tes offline gagal. Sesudah dibetulkan, seluruh tes basis data diulang saat komputer sibuk (1.520 kali jalan) dan semuanya lulus.

**Cek lengkap**, sama seperti di GitHub: format dan analyze bersih, 408 tes aplikasi lulus, 25 tes database lulus (data lokal tidak berubah), dan `pubspec.lock` sesuai.

**Build rilis** (versi yang dipasang pengguna) dengan pengaturan staging: web berhasil, APK berhasil (68 MB). Di laptop APK-nya ditandatangani dengan kunci uji, jadi tidak dipasang ke emulator. APK staging yang asli dibuat GitHub.

**Dicoba di Chrome** dengan build rilis dan server lokal: home, Masuk, Daftar, masuk dengan Akun B, Hari Ini, Weekly, Questline (daftarnya masih kosong, jadi Detail Questline tidak dibuka), Karakter, dan keluar. Tidak ada error di console (catatan error browser).

**Yang diubah rilis ini di server staging:** satu berkas perubahan database (`20261228000000_tahap_10.sql`), hanya menambah kolom dan pilihan petunjuk. Data lama tidak diubah. Aturan sinkronisasi tidak berubah.

Belum diuji: HP asli, server staging, dan hasil cek di komputer GitHub.

### 10.7 Notifikasi pengingat (hanya Android)

Disetujui Ryal, 29 Desember 2026. **Selesai dibuat dan diuji di emulator, belum diuji di HP asli.**

Yang dibuat:

1. Tiga pengingat: rencana pagi (07.00), Daily Quest (20.00), dan Review Minggu (Minggu 18.00), dengan teks yang sudah disetujui, bahasa Indonesia dan Inggris.
2. Halaman Izin Pengingat (25) dan pengaturan Notifikasi (17-4) di Karakter.
3. Jadwal dibuat untuk 14 hari ke depan, dan disusun ulang setiap ada perubahan: tugas selesai, fokus dipilih, review dikerjakan, pengaturan atau bahasa diganti, dan aplikasi dibuka lagi.
4. Pengingat hanya ada selama masuk akun. Keluar akun membatalkan semuanya. Pengaturannya disimpan di HP, tidak ikut ke akun.

Paket tambahan (paket adalah kode siap pakai, semuanya gratis): `flutter_local_notifications` 22, `timezone`, dan `flutter_timezone`. Versi 22 dipilih karena versi 23 meminta perangkat bangun Android yang lebih baru dari yang dipakai proyek.

Cara aplikasi memahami "sudah dikerjakan":

- **Rencana sudah dibuat** kalau hari itu sudah ada tugas fokus, atau Rencanakan Hari Ini sudah diselesaikan di HP itu.
- **Daily Quest selesai** kalau 3 tugas sudah selesai hari itu.
- **Review tidak diingatkan** untuk akun yang terlalu baru untuk punya Review.

Ketukan pada notifikasi tidak memindahkan halaman kalau sedang ada lembar atau kotak dialog terbuka, atau sedang membuat questline, supaya isian tidak hilang.

**Wajib ditinjau sebelum terbit di Play Store:** aplikasi memakai izin `USE_EXACT_ALARM` supaya pengingat tepat waktu. Play Store hanya mengizinkannya untuk jenis aplikasi tertentu (alarm dan kalender). Untuk APK yang dibagikan langsung, tidak ada masalah.

Sudah diuji:

- 437 tes lulus (29 di antaranya tes pengingat), web dan APK rilis berhasil dibuild.
- Di emulator: izin (diizinkan dan ditolak), ketiga notifikasi muncul tepat waktu, ketukan saat aplikasi tertutup dan di latar belakang, yang sudah selesai tidak diingatkan, dan jadwal tetap ada setelah emulator dinyalakan ulang. Review Minggu diuji dengan memajukan jam emulator sebentar, lalu dikembalikan.

Belum diuji: HP asli (penghemat baterai, restart, dan menunggu semalaman), server staging, dan hasil cek di komputer GitHub. Daftarnya ada di [uji-notifikasi.md](../pengujian/uji-notifikasi.md).

### 10.8 Perkenalan dan petunjuk

1. Lima halaman perkenalan beserta animasinya (Android).
2. Halaman Selamat Datang setelah mendaftar.
3. Splash screen saat aplikasi dibuka.
4. Tujuh petunjuk pertama kali, dan baris Petunjuk di Pengaturan untuk mengulangnya.

**Disetujui Ryal 29 Desember 2026 pukul 10.41.** Dibagi dua: Bagian A (nomor 1 sampai 3) dan Bagian B (nomor 4).

**Bagian A selesai 29 Desember 2026** (belum dirilis):

- Splash screen di Android dan web, terang dan gelap, sekitar 1 detik.
- Perkenalan lima halaman di Android untuk pemasangan baru, lalu Izin Pengingat, lalu Daftar atau Masuk. Aturan sementara Izin Pengingat untuk yang belum punya akun sudah dihapus.
- Selamat Datang di HP dan web, sekali sesudah mendaftar.
- Sakelar uji khusus debug: `--dart-define=AWAL=perkenalan` atau `AWAL=selamat`. Di versi rilis diabaikan.
- Perbaikan dari 10.9: balon easter egg di header sekarang dipotong di tepi header, jadi tidak lagi menimpa isi halaman.
- Hasil: 508 tes aplikasi lulus, pemeriksaan kode dan format bersih, web dan APK rilis berhasil dibuild. Dicoba di emulator dan Chrome, terang dan gelap.
- Waktu buka dari nol di emulator (versi rilis): sebelum sekitar 3,6 detik, sesudah sekitar 3,4 detik sampai gambar pertama. Gambar pertama sekarang adalah splash, jadi isi aplikasi baru terlihat kira-kira 1 detik sesudahnya.
- Belum diuji: HP asli, staging, TalkBack (pembaca layar), Android di bawah versi 12, dan animasi dimatikan di HP (hanya tes otomatis).

**Bagian B selesai 31 Desember 2026** (belum dirilis). Sempat dijeda, lalu dilanjutkan Ryal pada 31 Desember pukul 00.47.

- Tujuh petunjuk pertama kali: Daily Quest, geser untuk menghapus (HP), Questline, Habit, Class, tarik dan lepas, dan tugas Terlewat.
- Tiap petunjuk muncul sekali per akun. Catatannya disimpan di `profiles.seen_hints`, jadi ikut tersinkron antara HP dan web.
- Hanya satu petunjuk dalam satu waktu. Petunjuk menunggu kalau ada panel bawah, dialog, naik level, kartu bonus, easter egg, splash, perkenalan, Izin Pengingat, atau Selamat Datang.
- Ditutup dengan "Mengerti", ketuk bagian gelap, tombol Kembali, atau Esc. Semuanya dihitung sudah dilihat.
- Pengaturan di Karakter punya baris "Petunjuk / Ulangi" untuk memunculkan semuanya lagi.
- Hasil: 524 tes aplikasi lulus (16 di antaranya tes petunjuk yang baru), pemeriksaan kode dan format bersih, web dan APK rilis berhasil dibuild. Dicoba di emulator dan Chrome.
- Tidak ada perubahan database dan tidak ada paket baru.

Yang berbeda dari mockup:

- Bagian yang disorot adalah tampilan asli aplikasi, jadi isinya mengikuti data akunmu, bukan data contoh di gambar.
- Ikon buku untuk Scholar memakai ikon yang sudah ada di aplikasi.
- Di web, petunjuk tugas Terlewat muncul di bawah baris tugas kalau barisnya selebar halaman (di gambar ada di samping kanan).
- Di Android, baris Notifikasi juga berada di antara Tampilan dan Akun, di dekat baris Petunjuk.

Batasan: kalau dua perangkat sama-sama offline lalu menutup petunjuk yang berbeda, catatan salah satunya bisa tertimpa. Akibatnya paling-paling satu petunjuk muncul sekali lagi.

Belum diuji: HP asli, staging, dan TalkBack (pembaca layar).

**Keputusan Ryal (29 Desember, 03.49):** rilis staging berikutnya dilakukan setelah 10.8, sekalian uji total 10.10.

### 10.9 Easter egg Tingle

Isinya, diputuskan Ryal pada 29 Desember 2026 (desain disetujui 29 Desember pukul 03.43 WIB, pengodean disetujui pukul 03.48 WIB):

1. Balon Peta Tersesat.
2. Siluet hijau.
3. Gelar "Sahabat Peta" yang menetap di akun ([rinciannya](gelar-sahabat-peta.md)). Tempatnya di layar Karakter, di dekat nama.
4. Kedua easter egg muncul di HP dan web. Gambarnya di `mockup-hi-fi/easter-egg/`, dan aturannya di [tema-ui.md](../rancangan-aplikasi/tema-ui.md), bagian Easter egg.

Kalau 10.9 dilepas karena waktunya mepet, gelarnya ikut dilepas.

**Hasil uji (29 Desember 2026): selesai, menunggu Ryal mencoba dan commit.**

- Database lokal: kolom `map_friend_at` di `profiles` (migration `20261229000000_sahabat_peta.sql`). 30 dari 30 tes database lulus.
- 476 tes aplikasi lulus. Pemeriksaan kode dan format bersih. Web dan APK release berhasil dibuild.
- Emulator (Akun A): balon di Hari Ini, daftar Questline, Habit, dan Karakter. Kartu dan gelar. Siluet di Hari Ini, Weekly, dan Habit. Tema gelap. Balon diketuk saat offline lalu tersinkron saat online.
- Chrome tanpa jendela (Akun B dan A): balon di kelima tab, lebar 1280, 1920, dan sempit, terang dan gelap. Kartu, gelar, dan siluet. Gelar yang didapat di emulator tampil di web.
- Belum diuji: HP asli dan staging. Daftarnya di [uji-easter-egg.md](../pengujian/uji-easter-egg.md).

Yang berbeda dari gambar:

- Di HP asli, titik henti pada gambar (y 34) jatuh di balik bar status. Balon berhenti di ruang kosong header, di sebelah judul.
- Kalau header penuh (misalnya huruf sangat besar), balon berhenti sedikit di bawah header.
- Balon yang dibiarkan menunggu 10 detik, lalu melayang pergi. Lamanya sebelumnya belum ditentukan.
- Siluet di HP dilewati kalau isi halaman sampai ke menu bawah. Di tab Karakter hampir selalu begitu.

### 10.10 Uji penuh dan rilis staging

1. Semua syarat di [pengujian-aplikasi.md](../pengujian/pengujian-aplikasi.md): sembilan alur, kecepatan di HP asli, 500 tugas, HP kecil dan huruf besar, dua bahasa, tema gelap, offline, dan dua akun.
2. Ryal merilis ke staging, lalu mencoba di HP asli.

## Kalau waktunya mepet

Dilepas berurutan dari atas:

| Urutan | Yang dilepas | Akibatnya |
| --- | --- | --- |
| 1 | Easter egg Tingle | Gelar "Sahabat Peta" ikut tidak ada. Fungsi lain tidak hilang |
| 2 | Halaman home web | Web langsung membuka layar Masuk, seperti sekarang |
| 3 | Animasi perkenalan dan header mengecil di halaman lain | Tampilan diam, fungsi sama |
| 4 | Detail Questline dan daftar questline versi baru | Tetap memakai tampilan sekarang |
| 5 | Pemilih tanggal baru dan petunjuk pertama kali | Tetap memakai pemilih sekarang, tanpa penjelasan |
| 6 | Notifikasi pengingat | Pindah ke versi sesudah 1.0.0 |

**Tidak dilepas:** tugas Terlewat, uji penuh, dan rilisnya.

Kalau sampai 31 Desember langkah 10.3 belum selesai, urutan ini dibicarakan lagi. Easter egg dan home web juga tidak dikerjakan kalau 10.10 terancam mundur.

## Di luar tahap 10

- Hapus otomatis tugas lama, ditunda sampai tahap 10 selesai ([rinciannya](hapus-otomatis-tugas-lama.md)).

## Sudah diputuskan Ryal (28 Desember 2026)

- Halaman home web dikerjakan di 10.5.
- Easter egg tetap terakhir sebelum uji penuh.
- Ada rilis dan uji staging setelah 10.5.
- Dua petunjuk baru (tarik dan lepas, tugas Terlewat) disetujui, termasuk waktu munculnya.
- Daftar yang boleh dilepas disetujui.

## Hal yang belum masuk rencana

| No | Hal | Kenapa penting | Usulan |
| --- | --- | --- | --- |
| 1 | Alur rilis production belum ada. Branch `main` masih kosong, dan proyek Supabase, PowerSync, serta Firebase untuk production belum dibuat | Rilis 5 Januari tidak bisa jalan tanpa ini | Siapkan 2 Januari, jangan menunggu 5 Januari |
| 2 | Server gratis berhenti kalau sepi. [Supabase](https://supabase.com/docs/guides/platform/free-project-pausing) menjeda proyek yang sepi selama 7 hari, dan [PowerSync](https://powersync.com/pricing) menonaktifkan setelah 1 minggu tidak dipakai | Kalau dosen menilai berminggu-minggu kemudian, daftar, masuk, dan sinkron bisa gagal | Ryal membuka aplikasinya beberapa hari sekali sampai nilai keluar, dan membaca email peringatan |
| 3 | Syarat pengumpulan dari dosen belum tercatat | Belum jelas apakah cukup APK, perlu laporan, atau demo | Ryal menanyakan atau menuliskannya |
| 4 | Notifikasi (10.7) baru dirilis ke staging di 10.10 | Penundaan oleh HP hanya bisa diuji di HP asli, dan waktunya tinggal 1 hari | Tambah satu rilis staging kecil setelah 10.7 |
| 5 | Uji oleh 3 sampai 5 teman ada di rencana pengujian, belum ada di rencana ini | Termasuk ukuran lolos | Dilakukan setelah 10.6 |
| 6 | Akun demo untuk dosen | Akun baru belum bisa mencoba Review Minggu | Buat akun demo sebelum hari Minggu, 3 Januari |

Jadwalnya masih muat, tetapi cadangannya hanya 6 Januari. Yang paling menentukan adalah seberapa cepat tiap langkah bisa dicoba dan di-commit.

## Dua hal kecil dari tahap 9 yang belum dijawab

Sudah diputuskan Ryal pada 28 Desember 2026 dan dikerjakan di 10.5 Bagian A (U5 dan U6).

1. Di web selebar HP, tulisan "Semua tersimpan" disembunyikan kecuali saat offline?
2. Saat naik level, angka XP langsung berubah sementara garisnya masih bergerak (kurang dari 1 detik). Mau dirapikan?
