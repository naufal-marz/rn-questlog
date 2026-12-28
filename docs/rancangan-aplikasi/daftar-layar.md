# Daftar Layar

Status: **disetujui Ryal** (23 Desember 2026), lalu disesuaikan dengan mockup hi-fi yang disetujui pada 24 Desember 2026.

Dokumen ini menjawab "layar apa saja yang ada dan apa isinya". Cara pengguna berpindah antar layar ada di [alur-pengguna.md](alur-pengguna.md). Fiturnya mengacu pada [fitur.md](fitur.md). Gambar tampilan akhirnya ada di [mockup-hi-fi.md](mockup-hi-fi.md).

## Ringkasan

Ada **25 layar**. Nomornya sama di wireframe dan mockup, jadi saat memberi masukan cukup sebut, misalnya, "layar 9". Angka tambahan seperti 17-2 berarti bagian atau keadaan lain dari layar 17.

| Bagian | Layar |
| --- | --- |
| Awal | 24 Perkenalan Aplikasi, 25 Izin Pengingat, 1 Masuk, 2 Daftar, 3 Selamat Datang |
| Tab Hari Ini | **4 Hari Ini**, 5 Rencanakan Hari Ini, 6 Template Quest, 7 Cari dan Filter |
| Tab Weekly | **8 Minggu**, 9 Rencanakan Minggu, 10 Review Minggu, **11 Questline**, 12 Buat Questline, 13 Detail Questline |
| Tab Habit | **14 Habit**, 15 Tambah/Ubah Habit, 16 Detail Habit |
| Tab Karakter | **17 Karakter**, 18 Pilih Class, 19 Kategori, 20 Akun dan Sinkronisasi |
| Dipakai di semua tab | 21 Tambah Cepat, 22 Detail Tugas, 23 Naik Level |

Yang dicetak tebal adalah layar yang langsung terlihat saat sebuah tab dibuka. Layar 8 dan 11 berada di tab yang sama, dipilih lewat tombol `Minggu | Questline`.

Perkenalan Aplikasi mendapat nomor 24 karena ditambahkan belakangan, supaya nomor layar lain tidak bergeser. Urutan tampilnya tetap paling awal. Begitu juga Izin Pengingat (25), yang tampil tepat sesudahnya.

Semua layar sudah punya wireframe dan mockup hi-fi, terang dan gelap. Izin Pengingat (25) dan Notifikasi (17-4) langsung digambar sebagai mockup, tanpa wireframe.

