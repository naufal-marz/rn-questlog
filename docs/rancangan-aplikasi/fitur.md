# Rancangan Fitur

Tahap 2 grandplan. Rancangan fitur selesai didiskusikan (23 Desember 2026); rincian tertentu menyusul. Prioritas mengikuti [tujuan utama](../tujuan-utama.md).

## Sudah diputuskan (23 Desember 2026)

**Arah**
- Sederhana seperti Microsoft To Do, dengan fokus pada tugas hari ini.
- Tambah tugas super cepat seperti Todoist.

**Membantu pengguna menyusun rencana** (detailnya masih dibahas; semuanya diusulkan bisa jalan offline)
1. **Rencanakan Hari Ini:** saat pertama dibuka tiap hari, tampil tugas kemarin yang belum selesai, yang tenggatnya dekat, dan habit hari itu. Pengguna mencentang yang mau dikerjakan.
2. **Pertanyaan pemandu** saat daftar kosong, misalnya "Apa satu hal terpenting hari ini?"
3. **Template Quest:** quest siap pakai untuk pengguna yang bingung atau tidak punya tugas. Rinciannya di bagian Template Quest.

**Tugas** (keputusan Ryal, 23 Desember 2026)
- Tugas punya dua tanggal: hari dikerjakan dan tenggat.
- Tugas bisa punya sub-tugas (langkah kecil di dalam tugas), masuk rilis pertama.
- XP hanya diberikan saat tugas utama selesai, bukan per sub-tugas.
- Tambah Cepat: ketik judul, lalu pilih hari dan kategori lewat tombol. **Ditunda:** mengenali ketikan seperti "rapat besok".
- **Terlewat** (disetujui 28 Desember 2026, dikerjakan di tahap 10): tugas yang tenggatnya sudah lewat dan tidak bisa dikerjakan lagi boleh dibiarkan terlewat. Tugasnya tetap tercatat, tetapi tidak muncul lagi di Hari Ini dan perencanaan. Aturannya di [tugas-terlewat.md](../plan/tugas-terlewat.md).
- Susunan questline: questline, milestone, tugas, lalu sub-tugas. Ada batang kemajuan, tanpa bagan jadwal. Review mingguan berupa daftar dan angka, tanpa grafik.

**Pertama kali dibuka** (diperbarui 24 Desember 2026)
- Di Android: ada perkenalan aplikasi sebelum layar masuk atau daftar.
- Di web: ada halaman home yang juga memuat isi perkenalan itu. Halaman ini tampil selama belum ada akun yang masuk. Rinciannya di [daftar-layar.md](daftar-layar.md), bagian Halaman home web.

## Akun dan data

Keputusan Ryal, 24 Desember 2026.

