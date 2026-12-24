# Daftar Layar

Status: **disetujui Ryal** (23 Desember 2026). Wireframe mengikuti dokumen ini, dengan rencana gambar di [rencana-wireframe.md](rencana-wireframe.md).

Dokumen ini menjawab "layar apa saja yang ada dan apa isinya". Cara pengguna berpindah antar layar ada di [alur-pengguna.md](alur-pengguna.md). Fiturnya mengacu pada [fitur.md](fitur.md).

## Ringkasan

Ada **24 layar**. Nomornya dipakai terus sampai wireframe, jadi saat memberi masukan cukup sebut, misalnya, "layar 9".

| Bagian | Layar |
| --- | --- |
| Awal | 24 Perkenalan Aplikasi, 1 Masuk, 2 Daftar, 3 Selamat Datang |
| Tab Hari Ini | **4 Hari Ini**, 5 Rencanakan Hari Ini, 6 Template Quest, 7 Cari dan Filter |
| Tab Weekly | **8 Minggu**, 9 Rencanakan Minggu, 10 Review Minggu, **11 Questline**, 12 Buat Questline, 13 Detail Questline |
| Tab Habit | **14 Habit**, 15 Tambah/Ubah Habit, 16 Detail Habit |
| Tab Karakter | **17 Karakter**, 18 Pilih Class, 19 Kategori, 20 Akun dan Sinkronisasi |
| Dipakai di semua tab | 21 Tambah Cepat, 22 Detail Tugas, 23 Naik Level |

Yang dicetak tebal adalah layar yang langsung terlihat saat sebuah tab dibuka. Layar 8 dan 11 berada di tab yang sama, dipilih lewat tombol `Minggu | Questline`.

Perkenalan Aplikasi mendapat nomor 24 karena ditambahkan belakangan, supaya nomor layar lain tidak bergeser. Urutan tampilnya tetap paling awal.

**Digambar lebih dulu (16 layar inti):** 1, 2, 4, 5, 8, 9, 10, 11, 12, 13, 14, 15, 17, 21, 22, 24.

**Menyusul (8 layar pendukung):** 3, 6, 7, 16, 18, 19, 20, 23.

## Empat bentuk layar

| Bentuk | Artinya | Dipakai di |
| --- | --- | --- |
| Layar penuh | Menutupi seluruh layar | 1, 2, 3, 4, 6, 7, 8, 11, 13, 14, 16, 17, 19, 20, 24 |
| Panduan langkah | Satu pertanyaan per langkah, dengan tombol Lanjut, Kembali, dan Lewati | 5, 9, 10, 12 |
| Lembar bawah (*bottom sheet*) | Panel yang muncul dari bawah; layar sebelumnya masih terlihat | 15, 18, 21, 22 |
| Popup | Kotak kecil di tengah layar | 23 |

## Yang selalu ada

- **Menu bawah** dengan empat tab: Hari Ini, Weekly, Habit, Karakter.
- **Tombol +** di semua tab, membuka Tambah Cepat (21). Khusus di tab Habit, tombol ini membuka Tambah Habit (15).
- **Tanda offline** kecil di atas, hanya muncul saat tidak ada koneksi. Aplikasi tetap bisa dipakai.
- **Petunjuk pertama kali:** kotak kecil yang muncul sekali saat pengguna pertama kali menyentuh Questline, Habit, Daily Quest, atau Pilih Class. Aturannya ada di [fitur.md](fitur.md), bagian Petunjuk pertama kali.

---

## Awal

### 24. Perkenalan Aplikasi
Layar pertama setelah aplikasi dipasang di Android, sebelum Masuk atau Daftar. Berupa lima halaman yang digeser, masing-masing satu gambar dan satu kalimat:
1. **Selesaikan yang penting:** "Catat tugasmu, pilih fokus hari ini, lalu bereskan satu per satu."
2. **Rencanakan minggumu:** "Bingung mulai dari mana? Kami bantu susun rencananya."
3. **Pecah pekerjaan besar:** "Ubah project besar jadi langkah kecil yang bisa selesai hari ini."
4. **Naik level:** "Selesaikan tugas dan jaga kebiasaan, karaktermu ikut berkembang."
5. **Satu akun, di mana saja:** "Data tersinkron di Android dan web. Tiap akun punya datanya sendiri."