Versi web punya satu tampilan tambahan, yaitu [halaman home](#halaman-home-web).

Selain 25 layar itu, ada lima tampilan tanpa nomor: **splash screen** saat aplikasi dibuka, **loading**, **petunjuk pertama kali**, **notifikasi pengingat**, dan dua **easter egg**. Penjelasannya ada di bagian [Tampilan tanpa nomor](#tampilan-tanpa-nomor).

## Empat bentuk layar

| Bentuk | Artinya | Dipakai di |
| --- | --- | --- |
| Layar penuh | Menutupi seluruh layar | 1, 2, 3, 4, 6, 7, 8, 11, 13, 14, 16, 17, 17-3, 19, 20, 24, 25 |
| Panduan langkah | Satu pertanyaan per langkah, dengan tombol Lanjut, Kembali, dan Lewati | 5, 9, 10, 12 |
| Lembar bawah (*bottom sheet*) | Panel yang muncul dari bawah; layar sebelumnya masih terlihat | 15, 17-2, 17-4, 18, 21, 22 |
| Popup | Kotak di tengah layar; bagian lain diredupkan | 13-3 (hapus), 20-3 (keluar), 23 |

## Yang selalu ada

- **Menu bawah** dengan empat tab: Hari Ini, Weekly, Habit, Karakter.
- **Tombol +** di tengah menu bawah, di semua tab. Tombol ini membuka Tambah Cepat (21). Khusus di tab Habit, tombol ini membuka Tambah Habit (15).
- **Ikon cari** di kanan atas tab Hari Ini dan Weekly, membuka Cari dan Filter (7).
- **Tanda offline** kecil di atas, hanya muncul saat tidak ada koneksi. Aplikasi tetap bisa dipakai.
- **Tarik ke bawah** untuk menyinkronkan, di keempat tab serta layar 11 dan 13. Di web gantinya tombol refresh.
- **Tema terang dan gelap.** Susunan layarnya sama, hanya warnanya berbeda.

---

## Awal

### 24. Perkenalan Aplikasi
Layar pertama setelah aplikasi dipasang di Android, sebelum Masuk atau Daftar. Berupa lima halaman yang digeser, masing-masing satu gambar dan satu kalimat:
1. **Selesaikan yang penting:** "Catat tugasmu, pilih fokus hari ini, lalu bereskan satu per satu."
2. **Rencanakan minggumu:** "Bingung mulai dari mana? Kami bantu susun rencananya."
3. **Pecah pekerjaan besar:** "Ubah project besar jadi langkah kecil yang bisa selesai hari ini."
4. **Naik level:** "Selesaikan tugas dan jaga kebiasaan, karaktermu ikut berkembang."
5. **Satu akun, di mana saja:** "Data tersinkron di Android dan web. Tiap akun punya datanya sendiri."

- Baris bawah berisi tombol kiri, lima titik penanda halaman, dan tombol kanan. Halaman juga bisa digeser dengan jari.
- Tombol kiri redup di halaman pertama, tombol kanan redup di halaman terakhir.
- Tombol Lewati di kanan atas, kecuali di halaman terakhir.
- Isi halaman punya animasi masuk dan keluar. Rinciannya di [tema-ui.md](tema-ui.md), bagian Animasi Perkenalan.
- Halaman terakhir berisi dua tombol: **Daftar** (2) dan **Sudah punya akun? Masuk** (1).
- Hanya muncul sekali. Setelah keluar akun, pengguna langsung ke Masuk (1). Di web, pengguna kembali ke halaman home.
- Halaman kelima menampilkan alamat versi web, di antara kalimat dan tombol Daftar.
- Di web tidak ada halaman perkenalan terpisah. Isinya menjadi bagian dari [halaman home](#halaman-home-web).

### 25. Izin Pengingat
Disetujui Ryal, 27 Desember 2026. Hanya di Android, muncul sekali setelah Perkenalan (24) dan sebelum Masuk atau Daftar. Gambarnya `section-a/25-izin-notifikasi`.
- Judul "Mau kami ingatkan?" dan daftar ketiga pengingat beserta jamnya.
- **Nyalakan pengingat:** membuka kotak izin bawaan Android.
- **Nanti saja:** lanjut tanpa pengingat. Bisa dinyalakan kapan saja di Pengaturan, menu Notifikasi (17-4).
- Halaman ini perlu karena Android membatasi berapa kali izin boleh diminta. Pengguna jadi tahu gunanya dulu sebelum menjawab.
- Selama Perkenalan (10.8) belum dibuat: muncul sebelum Masuk untuk pemasangan baru, dan satu kali sesudah aplikasi dibuka untuk yang sudah masuk.

### 1. Masuk
- Email kampus, password, tombol Masuk.
- Tautan ke Daftar (2).
- Pesan jika email atau password salah, atau tidak ada internet.
- Belum ada "Lupa password", karena rilis pertama tidak mengirim email.
- Di HP: header cat air, logo besar, lalu isian. Logonya hanya gambar di Android, dan membuka halaman home di web.
- Di web lebar: logo di panel cat air sebelah kiri, isian di panel sebelah kanan. Tema gelap memakai susunan yang sama dengan warna gelap.

### 2. Daftar
- Nama karakter, email kampus, password, dan konfirmasi password.
- Password minimal 8 karakter, wajib ada huruf dan angka. Syaratnya tertulis samar di dalam kolom, dan muncul sebagai popup jika belum terpenuhi. Rinciannya di [fitur.md](fitur.md), bagian Akun dan data.
- Peringatan singkat: simpan password baik-baik karena belum bisa dipulihkan.
- Di HP: header "Buat Karaktermu" dengan tombol kembali, kartu karakter level 1 yang namanya ikut saat diketik, lalu isian.
- Di web lebar: emblem level 1 dan nama di panel kiri, isian di panel kanan. Tidak ada logo dan tombol kembali; pindah ke Masuk lewat tautan di bawah.

### 3. Selamat Datang
- Muncul sekali setelah mendaftar, satu layar saja.
- Isi: "Kamu mulai sebagai Novice. Selesaikan tugas untuk naik level."
- Dua pilihan: **Rencanakan hari ini** (5) atau **Ambil dari Papan Quest** (6). Bisa dilewati.
- Di Android, ada satu baris kecil di bawahnya: ikon web, "Versi web", dan alamatnya.

## Tab Hari Ini

### 4. Hari Ini
Layar pembuka. Menjawab: "Apa yang harus aku kerjakan sekarang?" Urutan dari atas:
1. Ringkasan karakter. Di HP cukup satu baris pendek: Api semangat (streak) di kiri, level dan Class dengan garis XP tipis di tengah, dan Daily Quest (misalnya 1/3) di kanan. Api dan Daily Quest rata tengah dan agak dekat ke level, tidak menempel ke tepi layar. Warnanya lembut supaya tugas lebih menonjol: Api merah muda pucat (terang `#D98C80`, gelap `#DDA093`), semua angka termasuk angka level abu-abu (`#74797C`, gelap `#B4B8B2`), nama Class emas lembut (`#A48C56`, gelap `#C9B587`), bingkai level `#CDBB90` (gelap `#8C7C56`). Garis XP lebih tipis dan pudar daripada garis cahaya biasa: garis 2 dp dengan kepekatan 55%, titik 60%, dan sinar di sekelilingnya 40%. Angka XP tidak ditulis di sini, hanya di Karakter (17). Baris ini berada di bawah header, dengan jarak yang lapang dan seimbang ke header dan ke panel Fokus, supaya tidak terasa terjepit. Tinggi header tetap seperti layar lain, karena Ryal tidak suka header yang tebal. Tidak ada lagi bingkai level besar, supaya perhatian pengguna langsung ke tugas (permintaan Ryal). Bingkai besar tetap ada di Karakter (17).
2. **Fokus**: maksimal 3 tugas utama. Panelnya paling menonjol di layar ini, tetapi ukuran tulisannya sama dengan tugas biasa.
3. **Terlambat**, hanya muncul jika ada. Terlambat, Tugas lain, dan Habit hari ini berada dalam satu bingkai.
4. **Tugas lain** hari ini.
5. **Habit hari ini**, berupa daftar ke bawah seperti tugas: nama habit di kiri, tombol **+** atau **-** di kanan sesuai tipenya (lihat layar 14). Untuk Ikrar, tombol + tetap di atas dan - di bawah. Selalu paling bawah di bingkai itu. Di HP, tombolnya 68% dari ukuran di tab Habit. Tidak ada tombol "Lihat semua", hanya hitungan seperti "1 dari 2".
6. **Selesai**. Saat tertutup hanya berupa teks "Selesai (1)" dengan panah, tanpa bingkai. Saat dibuka, tugasnya tampil di bingkai abu-abu supaya beda dari tugas yang masih aktif.

- Ikon daftar di kiri atas membuka lagi Rencanakan Hari Ini (5).
- Tugas dari questline diberi label nama questline.
- Tugas yang punya sub-tugas menampilkan hitungan, misalnya "2/5".
- **Sub-tugas (HP):** tugas yang punya sub-tugas memiliki tombol dropdown di sisi kanan. Kalau ditekan, sub-tugasnya tampil di bawah tugas itu dan bisa langsung dicentang.
- **Menghapus tugas (HP):** geser kartu tugas ke kiri sampai mentok, lalu lepas. Bisa juga dari Detail Tugas (22). Tidak ada ikon tempat sampah di kartunya. Setelah dihapus, ada pilihan "Urungkan" beberapa detik.
- **Menciutkan bagian (HP):** ketuk judul Terlambat, Tugas lain, atau Habit hari ini untuk menyembunyikan isinya, dan ketuk lagi untuk menampilkannya. Jumlahnya tetap terlihat. Pilihannya diingat di perangkat.
- **Saat digulir (HP):** baris level menghilang dan header mengecil. Menu bawah tetap di tempatnya.
- **Warna lingkaran tugas** mengikuti prioritas: Tinggi merah muda, Sedang kuning jingga. Rendah dan tanpa prioritas tidak mengubah apa-apa.
- **Saat dicentang**, nama tugas tercoret dengan animasi. Tugas di luar Fokus lalu pindah ke Selesai dengan halus.
- Warna, ukuran, dan lama semua gerakan di atas ada di [tema-ui.md](tema-ui.md), bagian "Gerakan di Hari Ini".
- **Di web**, gaya dan aturannya sama dengan HP. Yang berbeda (25 Desember 2026):
  - Layarnya dibagi **tiga bagian** (ide Ryal). Kiri: menu. Tengah: Fokus, lalu bingkai Terlambat dan Tugas lain, lalu Selesai. Kanan: karakter, lalu bingkai Habit hari ini. Gambarnya: [tampilan biasa](../../mockup-hi-fi/section-b/w04-1-web-hari-ini.png), [Tambah Cepat terbuka](../../mockup-hi-fi/section-b/w21-web-tambah-cepat.png).
  - Karakter di web tampil besar karena ruangnya cukup: nama, Class, lingkaran level, angka XP, hari Api, dan Daily Quest. Gayanya sama dengan halaman Karakter (17), tanpa bingkai. Baris pendek seperti di HP tidak dipakai di sini.
  - Bingkai Tugas dan bingkai Habit **mulai dan berakhir di garis yang sama**. Kalau tugas fokusnya kurang dari tiga, tinggi Fokus tetap sama. Garis atasnya boleh berbeda hanya saat sub-tugas di Fokus dibuka: bingkai Tugas turun, Habit diam.
  - Panel Tambah Cepat dan Detail Tugas muncul memudar **di atas bagian kanan**, dan menutupi karakter serta habit untuk sementara. Bagian tengah tidak bergeser.
  - Kalau tugasnya banyak, **hanya bagian tengah yang digulir**. Karakter dan habit di kanan diam, jadi selalu terlihat ([gambar](../../mockup-hi-fi/section-b/w04-8-web-daftar-panjang.png)).
  - Kalau tugasnya sedikit, atau ada bagian yang diciutkan, tinggi bingkai Tugas tidak menyusut. Garis bawahnya tetap sejajar dengan bingkai Habit ([gambar](../../mockup-hi-fi/section-b/w04-9-web-bagian-diciutkan.png)).
  - Hari Minggu, kedua bingkai sedikit lebih pendek supaya notifikasi review tidak menutupi isinya ([gambar](../../mockup-hi-fi/section-b/w04-12-web-ajakan-minggu.png)).
  - Saat kosong, ajakan "Apa satu hal terpenting hari ini?" mengisi bagian tengah. Kalau habit juga belum ada, bingkai Habit berisi "Belum ada habit" dan tombol Tambah habit ([gambar](../../mockup-hi-fi/section-b/w04-2-web-hari-ini-kosong.png)).
  - Menghapus tugas memakai ikon tempat sampah yang hanya muncul saat mouse berada di atas barisnya, karena di komputer tidak ada geser. Pesan "Tugas dihapus" dengan **Urungkan** tetap sama.
  - Header tetap diam saat digulir, karena sudah tipis.
  - Tugas yang sedang dibuka di panel, atau yang baru ditambahkan, diberi bingkai biru.
- **Hari Minggu**, ada notifikasi mengambang berisi judul "Review minggumu sudah siap!", ajakan "Yuk, lihat performamu minggu ini.", dan tombol kecil "Review" (permintaan Ryal, 25 Desember 2026). Letaknya tepat di atas tombol tambah, dan di web di tengah bawah. Tombol "Review" atau bagian mana pun dari kartunya membuka Review Minggu (10). Tidak ada tanda X: notifikasi ditutup dengan digeser ke kiri atau ke kanan, dan makin pudar selama digeser. Di web, geser dengan mouse. Notifikasinya tidak ikut tergulir, jadi daftar diberi ruang kosong di bawah supaya isi terakhirnya tidak tertutup. Saat pesan "Tugas dihapus" muncul, pesan itu menggantikannya sementara. Gambarnya: [HP](../../mockup-hi-fi/section-b/04-12-ajakan-minggu.png), [saat digeser](../../mockup-hi-fi/section-b/04-12-2-ajakan-minggu-digeser.png), [web](../../mockup-hi-fi/section-b/w04-12-web-ajakan-minggu.png). Aturan kapan munculnya ada di [gamifikasi-habit.md](../plan/gamifikasi-habit.md).
- **Bonus Daily Quest** (disetujui Ryal, 27 Desember 2026): saat tugas ketiga hari itu selesai, muncul kotak kecil berisi "Daily Quest selesai!", kabar Api semangat, misalnya "Api semangatmu jadi 6 hari.", dan "+30 XP". Letaknya di atas tombol tambah, dan di web di tengah bawah. Kotaknya naik sedikit dari bawah, diam 3 detik, lalu memudar sendiri. Tidak ada tombol yang harus ditekan, dan isi halaman tidak bergeser. Gambarnya: [HP](../../mockup-hi-fi/section-b/04-13-bonus-daily-quest.png), [gelap](../../mockup-hi-fi/section-b/gelap/04-13-bonus-daily-quest-gelap.png), [web](../../mockup-hi-fi/section-b/w04-13-web-bonus-daily-quest.png). Kalau pengguna sekaligus naik level, cukup popup Naik Level (23) yang tampil (diputuskan Ryal, 28 Desember 2026).
- **Logo di web** (diputuskan Ryal, 28 Desember 2026): logo di kiri atas membuka Hari Ini. Di Buat Questline yang sudah terisi, ditanya dulu seperti tombol Batal.
- **"Semua tersimpan"** (diputuskan Ryal, 28 Desember 2026): di web selebar HP tidak ditulis. Tombol muat ulang, tulisan offline, dan tulisan menyinkronkan tetap ada.
- **Saat kosong:** "Apa satu hal terpenting hari ini?" dengan tombol Rencanakan Hari Ini dan Ambil dari Papan Quest.

### 5. Rencanakan Hari Ini
Terbuka sendiri saat aplikasi pertama dibuka tiap hari. Tiga langkah:
1. **Bereskan kemarin:** tugas yang belum selesai (kerjakan hari ini, pindah hari, atau hapus) dan Ikrar kemarin yang belum diisi. Langkah ini dilewati jika tidak ada sisa. Di tahap 10, kartu tugas yang tenggatnya sudah lewat mendapat sakelar **Terlewat** di pojok kanan atas. Tombol Hapus tetap ada ([tugas-terlewat.md](../plan/tugas-terlewat.md)).
2. **Pilih tugas hari ini:** dari rencana minggu ini dan yang tenggatnya dekat. Bisa menambah tugas baru.
3. **Pilih fokus:** maksimal 3 tugas. Habit hari ini ditampilkan sebagai pengingat.

Hari Minggu, selama minggu ini belum di-review, ada **baris info** di atas langkah yang pertama terbuka: "Review minggumu sudah siap!", "Boleh sekarang atau nanti malam.", dan tombol "Review" (ide Ryal, 25 Desember 2026). Tombolnya dibuat bergaris saja supaya "Lanjut" tetap menjadi tombol utama. Setelah review selesai, pengguna kembali ke Rencanakan Hari Ini dan baris infonya hilang. Gambarnya: [HP](../../mockup-hi-fi/section-b/05-0-3-info-review-minggu.png), [web](../../mockup-hi-fi/section-b/w05-0-3-web-info-review-minggu.png).

Hari Senin, selama minggu lalu belum di-review atau minggu ini belum punya fokus, ada **halaman pembuka** sebelum langkah pertama (permintaan Ryal, 25 Desember 2026: jangan berupa notifikasi, supaya pengguna tahu langkah ini sebaiknya tidak dilewati). Judulnya "Minggu baru dimulai!", lalu alasan singkat, urutan yang akan dijalani, dan satu tombol besar.

- **Minggu lalu belum di-review:** tombolnya "Mulai review" dan membuka Review Minggu. Kalimatnya memakai jumlah tugas pengguna yang sebenarnya. Gambarnya: [HP](../../mockup-hi-fi/section-b/05-0-ajakan-senin.png), [web](../../mockup-hi-fi/section-b/w05-0-web-ajakan-senin.png).
- **Tidak ada yang perlu di-review, tetapi minggu ini belum punya fokus:** tombolnya "Rencanakan minggu ini" dan membuka Rencanakan Minggu. Gambarnya: [HP](../../mockup-hi-fi/section-b/05-0-2-ajakan-senin-tanpa-review.png), [web](../../mockup-hi-fi/section-b/w05-0-2-web-ajakan-senin-tanpa-review.png).
- **"Nanti saja, langsung ke hari ini"** adalah tautan kecil di bawah tombol. Tautan ini langsung membuka langkah 1, jadi pengguna tidak pernah terkunci.

### 6. Template Quest
- Daftar quest siap pakai, dengan dua jenis paket: **Paket Harian** untuk hari ini dan **Paket Persiapan** untuk beberapa hari.
- Quest bisa dicentang satu per satu, lalu diambil.
- Paket Persiapan meminta tanggal mulai, dan quest-nya tersebar ke hari-hari berikutnya.
- Paket Harian dibuka dari Hari Ini (4), Paket Persiapan dari Minggu (8). Aturannya ada di [fitur.md](fitur.md), bagian Template Quest.

### 7. Cari dan Filter
- Kotak pencarian nama tugas.
- Filter: status, kategori, prioritas, questline.
- **Saat tidak ketemu:** pesan singkat dan tombol hapus filter.

## Tab Weekly

### 8. Minggu
Tampilan barunya untuk tahap 10 ada di [desain-tahap-10.md](desain-tahap-10.md).

Menjawab: "Bagaimana mingguku?"
- Rentang tanggal minggu itu di header, dan pilihan `Minggu | Questline` di bawahnya.
- Ikon daftar di kiri atas membuka Paket Persiapan (6).
- Deretan hari dan tanggal Senin sampai Minggu, dengan tanggal hari ini dilingkari. Digeser ke kiri atau kanan untuk pindah minggu; daftar hari di bawahnya ikut berganti.
- **Fokus minggu ini**, paling banyak 5 dan boleh kosong, beserta kemajuannya. Di web tersusun paling banyak 3 per baris. Kalau kosong, panelnya menulis "Belum ada fokus" dan bisa diketuk untuk memilih.
- Daftar hari Senin sampai Minggu dengan tugasnya.
- **Belum dijadwalkan:** tugas yang direncanakan untuk minggu itu, tetapi harinya belum dipilih (revisi Ryal, 25 Desember 2026, sudah dikodekan).
- Tugas bisa ditekan, ditahan, lalu diseret ke hari lain, juga di HP (revisi Ryal, 25 Desember 2026, sudah dikodekan).
- **Tombol Review** berisi minggu ini di hari Minggu, dan minggu lalu di hari lain. Pengguna baru melihatnya redup sampai hari Minggu pertamanya. Aturan lengkapnya di [gamifikasi-habit.md](../plan/gamifikasi-habit.md), bagian R3.
- Tombol **Rencanakan Minggu** (9) dan **Review** (10). Yang ditonjolkan menyesuaikan waktu.
- **Saat kosong:** ajakan Rencanakan Minggu.

### 9. Rencanakan Minggu
Langkah 2 punya susunan baru untuk tahap 10, di [desain-tahap-10.md](desain-tahap-10.md).

Tiga langkah:
1. **Sisa minggu lalu:** bawa ke minggu ini, simpan ke "Belum dijadwalkan", atau hapus. Dilewati jika Review Minggu sudah membereskannya.
2. **Pilih 0-5 fokus:** "Apa yang harus beres minggu ini?" Fokus bisa berupa tugas atau questline.
3. **Sebar ke hari:** pilih hari untuk setiap tugas. Jumlah tugas per hari terlihat agar tidak menumpuk.

### 10. Review Minggu
Tiga langkah, tanpa grafik:
1. **Yang selesai:** jumlah dan daftar tugas, serta XP yang didapat. Sepanjang hari Minggu ada tulisan "Tugas yang kamu selesaikan sampai malam ini tetap dihitung." di bawah angkanya ([gambar](../../mockup-hi-fi/section-c/10-1-2-yang-selesai-hari-minggu.png)). Mulai Senin tulisannya hilang.
2. **Yang tertunda:** jadwalkan ulang, simpan ke "Belum dijadwalkan", atau hapus. Di tahap 10 ditambah sakelar **Terlewat** di pojok kanan atas kartu, hanya untuk tugas yang tenggatnya sudah lewat. Tombol Hapus tetap ada ([tugas-terlewat.md](../plan/tugas-terlewat.md)).
3. **Rekap habit** menurut tipenya, misalnya "Membaca 5 kali", "Begadang 1 kali", "Minum obat 6 dari 7 hari". Ditutup dengan bonus XP dan tombol **Rencanakan minggu depan** (9).

Kalau minggunya sudah direview, yang tampil hanya ringkasannya (langkah 1) dengan tombol **Selesai**.

### 11. Questline
Di tahap 10, layar 11, 12, dan 13 mendapat ikon questline dan tampilan baru, di [desain-tahap-10.md](desain-tahap-10.md).

- Pilihan `Minggu | Questline` di atas. Tab Weekly mengingat pilihan terakhir.
- Kartu tiap questline: nama, bentuk, tenggat, dan batang kemajuan. Bentuk Bertahap menampilkan langkah berikutnya, bentuk Daftar menampilkan tenggat terdekat.
- Di bawah daftar: questline selesai yang dilipat, dan tombol **Buat Questline** (12).
- **Saat kosong:** contoh singkat dan tombol Buat Questline.

### 12. Buat Questline
Empat langkah, membantu memecah pekerjaan besar:
1. **Tujuan:** "Apa hasil akhirnya?" Isi nama questline, kategori, dan bentuknya: Bertahap atau Daftar.
2. **Tenggat:** boleh dikosongkan.
3. **Milestone** (tahap besar): "Apa saja 2-5 bagian besarnya?"
4. **Tugas kecil** untuk milestone pertama: "Apa langkah pertama yang bisa selesai dalam 1 hari?" Milestone lain boleh diisi nanti.

Untuk bentuk **Daftar**, langkah 3 berisi kelompok bebas, misalnya nama mata kuliah, dan langkah 4 mengisi tugas beserta tenggatnya. Aturan kedua bentuk ada di [fitur.md](fitur.md), bagian Bentuk questline.

### 13. Detail Questline
- Tujuan, tenggat, dan batang kemajuan (tugas selesai dibagi semua tugas).
- **Langkah berikutnya** ditonjolkan, lengkap dengan tombol **Kirim ke minggu ini**.
- Daftar milestone yang bisa dibuka-tutup, berisi tugas yang bisa dicentang. Sub-tugas dibuka lewat Detail Tugas (22).
- Tombol tambah milestone dan tambah tugas.
- Menu: ubah, tandai selesai, hapus.
- Menghapus milestone atau kelompok juga menghapus tugas di dalamnya, setelah popup peringatan (13-3).
- **Bentuk Daftar:** tugas tampil per kelompok beserta tenggatnya. Yang selesai tetap terlihat dan tercoret. Tidak ada Langkah berikutnya dan Kirim ke minggu ini.

## Tab Habit

### 14. Habit
Tiga tipe habit, dibedakan dari tombolnya:

| Tipe | Tombol | Kapan ditekan | Contoh |
| --- | --- | --- | --- |
| **Latihan** | **+** | Saat dilakukan | Membaca, olahraga |
| **Godaan** | **-** | Saat terlanjur dilakukan | Merokok, begadang |
| **Ikrar** | **+** dan **-** | **+** jika dijalankan, **-** jika tidak dilakukan | Minum obat, ibadah |

- Kartu ringkasan hari ini, misalnya "1 dari 4 habit", dan streak terpanjang.
- Deretan Senin sampai Minggu dengan tanda hari yang semua habitnya tercapai.
- Kartu tiap habit: ikon, nama, tombol sesuai tipe, angka streak, dan tanda 7 hari terakhir.
- Tombol - hanya memutus streak. XP tidak berkurang. Aturan lengkapnya ada di [fitur.md](fitur.md), bagian Habit tracker.
- Latihan yang terlewat tidak memunculkan peringatan apa pun.
- Salah tekan bisa dibatalkan dengan menekan tombol yang sama sekali lagi.
- Jika kemarin lupa diisi, ada tombol "Isi kemarin" (maksimal 1 hari ke belakang).
- Tombol + untuk tambah habit (15).
- **Di web**, susunannya sama dengan Hari Ini, yaitu tiga bagian (disetujui Ryal, 25 Desember 2026):
  - Kiri: menu. Tombol besarnya menjadi **Tambah habit** selama tab Habit dibuka. Di tab lain tetap Tambah tugas. Header tidak punya tombol.
  - Tengah: bingkai Latihan, Ikrar, dan Godaan, selalu tersusun ke bawah.
  - Kanan: bingkai **Ringkasan**, berisi progres hari ini, streak terpanjang, dan kalender sebulan. Kalender ini menggantikan deretan Senin sampai Minggu di HP. Tanggal biru berarti semua habit hari itu tercapai. Godaan tidak ikut dihitung.
  - Panel Tambah Habit (15) dan Detail Habit (16) muncul memudar **di atas bagian kanan**, dan menutupi Ringkasan untuk sementara. Bagian tengah tidak bergeser. Ringkasan memudar lebih dulu, lalu panelnya masuk. Lamanya 0,25 detik.
  - Hari pertama, saat belum ada habit: contoh habit ada di kanan, dan petunjuk tiga jenis habit menunjuk ke tombol Tambah habit di menu.
  - Gambarnya: [tampilan biasa](../../mockup-hi-fi/section-e/w14-web-habit.png), [Tambah Habit](../../mockup-hi-fi/section-e/w15-web-tambah-habit.png), [Detail Habit](../../mockup-hi-fi/section-f/w16-web-detail-habit.png), [hari pertama](../../mockup-hi-fi/section-e/w14-2-web-petunjuk-jenis-habit.png).
- **Saat kosong:** beberapa contoh habit yang tinggal dipilih.

### 15. Tambah/Ubah Habit
- Tipe: Latihan, Ikrar, atau Godaan, masing-masing dengan satu kalimat penjelasan.
- Ikon, nama, dan kategori (menentukan class-nya).
- Jadwal (setiap hari atau hari tertentu) hanya untuk Ikrar.

### 16. Detail Habit
- Streak sekarang dan rekor terbaik.
- Kalender bulan ini, berisi tanda + dan - tiap hari.
- Setelah menekan -, pesannya menyemangati, bukan menghakimi.
- Ubah dan hapus.

## Tab Karakter

### 17. Karakter
- Nama dan class di header. Di bawahnya, bingkai level dengan lambang class dan garis XP. Ilustrasi karakter belum dibuat.
- Gelar "Sahabat Peta" di dekat nama, hanya untuk akun yang pernah mengetuk Balon Peta Tersesat (langkah 10.9). Gambar: [HP](../../mockup-hi-fi/easter-egg/gelar-sahabat-peta.png), [web](../../mockup-hi-fi/easter-egg/w-gelar-sahabat-peta.png).
- Empat angka di sekelilingnya: Api semangat, rekornya, jumlah tugas selesai, dan XP menuju level berikutnya.
- Daily Quest hari ini.
- Bagian Pengaturan, berisi semua menu di bawah ini.
- Menu ke Pilih Class (18), Kategori (19), serta Akun dan Sinkronisasi (20).
- Menu **Tampilan** (17-2): lembar bawah kecil untuk memilih tema Ikuti perangkat, Terang, atau Gelap. Rinciannya ada di [tema-ui.md](tema-ui.md).
- Menu **Notifikasi** (17-4), hanya di Android: lembar bawah untuk menyalakan, mematikan, dan mengubah jam tiap pengingat. Berlaku untuk HP itu saja. Isi pengingatnya ada di bagian [Notifikasi pengingat](#notifikasi-pengingat).
- Menu **Petunjuk**: membuat semua petunjuk pertama kali muncul lagi.
- Menu **Tentang Aplikasi** (17-3): logo dengan tebasan pedang, nomor versi, kalimat singkat tentang aplikasi, pembuat (Naufal Marz), alamat versi web, tautan kode sumber di GitHub, dan lisensi komponen.
- Paling bawah, setelah Pengaturan: panel **Lanjutkan di web**, hanya di Android. Isinya alamat versi web dalam satu baris dan tombol Buka. Menekan alamatnya menyalinnya, dan kabarnya memakai pemberitahuan bawaan Android (revisi Ryal, 27 Desember 2026). Tampilannya dibuat kalem. Aturannya ada di bagian [Alamat versi web](#alamat-versi-web).
- Tombol **Keluar** di ujung bawah halaman. Di komputer letaknya di bawah kotak Pengaturan. Aturannya sama dengan tombol di layar 20.
- Garis XP bergerak halus saat XP berubah. Saat naik level, garisnya penuh dulu lalu mulai dari nol. Di HP, gerakannya diputar saat Karakter dibuka.

### 18. Pilih Class
- Empat kartu: Scholar, Warrior, Monk, Druid, dengan kategori tugas masing-masing.
- Keuntungannya ditulis jelas: bonus XP 20% untuk tugas yang kategorinya sesuai.
- Sebelum level 5, kartunya redup dan tombolnya diganti tulisan "Terbuka di level 5". Selama itu class pengguna adalah Novice.
- Class boleh diganti kapan saja.

### 19. Kategori
- Empat kategori bawaan dan kategori buatan sendiri.
- Tambah, ubah, atau hapus kategori buatan sendiri, lalu pasangkan ke salah satu class.

### 20. Akun dan Sinkronisasi
- Nama dan email.
- Status: "Semua tersimpan", "Menyinkronkan", atau "Offline, 3 perubahan menunggu".
- Tombol Keluar. Jika semua sudah tersimpan, muncul pertanyaan "Keluar dari akun?" dengan tombol utama Batal. Jika masih ada perubahan yang menunggu, muncul popup (20-3) "3 perubahan belum tersimpan di server" dengan tombol utama Batal dan pilihan "Tetap keluar dan buang perubahan".

## Dipakai di semua tab

### 21. Tambah Cepat
- Satu kotak nama tugas, keyboard langsung terbuka.
- Tombol pilihan cepat: hari, tenggat, prioritas (Tanpa, Rendah, Sedang, Tinggi), kategori, kesulitan, questline. Semuanya boleh dilewati.
- Setelah disimpan, kotak tetap terbuka agar bisa menulis tugas berikutnya. Tulisan "(nama tugas) ditambahkan." muncul di tengah.
- Hari terisi otomatis sesuai tempat dibuka: dari Hari Ini berarti hari ini, dari Weekly berarti belum dijadwalkan.

### 22. Detail Tugas
- Nama, catatan, hari dikerjakan, tenggat, prioritas, kesulitan (mudah 10, sedang 25, sulit 50 XP), kategori, questline.
- **Sub-tugas:** daftar langkah kecil di dalam tugas. Bisa ditambah, dicentang, diubah urutannya, dan dihapus.
- Jika semua sub-tugas selesai, aplikasi menawarkan untuk menandai tugasnya selesai.
- Tombol besar di bawah adalah **Simpan**, untuk menutup Detail Tugas (permintaan Ryal). Setiap perubahan sudah tersimpan otomatis, jadi tidak ada pertanyaan "Simpan atau Buang" saat lembarnya ditutup dengan cara lain.
- Lingkaran di kiri judul menandai tugas selesai. Perilakunya sama seperti yang sudah ada di kode. Setelah ditandai selesai, judulnya tercoret dan tombol besar di bawah berubah dari **Simpan** menjadi **Selesai** berwarna putih (warna panel di tema gelap). Tombol itu tetap berfungsi menutup lembar.
- Tombol hapus. Setelah dihapus, ada pilihan "Urungkan" beberapa detik.
- Tahap 10: tombol **Biarkan terlewat** untuk tugas yang tenggatnya sudah lewat, dan **Buka lagi** untuk membatalkannya. Tugas yang terlewat tidak bisa dicentang sebelum dibuka lagi. Aturannya di [tugas-terlewat.md](../plan/tugas-terlewat.md), tampilannya di [desain-tahap-10.md](desain-tahap-10.md).

### 23. Naik Level
- Popup ucapan selamat, level lama dan baru, serta hal baru yang terbuka.
- Di level 5 ada tombol **Pilih Class** (18) dan **Nanti saja**. Di level lain tombolnya **Lanjut**.
- XP biasa cukup muncul sebagai tulisan kecil "+25 XP", tanpa popup, agar tidak mengganggu.

## Tampilan tanpa nomor

### Splash screen
Tampil sebentar setiap aplikasi dibuka: ikon, lalu nama aplikasi dengan tebasan pedang. Rinciannya ada di [logo.md](logo.md).

### Loading
Muncul hanya jika menunggu lebih dari 0,3 detik. Ada tiga bentuk:
- **Layar penuh:** logo dan garis cahaya, saat belum ada halaman yang bisa tampil.
- **Area isi:** tiga permata berputar tanpa tulisan, saat berpindah halaman.
- **Dalam tombol:** tulisan "Sedang memuat" dengan titik bergerak, saat menunggu jawaban server.

Kalau terlalu lama atau gagal, muncul panel dengan tombol **Coba lagi**. Rinciannya di [tema-ui.md](tema-ui.md), bagian Loading.

### Petunjuk pertama kali
Kotak penjelasan dengan panah ke bagian yang dimaksud, sementara bagian lain diredupkan. Masing-masing muncul sekali per akun:

| Petunjuk | Muncul saat |
| --- | --- |
| Daily Quest (04-4) | Satu tugas selesai untuk pertama kali |
| Geser untuk hapus (04-7), hanya di HP | Hari Ini dibuka setelah petunjuk Daily Quest pernah tampil dan ada tugas di sana. Tidak muncul kalau pengguna sudah pernah menghapus dengan menggeser |
| Questline (11-2) | Questline pertama kali dibuka |
| Tiga jenis habit (14-2) | Tab Habit pertama kali dibuka |
| Class (18-2) | Pilih Class pertama kali dibuka |
| Tarik dan lepas (08-3), tahap 10 | HP: pertama kali membuka hari di Weekly yang berisi tugas belum selesai. Web: pertama kali membuka Weekly yang berisi tugas belum selesai. Tidak muncul kalau pengguna sudah pernah menarik tugas |
| Tugas Terlewat (05-4), tahap 10 | Pertama kali ada tugas lewat tenggat di Rencanakan Hari Ini langkah 1, Review Minggu langkah 2, atau Detail Tugas |

Dua petunjuk terakhir beserta waktu munculnya disetujui Ryal, 28 Desember 2026. Semua gambar petunjuk yang terbaru ada di [desain-tahap-10.md](desain-tahap-10.md).

Aturannya ada di [fitur.md](fitur.md), bagian Petunjuk pertama kali.

### Notifikasi pengingat
Disetujui Ryal, 27 Desember 2026. Hanya di Android. Dibuat di langkah 10.7 (29 Desember 2026); cara kerjanya ada di [tahap-10.md](../plan/tahap-10.md).

| Pengingat | Jam awal | Tidak muncul kalau | Saat diketuk |
| --- | --- | --- | --- |
| Rencana pagi | Tiap hari, 07.00 | Rencana hari ini sudah dibuat | Rencanakan Hari Ini (5) |
| Daily Quest | Tiap hari, 20.00 | Daily Quest sudah selesai | Hari Ini (4) |
| Review Minggu | Tiap hari Minggu, 18.00 | Minggu ini sudah di-review | Review Minggu (10) |

**Teksnya.** Judul selalu sama. Rencana pagi dan Review Minggu punya tiga isi, dan setiap kali muncul **dipilih satu secara acak** supaya tidak membosankan.

| Pengingat | Bahasa Indonesia | Bahasa Inggris |
| --- | --- | --- |
| **Rencana pagi**, judul | **Rencanakan harimu** | **Plan your day** |
| Isi 1 | Hindari panik dikejar tenggat sore nanti. | Skip the last-minute deadline panic. |
| Isi 2 | Selesai lebih awal, malammu bisa santai. | Finish early and enjoy a free evening. |
| Isi 3 | Lewati bingung "mulai dari mana" hari ini. | Skip the "where do I even start?" today. |
| **Daily Quest**, judul | **Daily Quest belum selesai** | **Daily Quest not finished yet** |
| Isi | Selesaikan sebelum hari berganti untuk bonus +30 XP. | Finish it before the day ends for a +30 XP bonus. |
| **Review Minggu**, judul | **Saatnya Review Minggu** | **Time for your weekly review** |
| Isi 1 | Sejauh apa kamu melangkah minggu ini? | How far did you get this week? |
| Isi 2 | Quest mana yang paling membanggakan minggu ini? | Which quest are you proudest of this week? |
| Isi 3 | Penasaran berapa quest yang kamu taklukkan? | Curious how many quests you conquered? |

- Bahasanya mengikuti bahasa HP, sama seperti aplikasinya.
- Bentuk kartunya ditentukan HP (misalnya Samsung). Aplikasi hanya menentukan ikon, warna, judul, dan isi.
- Ikonnya lambang RN Quest Log putih tanpa bingkai segi delapan, di atas biru `#5497C4`.
- **Batasan yang diterima Ryal untuk rilis 1.0.0:** kalau tugas diselesaikan di web dan aplikasi di HP belum dibuka lagi, pengingat di HP bisa tetap muncul. Cara yang mengirim pengingat dari server terlalu besar untuk rilis ini.

Gambarnya: [semua teks](../../mockup-hi-fi/notifikasi/teks-notifikasi.png), [pengaturan (17-4)](../../mockup-hi-fi/section-e/17-4-notifikasi.png), dan [izin pengingat (25)](../../mockup-hi-fi/section-a/25-izin-notifikasi.png).

### Easter egg
Kejutan kecil yang jarang muncul dan tidak memberi XP. Dikerjakan paling akhir.
- **Siluet hijau:** mengintip dari balik menu bawah (di web: dari balik kartu akun di menu samping), lalu bersembunyi lagi.
- **Balon Peta Tersesat:** balon terbang dari pojok kanan atas, di belakang kartu dan tombol, lalu berhenti di header. Kartu "Sahabat Peta" **hanya terbuka jika balonnya diketuk**. Jika dibiarkan, balon pergi sendiri.

Aturan lengkapnya ada di [tema-ui.md](tema-ui.md), bagian Easter egg.

Keduanya muncul di HP dan web, dan bisa muncul di kelima tab (4, 8, 11, 14, 17). Orang yang mengetuk balon mendapat gelar "Sahabat Peta", yang tertulis di dekat nama di Karakter (17) dan menetap di akun ([rinciannya](../plan/gelar-sahabat-peta.md)). Dikerjakan di langkah 10.9.

---

## Tampilan di web

Layarnya sama, hanya susunannya menyesuaikan:
- Menu bawah pindah ke sisi kiri, dan bisa diperkecil jadi ikon saja.
- Panel Tambah Cepat di kanan tertutup dengan tombol Esc atau klik di area kosong (klik area kosong: revisi Ryal, 25 Desember 2026, sudah dikodekan).
- Lembar bawah menjadi panel di sisi kanan. Saat panel terbuka, isi di sebelah kirinya menyempit dan tetap bisa dipakai. Saat ditutup, isinya melebar lagi. Pengecualian: di Hari Ini (4) dan Habit (14), panel menutupi bagian kanan, jadi tidak ada yang menyempit.
- Panduan langkah (5, 9, 10, 12) memakai layar penuh tanpa menu kiri, dan isinya dibagi dua kolom.
- Rencanakan Hari Ini (5) dibuka lagi lewat tombol di header Hari Ini, menggantikan ikon daftar di HP.
- Di Tambah Cepat (21), tugas bisa disimpan dengan tombol Enter.
- Di Weekly (8) dan Rencanakan Minggu (9), tugas bisa ditarik ke harinya. Cara HP tetap berlaku: klik tugas, lalu klik harinya.
- Layar Minggu (8) menampilkan tujuh hari berdampingan.
- Tombol Buat Questline (11) ada di header. Untuk habit, tombol besar di menu kiri berubah menjadi Tambah habit selama tab Habit (14) dibuka.
- Detail Questline (13) menampilkan milestone atau kelompok sebagai kolom berdampingan, jadi semua tugasnya langsung terlihat.
- Habit (14) dibagi tiga bagian: menu, daftar habit, dan Ringkasan. Rinciannya ada di layar 14.
- Karakter (17) terbagi dua: karakter dan Daily Quest di kiri, Pengaturan di kanan. Nama dan Class tampil besar di atas lingkaran level, sebagai pusat halaman, karena keduanya kebanggaan pengguna. Bagian ini tidak diberi bingkai atau kotak sama sekali, supaya terasa tenang. Judul di header cukup "Karakter". Isinya memenuhi layar sampai bawah (permintaan Ryal). Pilihan Tampilan (17-2) terbuka di dalam kotak Pengaturan, dengan tombol kembali, bukan sebagai panel kanan. Dengan begitu tidak ada bagian halaman yang berpindah tempat (permintaan Ryal). Panel Lanjutkan di web tidak ada, karena pengguna sudah di web.
- Tentang Aplikasi (17-3) tidak memuat baris alamat versi web, dengan alasan yang sama.
- Pilih Class (18), Kategori (19), serta Akun dan Sinkronisasi (20) terbuka di dalam kotak Pengaturan, sama seperti Tampilan. Bagian karakter di kiri tidak bergeser.
- Papan Quest (6) menampilkan pilihan quest di kiri, dan ringkasan quest yang dipilih di kanan. Paket Persiapan menampilkan jadwal per hari di kiri, dan kalender untuk memilih hari mulai di kanan.
- Cari (7) memakai kotak pencarian di header. Hasilnya di kiri, dan semua filter langsung terlihat di kanan. Kata yang dicari diberi warna latar.
- Detail Habit (16) terbuka sebagai panel kanan, dan baris habit yang dibuka diberi bingkai biru.
- Selamat Datang (3) terbagi dua seperti Daftar (2), tanpa baris alamat versi web.
- Naik Level (23) dan peringatan Keluar (20) muncul sebagai kotak di tengah layar.
- Saat offline, tanda "Offline" muncul di kanan atas, dan jumlah perubahan yang menunggu tampil di kiri bawah.
- Status sinkron dan tombol refresh selalu terlihat di kiri bawah.
- Masuk (1) dan Daftar (2) terbagi dua: panel cat air di kiri, isian di kanan. Panel kiri memuat logo di Masuk, dan karakter yang sedang dibuat di Daftar.

Gambar utama dibuat untuk HP. Versi web dimulai dari layar 4, 8, dan 13, lalu dilengkapi per section sampai semua layar punya gambarnya. Yang sudah ada tercatat di [mockup-hi-fi.md](mockup-hi-fi.md).

## Halaman home web

Diminta Ryal, 24 Desember 2026. Gambarnya: [tampilan awal](../../mockup-hi-fi/section-a/w00-web-home.png), [halaman lengkap](../../mockup-hi-fi/section-a/w00-web-home-lengkap.png), [saat digulir](../../mockup-hi-fi/section-a/w00-web-home-animasi.gif).

Halaman pertama yang terlihat saat alamat web dibuka dan belum ada akun yang masuk. Kalau akun sudah masuk, web langsung membuka Hari Ini (4). Urutan dari atas:
1. **Header:** logo, Fitur, Tentang, Masuk (1), dan Daftar (2).
2. **Pembuka:** satu kalimat utama, tombol **Mulai gratis** ke Daftar (2), lalu gambar aplikasinya.
3. **Lima isi perkenalan (24)**, disusun ke bawah dan dihubungkan garis cahaya bernomor. Teks dan gambarnya sama dengan versi HP.
4. **Penutup:** ajakan mendaftar, tautan Masuk, nama pembuat, dan kode sumber di GitHub.

- Fitur menggulir halaman ke nomor 3, dan Tentang ke nomor 4. Keduanya tidak membuka halaman baru.
- Jarak antar bagian dibuat rapat: gambar dan teks berselang-seling, sehingga di layar laptop selalu terlihat dua bagian sekaligus.
- Logo di layar Masuk dan Daftar bisa ditekan untuk kembali ke halaman home.
- Alamat web yang tidak dikenal membuka home kalau belum masuk, atau Hari Ini kalau sudah masuk. Tidak ada halaman "Page Not Found".
- Di layar selebar HP isinya satu kolom: nomor, judul, teks, lalu gambar. Garis tengahnya tidak ditampilkan.

## Alamat versi web

Disetujui Ryal, 24 Desember 2026. Dosen memberi nilai tambah untuk aplikasi Android dan web yang terhubung, tetapi mungkin hanya meminta berkas APK. Karena itu, alamat web harus mudah ditemukan di dalam aplikasi Android.

- **Tempatnya:** Perkenalan halaman kelima (24), Selamat Datang (3), Karakter (17), dan Tentang Aplikasi (17-3).
- **Alamatnya selalu ditulis**, bukan hanya tombol, supaya bisa diketik di laptop.
- **Alamat di mockup:** `rn-questlog.web.app`. Ini rencana alamat versi rilis, dan baru pasti saat proyek Firebase-nya dibuat. Lihat [environment.md](../plan/environment.md).
- **APK harus menampilkan web yang memakai database yang sama.** APK staging menampilkan alamat staging, dan APK rilis menampilkan alamat rilis. Kalau tertukar, data di HP tidak muncul di web.

## Keputusan Ryal (23 Desember 2026)

- Tugas punya dua tanggal: *hari dikerjakan* dan *tenggat*.
- Class boleh diganti. Pemilihannya di level 5.
- Sub-tugas masuk rilis pertama.
- Habit memakai tiga tipe: Latihan (+), Godaan (-), dan Ikrar (+ dan -). Ini menggantikan rancangan "hari ini bersih" dan tombol "Kambuh".
- Di Android, perkenalan aplikasi muncul sebelum Masuk atau Daftar.
- Tombol - hanya memutus streak, tanpa mengurangi XP.
- Sub-tugas tidak memberi XP sendiri. XP diberikan saat tugas utamanya selesai.
- Susunan questline: questline, milestone, tugas, lalu sub-tugas. Ada batang kemajuan, tanpa bagan jadwal. Review mingguan berupa daftar dan angka, tanpa grafik.
- Tambah Cepat: ketik judul, lalu pilih hari dan kategori lewat tombol. Mengenali ketikan seperti "rapat besok" ditunda.

## Anggapan yang dipakai

Hal kecil yang belum dibahas khusus. Ryal boleh mengoreksinya kapan saja.

- Sub-tugas hanya satu tingkat; sub-tugas tidak bisa punya sub-tugas lagi.
- Kemajuan questline dihitung dari tugas, bukan dari sub-tugas.
- Setiap habit dicatat sekali sehari, karena habit berbasis jumlah ditunda.