**Password**
- Minimal 8 karakter, dan wajib ada huruf dan angka.
- Hurufnya boleh besar semua, kecil semua, atau campuran.
- Simbol dan password yang lebih panjang boleh, tetapi tidak wajib.
- Pengguna mengetik password dua kali. Keduanya harus sama.
- Di layar Daftar, syaratnya tertulis samar di kolom password. Jika belum terpenuhi, muncul popup di kolom itu. Aturan simbol dan huruf besar kecil tidak ditampilkan.
- Untuk pengerjaan: aturan ini diperiksa di aplikasi dan juga di Supabase, yang punya pengaturan [panjang minimal dan jenis karakter wajib](https://supabase.com/docs/guides/auth/password-security).

**Sinkronisasi dan data per akun**
- Data yang sama tampil di Android dan web selama memakai akun yang sama.
- Tiap akun hanya bisa melihat dan mengubah datanya sendiri. Data antar pengguna tidak boleh tercampur.
- Kedua hal ini menjadi nilai tambah untuk tugas kuliah, jadi perlu diuji dan ditunjukkan saat demo: satu akun di dua perangkat, lalu dua akun yang berbeda.
- Alamat versi web ditampilkan di empat tempat dalam aplikasi Android, supaya dosen tahu versi web-nya ada walaupun hanya menerima APK. Rinciannya di [daftar-layar.md](daftar-layar.md), bagian Alamat versi web.

## Template Quest

Disetujui Ryal, 24 Desember 2026. Idenya seperti mengambil quest dari papan guild di game RPG. Nuansa visualnya dibuat di tahap Desain UI.

| Jenis | Untuk apa | Contoh | Hasilnya |
| --- | --- | --- | --- |
| Paket Harian | Hari tanpa tugas khusus | Quest Ringan: rapikan meja 10 menit, jalan kaki, baca 5 halaman | Masuk ke tugas hari ini |
| Paket Persiapan | Persiapan beberapa hari | Minggu Ujian, Minggu Deadline, Bersih-bersih Akhir Pekan | Tersebar ke beberapa hari, dihitung dari tanggal mulai |

- Quest boleh diambil satu per satu, tidak harus sepaket. Setelah diambil, quest menjadi tugas biasa yang bisa diubah atau dihapus.
- Quest untuk hari ini ikut dihitung ke Daily Quest (selesaikan 3 tugas), memberi XP, dan menjaga Api semangat.
- Quest Ringan bernilai XP mudah (10). Batas XP harian tetap berlaku.
- Usulan: 4-5 paket di rilis pertama, tersimpan di aplikasi agar bisa dipakai offline.
- Paket Harian dibuka dari Hari Ini, lewat tombol Papan Quest. Paket Persiapan dibuka dari tab Weekly, karena menyangkut beberapa hari (disetujui Ryal).

## Bentuk questline

Nama fitur ini sebelumnya Project, lalu diganti menjadi **Questline** (sama dalam Bahasa Indonesia dan Inggris). Questline adalah kumpulan tugas dengan satu tujuan, sedangkan Quest adalah satu tugas siap ambil.

Disetujui Ryal, 24 Desember 2026. Idenya dari kebiasaan mencatat tugas kuliah dan tenggatnya di grup WhatsApp.

| Bentuk | Isinya | Contoh |
| --- | --- | --- |
| Bertahap | Milestone berurutan, lalu tugas kecil | Skripsi |
| Daftar | Kelompok bebas tanpa urutan, lalu tugas | UAS Semester 5, dikelompokkan per mata kuliah |

- Bentuknya dipilih saat membuat questline.
- Pada bentuk Daftar, tugas yang selesai tetap terlihat dan tercoret, supaya enak di-screenshot untuk dibagikan. Fitur berbagi di dalam aplikasi tidak dibuat.
- Tugas baru di dalam questline otomatis mengikuti kategori questline-nya, dan bisa diubah per tugas. Jadi filter Kuliah di layar Cari menampilkan semua tugas kuliah, baik di dalam maupun di luar questline.
- Kalau kategori questline diganti, tugas di dalamnya yang tanpa kategori atau masih berkategori lama ikut ganti. Tugas yang kategorinya sudah dipilih lain tetap.
- Setiap questline punya ikon (18 pilihan bawaan), dipilih di samping nama saat membuat atau mengubahnya. Kalau tidak dipilih, ikonnya peta. Di kartu tugas (Hari Ini, Weekly, Belum dijadwalkan, dan daftar questline) ikon itu menggantikan tulisan nama questline.
- Tab Weekly mengingat pilihan terakhir (`Minggu` atau `Questline`), supaya daftar tugas cepat dibuka saat musim ujian.

## Petunjuk pertama kali

Disetujui Ryal, 24 Desember 2026. Idenya seperti tutorial di video game: petunjuk singkat muncul tepat saat pengguna pertama kali menyentuh suatu fitur, bukan dijelaskan semua di awal.

**Aturannya**
- Bentuknya kotak petunjuk sederhana. Layar meredup, bagian yang dijelaskan disorot, lalu muncul 1-2 kalimat dan tombol **Mengerti**. Tidak ada tutorial berlangkah-langkah atau maskot.
- Bisa dilewati dengan mengetuk bagian yang redup.
- Hanya muncul sekali per akun, jadi tidak berulang di perangkat lain.
- Bisa diulang lewat baris **Petunjuk** di Pengaturan, layar Karakter (17).

**Petunjuk di rilis pertama** (isi dan waktu munculnya masih usulan)

| Petunjuk | Muncul saat pertama kali | Isi |
| --- | --- | --- |
| Questline | Membuka subtab Questline | "Questline: kumpulan tugas untuk satu tujuan. Pilih Bertahap untuk tahap berurutan, atau Daftar untuk kelompok bebas." |
| Tiga jenis habit | Membuka tab Habit | "Jenisnya menentukan tombol yang kamu tekan," lalu Latihan, Ikrar, dan Godaan beserta tombolnya |
| Daily Quest | Menyelesaikan satu tugas | "Selesaikan 3 tugas hari ini untuk bonus 30 XP dan menjaga Api semangat." |
| Geser untuk hapus (HP) | Membuka Hari Ini setelah petunjuk Daily Quest pernah tampil. Dilewati kalau sudah pernah menggeser | "Geser tugas ke kiri untuk menghapusnya. Salah geser? Ketuk Urungkan yang muncul di bawah." |
| Class | Membuka Pilih Class | "Class memberi bonus XP 20% untuk tugas yang kategorinya sesuai. Boleh diganti kapan saja." |
| Tarik dan lepas (tahap 10) | HP: membuka hari di Weekly yang berisi tugas belum selesai. Web: membuka Weekly yang berisi tugas belum selesai. Dilewati kalau sudah pernah menarik tugas | "Tekan dan tahan tugas, lalu seret ke hari lain. Lepas di Belum dijadwalkan kalau harinya belum pasti." Di web tanpa "tekan dan tahan" |
| Tugas Terlewat (tahap 10) | Ada tugas lewat tenggat di Rencanakan Hari Ini langkah 1, Review Minggu langkah 2, atau Detail Tugas | "Sudah tidak bisa dikumpulkan? Nyalakan Terlewat. Tugasnya tetap tercatat, tetapi tidak ditanyakan lagi." |

- Dua petunjuk terakhir diminta Ryal, 28 Desember 2026. Gambarnya di [desain-tahap-10.md](desain-tahap-10.md), disetujui di hari yang sama.
- Hanya satu petunjuk yang tampil dalam satu waktu.
- Petunjuk yang sudah dilihat dicatat di kolom `seen_hints` pada tabel `profiles`, supaya tidak berulang di perangkat lain. Rinciannya ada di [database.md](database.md).

## Hari dikerjakan "Minggu ini" dan kartu bonus (tahap 10.5)

- Di Detail Tugas, hari dikerjakan bisa diisi "Minggu ini": tugasnya masuk minggu ini tanpa hari tertentu, dan tampil di Belum dijadwalkan.
- Kartu bonus Daily Quest tampil sekali sehari, hanya saat bonusnya benar-benar didapat dari centang di perangkat itu. Kalau sekaligus naik level, cukup popup Naik Level.

## Notifikasi pengingat

Disetujui Ryal, 27 Desember 2026, untuk rilis 1.0.0. Hanya di Android.

- Ada tiga: rencana pagi (07.00), Daily Quest yang belum selesai (20.00), dan Review Minggu (hari Minggu, 18.00).
- Yang sudah dikerjakan tidak diingatkan lagi.
- Jam dan nyala-matinya diatur per HP di Pengaturan, menu Notifikasi.
- Teks, batasan, dan gambarnya ada di [daftar-layar.md](daftar-layar.md#notifikasi-pengingat).

## Bahasa

Disetujui Ryal, 24 Desember 2026.

- Rilis pertama mendukung Bahasa Indonesia dan Inggris, mengikuti bahasa perangkat.
- Jika bahasa perangkat bukan keduanya, aplikasi memakai Bahasa Inggris.
- Teks buatan pengguna, seperti nama tugas dan habit, tidak diterjemahkan.
- Untuk pengerjaan: semua teks aplikasi disimpan di file bahasa sejak awal, tidak ditulis langsung di kode.
- **Ditunda:** pilihan mengganti bahasa di dalam aplikasi.

## Tema terang dan gelap

Ditetapkan Ryal, 24 Desember 2026. Rinciannya ada di [tema-ui.md](tema-ui.md).

- Aplikasi memakai tema Relik Kuno, dengan versi terang (biru) dan gelap (hijau giok).
- Perpindahan tema harus halus, tidak boleh langsung patah.
- Tema diganti lewat menu Tampilan di layar Karakter: Ikuti perangkat (pilihan awal), Terang, atau Gelap. Pilihannya disimpan per perangkat.
- Ada dua easter egg, yaitu siluet hijau dan Balon Peta Tersesat. Keduanya muncul di HP dan web, dan tidak memberi XP. Orang yang mengetuk balon mendapat gelar "Sahabat Peta" (diputuskan 29 Desember 2026, dikerjakan di langkah 10.9).

## Alur utama (disukai Ryal)

- **Rencana Mingguan:** lihat sisa minggu lalu, pilih 0-5 fokus minggu ini (keputusan Ryal, 27 Desember 2026), lalu sebar tugas ke hari-hari.
  - Langkah 2 dibagi tiga kelompok: **Questline**, **Tenggat minggu ini** (termasuk yang sudah lewat tenggat), dan **Tugas lain**. Kelompok yang kosong tidak ditampilkan.
  - Questline yang dipilih jadi fokus membuka daftar tugasnya. Yang dicentang masuk minggu ini tanpa hari, dan yang hilang centangnya keluar dari minggu ini. Perubahan baru disimpan saat menekan Lanjut.
  - Langkah 3 hanya menampilkan tugas questline yang dicentang atau memang sudah ada di minggu itu, bukan semua tugas yang belum punya hari.
  - Di web, hari yang sudah lewat diringkas jadi tanda dan jumlah. Ditekan, kolomnya melebar dan menampilkan tugas hari itu: selesai, belum selesai, lalu terlewat (urutan ditetapkan Ryal, 28 Desember 2026).
- **Harian:** "Rencanakan Hari Ini" mengambil dari rencana minggu itu.
- **Review Mingguan:** yang selesai, yang tertunda (jadwalkan ulang atau hapus), rekap habit, dan bonus XP. Dilakukan di hari Minggu, dan diingatkan lagi hari Senin kalau terlewat. Alurnya ada di [alur-pengguna.md](alur-pengguna.md), Alur 6.
- **Questline:** isi tujuan dan tenggat, dipandu memecah menjadi milestone lalu tugas kecil, dengan progress bar otomatis.
  - **Kirim ke minggu ini** hanya mengirim tugas yang belum punya hari dari milestone yang sedang berjalan. Tugasnya masuk ke Belum dijadwalkan, lalu harinya dipilih di layar Minggu (disetujui Ryal, 24 Desember 2026).
- **Empat tab (disetujui):** Hari Ini, Weekly, Habit, Karakter.
  - Questline ada di dalam tab Weekly, sebagai pilihan `Minggu | Questline`.
  - Tugas questline tetap muncul di Hari Ini dan rencana minggu, dengan label nama questline.
  - Habit dikelola di tab Habit (riwayat dan streak); centang harian juga bisa dari Hari Ini.

## Gamifikasi RPG (rilis pertama)

| Unsur | Aturan |
| --- | --- |
| XP | Sesuai kesulitan tugas: mudah 10, sedang 25, sulit 50. XP dari tugas dan habit dibatasi 200 per hari. |
| Level | Naik seiring XP |
| Daily Quest | Selesaikan 3 tugas, dapat bonus XP |
| Streak (Api semangat) | Jumlah hari beruntun memenuhi Daily Quest |
| Class | Seperti di Final Fantasy atau Bravely Default. Tiap class punya path, dan ada syarat untuk naik kelas. Menggantikan sistem gelar. |

**Ditunda:** HP dan hukuman. Tugas telat hanya tidak dapat bonus.

**Ditunda:** kenaikan class (misalnya Scholar menjadi Sage). Diterapkan di rilis pertama hanya jika masih ada waktu.

### Angka XP dan level (disetujui Ryal, 24 Desember 2026)

| Sumber | XP |
| --- | --- |
| Tugas mudah, sedang, sulit | 10, 25, 50 |
| Daily Quest selesai | 30 |
| Habit (tombol +) | 5 |
| Bonus streak habit hari ke-7 dan ke-30 | 50 dan 200 |
| Review Minggu | 50 |

- **Bonus class** 20% untuk tugas yang kategorinya sesuai class pengguna, menjadi 12, 30, atau 60 XP. Novice tidak mendapat bonus ini.
- **Batas harian** 200 XP berlaku untuk tugas dan habit. Bonus tidak terkena batas. Setelah batas tercapai, tugas tetap tercatat selesai dan dihitung ke Daily Quest, dengan XP 0.
- **Naik level:** level 1 ke 2 butuh 50 XP. Setelah itu 100 dikali level saat ini, misalnya level 4 ke 5 butuh 400 XP.

| Level | Total XP | Perkiraan waktu, dengan 145 XP per hari |
| --- | --- | --- |
| 2 | 50 | Hari pertama |
| 3 | 250 | Hari ke-2 |
| 4 | 550 | Hari ke-4 |
| 5, memilih class | 950 | Hari ke-7 |
| 10 | 4.450 | Sekitar 1 bulan |
| 20 | 18.950 | Sekitar 4 bulan |

## Class

Class dipilih di level 5 dan boleh diganti (disetujui Ryal).

| Class dasar | Kategori tugas | Naik kelas | Lanjutan (nanti) |
| --- | --- | --- | --- |
| Scholar | Kuliah/Belajar | Sage | Archmage |
| Warrior | Kerja | Knight | Paladin |
| Monk | Kesehatan & Diri | Ascetic | Grandmaster |
| Druid | Hobi & Kreativitas (termasuk merawat rumah dan tanaman) | Elder Druid | Archdruid |

Semua pengguna mulai sebagai Novice. Keempat kategori ini menjadi kategori bawaan; kategori buatan sendiri dipasangkan ke salah satu class.

## Habit tracker

Tiga tipe habit (keputusan Ryal, 23 Desember 2026; menggantikan rancangan "hari ini bersih" dan tombol "Kambuh"):

| Tipe | Tombol | Kapan ditekan | Contoh |
| --- | --- | --- | --- |
| Latihan | + | Saat dilakukan | Membaca, olahraga |
| Godaan | - | Saat terlanjur dilakukan | Merokok, begadang |
| Ikrar | + dan - | + jika dijalankan, - jika tidak dilakukan | Minum obat, ibadah |

Nama tipe dipilih Ryal, 24 Desember 2026 (menggantikan Habit Baik, Penting, dan Buruk):

| Indonesia | Inggris | Penjelasan untuk pengguna |
| --- | --- | --- |
| Latihan | Training | Kebiasaan yang ingin diperbanyak |
| Ikrar | Vow | Janji yang ditepati sesuai jadwal |
| Godaan | Temptation | Kebiasaan yang ingin dikurangi |

Streak dan hadiah tiap tipe (disetujui Ryal, 23 Desember 2026):

| Tipe | Streak bertambah | Streak putus | Hadiah |
| --- | --- | --- | --- |
| Latihan | Setiap hari dilakukan | Terlewat; kembali 0 tanpa peringatan atau sanksi | XP kecil |
| Ikrar | Setiap jadwal dipenuhi | Jadwal terlewat, atau tombol - ditekan | XP, ditambah bonus di streak ke-7 dan ke-30 |
| Godaan | Setiap hari tanpa tombol - | Tombol - ditekan | Bonus XP di hari bersih ke-7 dan ke-30 |

- **Satu-satunya sanksi adalah streak putus.** XP tidak dikurangi sebagai hukuman.
- Streak habit terpisah dari streak utama (Api semangat). Api semangat hanya bertambah jika Daily Quest selesai, dan habit tidak memengaruhinya.
- Hari di luar jadwal tidak memutus streak.
- Untuk Godaan, bonus XP hanya menghitung hari saat aplikasi dibuka, supaya hari yang tidak tercatat tidak ikut diberi hadiah.
- Saat streak putus, rekor terbaik tetap disimpan dan pesannya menyemangati.
- Setiap habit masuk ke salah satu dari 4 class, dan habit hari ini muncul di "Rencanakan Hari Ini".
- Kalau lupa mencatat, boleh mengisi maksimal 1 hari ke belakang. Streak baru dianggap putus setelah itu.
- **Ditunda:** habit berbasis jumlah (misalnya minum 8 gelas).

## Masih dibahas

- Syarat kenaikan class (dibahas nanti).
- Progres class lama saat ganti class (dibahas bersama kenaikan class).