- Titik penanda halaman, tombol Lanjut, dan tombol Lewati.
- Halaman terakhir berisi dua tombol: **Daftar** (2) dan **Sudah punya akun? Masuk** (1).
- Hanya muncul sekali. Setelah keluar akun, pengguna langsung ke Masuk (1).
- Di web tidak ditampilkan; pengguna langsung ke Masuk (1).

### 1. Masuk
- Email kampus, password, tombol Masuk.
- Tautan ke Daftar (2).
- Pesan jika email atau password salah, atau tidak ada internet.
- Belum ada "Lupa password", karena rilis pertama tidak mengirim email.

### 2. Daftar
- Nama karakter, email kampus, password, dan konfirmasi password.
- Password minimal 8 karakter, wajib ada huruf dan angka. Syaratnya tertulis samar di dalam kolom, dan muncul sebagai popup jika belum terpenuhi. Rinciannya di [fitur.md](fitur.md), bagian Akun dan data.
- Peringatan singkat: simpan password baik-baik karena belum bisa dipulihkan.

### 3. Selamat Datang
- Muncul sekali setelah mendaftar, satu layar saja.
- Isi: "Kamu mulai sebagai Novice. Selesaikan tugas untuk naik level."
- Dua pilihan: **Rencanakan hari ini** (5) atau **Ambil dari Papan Quest** (6). Bisa dilewati.

## Tab Hari Ini

### 4. Hari Ini
Layar pembuka. Menjawab: "Apa yang harus aku kerjakan sekarang?" Urutan dari atas:
1. Ringkasan karakter dalam satu baris: level, batang XP, Api semangat (streak), Daily Quest (misalnya 1/3).
2. **Fokus**: maksimal 3 tugas utama. Panelnya paling menonjol di layar ini.
3. **Terlambat**, hanya muncul jika ada.
4. **Tugas lain** hari ini.
5. **Habit hari ini**, dengan tombol **+** atau **-** sesuai tipenya (lihat layar 14).
6. **Selesai**, terlipat.

- Di pojok atas ada ikon cari (7) dan ikon daftar untuk membuka lagi Rencanakan Hari Ini (5).
- Tugas dari questline diberi label nama questline.
- Tugas yang punya sub-tugas menampilkan hitungan, misalnya "2/5".
- **Saat kosong:** "Apa satu hal terpenting hari ini?" dengan tombol Rencanakan Hari Ini dan Ambil dari Papan Quest.

### 5. Rencanakan Hari Ini
Terbuka sendiri saat aplikasi pertama dibuka tiap hari. Tiga langkah:
1. **Bereskan kemarin:** tugas yang belum selesai (kerjakan hari ini, pindah hari, atau hapus) dan Ikrar kemarin yang belum diisi. Langkah ini dilewati jika tidak ada sisa.
2. **Pilih tugas hari ini:** dari rencana minggu ini dan yang tenggatnya dekat. Bisa menambah tugas baru.
3. **Pilih fokus:** maksimal 3 tugas. Habit hari ini ditampilkan sebagai pengingat.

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
Menjawab: "Bagaimana mingguku?"
- Pilihan `Minggu | Questline` di atas, dan tombol Paket Persiapan (6) di pojok kanan.
- Deretan hari dan tanggal Senin sampai Minggu, dengan tanggal hari ini dilingkari. Digeser ke kiri atau kanan untuk pindah minggu; daftar hari di bawahnya ikut berganti.
- **1-3 fokus minggu ini** beserta kemajuannya.
- Daftar hari Senin sampai Minggu dengan tugasnya.
- **Belum dijadwalkan:** tugas tanpa hari.
- Tombol **Rencanakan Minggu** (9) dan **Review Minggu** (10). Yang ditonjolkan menyesuaikan waktu.
- **Saat kosong:** ajakan Rencanakan Minggu.

### 9. Rencanakan Minggu
Tiga langkah:
1. **Sisa minggu lalu:** bawa ke minggu ini, simpan ke "Belum dijadwalkan", atau hapus. Dilewati jika Review Minggu sudah membereskannya.
2. **Pilih 1-3 fokus:** "Apa yang harus beres minggu ini?" Fokus bisa berupa tugas atau questline.
3. **Sebar ke hari:** pilih hari untuk setiap tugas. Jumlah tugas per hari terlihat agar tidak menumpuk.

### 10. Review Minggu
Tiga langkah, tanpa grafik:
1. **Yang selesai:** jumlah dan daftar tugas, serta XP yang didapat.
2. **Yang tertunda:** jadwalkan ulang, simpan ke "Belum dijadwalkan", atau hapus.
3. **Rekap habit** menurut tipenya, misalnya "Membaca 5 kali", "Begadang 1 kali", "Minum obat 6 dari 7 hari". Ditutup dengan bonus XP dan tombol **Rencanakan minggu depan** (9).

### 11. Questline
- Pilihan `Minggu | Questline` di atas. Tab Weekly mengingat pilihan terakhir.
- Kartu tiap questline: nama, tenggat, batang kemajuan, dan langkah berikutnya.
- Questline selesai dilipat di bawah.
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
- **Langkah berikutnya** ditonjolkan.
- Daftar milestone yang bisa dibuka-tutup, berisi tugas yang bisa dicentang. Sub-tugas dibuka lewat Detail Tugas (22).
- Tombol tambah milestone, tambah tugas, dan **kirim ke minggu ini**.
- Menu: ubah, tandai selesai, hapus.
- Menghapus milestone atau kelompok juga menghapus tugas di dalamnya, setelah popup peringatan.
- **Bentuk Daftar:** tugas tampil per kelompok beserta tenggatnya. Yang selesai tetap terlihat dan tercoret. Tidak ada Langkah berikutnya.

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
- Gambar karakter, nama, class, level, batang XP.
- Api semangat sekarang dan rekornya.
- Daily Quest hari ini.
- Menu ke Pilih Class (18), Kategori (19), serta Akun dan Sinkronisasi (20).
- Menu **Tampilan**: lembar bawah kecil untuk memilih tema Ikuti perangkat, Terang, atau Gelap. Rinciannya ada di [tema-ui.md](tema-ui.md).
- Menu **Petunjuk**: membuat semua petunjuk pertama kali muncul lagi.
- Menu **Tentang Aplikasi** (gambar 17-3): logo dengan tebasan pedang, nomor versi, pembuat, tautan kode sumber, dan lisensi komponen.

### 18. Pilih Class
- Empat kartu: Scholar, Warrior, Monk, Druid, dengan kategori tugas masing-masing.
- Keuntungannya ditulis jelas: bonus XP 20% untuk tugas yang kategorinya sesuai.
- Selama belum waktunya memilih, tampil "Novice" dan syaratnya. Lihat pertanyaan nomor 3 di bawah.

### 19. Kategori
- Empat kategori bawaan dan kategori buatan sendiri.
- Tambah, ubah, atau hapus kategori buatan sendiri, lalu pasangkan ke salah satu class.

### 20. Akun dan Sinkronisasi
- Nama dan email.
- Status: "Semua tersimpan", "Menyinkronkan", atau "Offline, 3 perubahan menunggu".
- Tombol Keluar. Jika semua sudah tersimpan, langsung keluar. Jika masih ada perubahan yang menunggu, muncul popup "3 perubahan belum tersimpan di server" dengan tombol utama Batal dan pilihan "Tetap keluar dan buang perubahan".

## Dipakai di semua tab

### 21. Tambah Cepat
- Satu kotak nama tugas, keyboard langsung terbuka.
- Tombol pilihan cepat: hari, tenggat, kategori, kesulitan, questline. Semuanya boleh dilewati.
- Setelah disimpan, kotak tetap terbuka agar bisa menulis tugas berikutnya.
- Hari terisi otomatis sesuai tempat dibuka: dari Hari Ini berarti hari ini, dari Weekly berarti belum dijadwalkan.

### 22. Detail Tugas
- Nama, catatan, hari dikerjakan, tenggat, prioritas, kesulitan (mudah 10, sedang 25, sulit 50 XP), kategori, questline.
- **Sub-tugas:** daftar langkah kecil di dalam tugas. Bisa ditambah, dicentang, diubah urutannya, dan dihapus.
- Jika semua sub-tugas selesai, aplikasi menawarkan untuk menandai tugasnya selesai.
- Tombol selesai dan hapus. Setelah dihapus, ada pilihan "Urungkan" beberapa detik.

### 23. Naik Level
- Popup ucapan selamat dan level baru.
- XP biasa cukup muncul sebagai tulisan kecil "+25 XP", tanpa popup, agar tidak mengganggu.

---

## Tampilan di web

Layarnya sama, hanya susunannya menyesuaikan:
- Menu bawah pindah ke sisi kiri.
- Lembar bawah menjadi panel di sisi kanan.
- Layar Minggu (8) menampilkan tujuh hari berdampingan.

Wireframe utama dibuat untuk HP. Versi web cukup untuk layar 4, 8, dan 13, karena susunannya paling berbeda.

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
