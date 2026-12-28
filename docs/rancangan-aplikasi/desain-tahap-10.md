# Desain tahap 10

Kumpulan keputusan desain Ryal untuk tahap 10, 27 dan 28 Desember 2026. Belum ada kode yang dibuat. Kodenya dikerjakan setelah rencana tahap 10 disetujui.

Semua gambarnya ada di [mockup-hi-fi/tahap-10](../../mockup-hi-fi/tahap-10), versi gelapnya di folder `gelap/` di dalamnya. **Kalau berbeda dengan gambar lama di `section-b` sampai `section-f`, yang diikuti adalah gambar tahap 10.** Sebagian contoh teksnya berbahasa Inggris atas permintaan Ryal. Aplikasinya tetap dua bahasa.

## Ringkasan

| Bagian | Yang diputuskan | HP | Web |
| --- | --- | --- | --- |
| Ikon questline | Pengguna memilih ikon untuk tiap questline | [Pilih ikon](../../mockup-hi-fi/tahap-10/12-1-ikon-questline.png), [Hari Ini](../../mockup-hi-fi/tahap-10/04-hari-ini-ikon-questline.png), [daftar](../../mockup-hi-fi/tahap-10/11-questline.png) | [Pilih ikon](../../mockup-hi-fi/tahap-10/w12-1-web-ikon-questline.png), [Hari Ini](../../mockup-hi-fi/tahap-10/w04-web-hari-ini-ikon-questline.png), [daftar](../../mockup-hi-fi/tahap-10/w11-web-questline.png) |
| Buat Questline langkah 4 | Nama kelompok tetap di tempatnya, yang sedang diisi disorot | [Gambar](../../mockup-hi-fi/tahap-10/12-4b-tugas-per-kelompok.png) | [Gambar](../../mockup-hi-fi/tahap-10/w12-4b-web-tugas-per-kelompok.png) |
| Pemilih tanggal | Kalender dengan gaya aplikasi sendiri | [Gambar](../../mockup-hi-fi/tahap-10/21-3-pemilih-tanggal.png) | [Gambar](../../mockup-hi-fi/tahap-10/w12-5-web-pemilih-tanggal.png) |
| Rencanakan Minggu langkah 2 | Questline dipisah dari tugas lain | [Atas](../../mockup-hi-fi/tahap-10/09-2-pilih-fokus-atas.png), [bawah](../../mockup-hi-fi/tahap-10/09-2-pilih-fokus-bawah.png) | [Gambar](../../mockup-hi-fi/tahap-10/w09-2-web-pilih-fokus.png) |
| Weekly dan Fokus Minggu Ini | Panel fokus lebih terlihat, hari yang lewat diringkas dan bisa dibuka | [Gambar](../../mockup-hi-fi/tahap-10/08-weekly.png) | [Gambar](../../mockup-hi-fi/tahap-10/w08-web-weekly.png), [hari lewat dibuka](../../mockup-hi-fi/tahap-10/w08-5-web-hari-lewat-terbuka.png) |
| Detail Questline | Garis perjalanan menuju hasil akhir | [Bertahap](../../mockup-hi-fi/tahap-10/13-detail-bertahap.png), [Daftar](../../mockup-hi-fi/tahap-10/13-2-detail-daftar.png) | [Bertahap](../../mockup-hi-fi/tahap-10/w13-web-detail-bertahap.png), [Daftar](../../mockup-hi-fi/tahap-10/w13-2-web-detail-daftar.png) |
| Tugas Terlewat (Missed) | Tampilannya di semua layar | Lihat di bawah | Lihat di bawah |
| Petunjuk pertama kali | Dua petunjuk baru: tarik dan lepas, serta tugas Terlewat | Lihat di bawah | Lihat di bawah |
| Header mengecil | Berlaku di semua halaman HP yang bisa digulir | [Gambar](../../mockup-hi-fi/tahap-10/00-header-mengecil.png) | - |

## Ikon questline

- Ada 18 ikon garis. Ikon dipilih di sebelah nama questline, di Buat Questline langkah 1.
- Di kartu tugas, ikonnya kecil di dalam segi delapan biru muda, di sisi kanan. Ikon ini menggantikan label nama questline, yang dinilai membuat layar penuh.
- Tampil di Hari Ini, Weekly, Belum dijadwalkan, dan daftar Questline.

## Rencanakan Minggu langkah 2

- Panel **Questline** terpisah. Saat sebuah questline dipilih sebagai fokus, tugas-tugasnya terbuka di bawahnya dan bisa dicentang untuk minggu ini.
- Panel **Tenggat minggu ini** berisi tugas biasa yang tenggatnya jatuh di minggu itu. Yang sudah lewat ditulis merah. Judulnya sama seperti judul lain, hanya titiknya yang kuning.
- Tugas questline yang terlambat atau bertenggat minggu ini cukup dihitung di kartu questline-nya.
- Setelah itu ada **Tugas lain**.

## Pemilih tanggal

- HP: lembar dari bawah. Web: kotak di tengah layar.
- Pilihan cepat: Besok, Jumat ini (web, hilang mulai hari Jumat), Minggu depan (Senin depan), dan "Tanpa ..." kalau tanggalnya boleh kosong.
- Memilih pilihan cepat hanya menyorot tanggalnya. "Tanpa ..." langsung berlaku.
- Hari yang sudah lewat pudar dan tidak bisa dipilih. Tanggal lama yang sudah tersimpan tetap tampil.
- Batal, tombol kembali, Esc, atau ketuk di luar tidak mengubah apa pun.

## Weekly

- **Fokus Minggu Ini:** isi biru pucat, bingkai emas ganda, dan judul di dalam panel. Lebih terlihat daripada sebelumnya, tetapi tidak sekuat Fokus di Hari Ini.
- **Hari yang sudah lewat di web:** hanya tanda dan jumlahnya, misalnya centang "2 done" dan tanda terlewat "1 missed". Nama tugasnya tidak ditampilkan.
- **Hari yang sudah lewat di HP:** kalimat singkat dan angka di kanan, sama seperti hari lain. Tidak ada ikon terlewat di baris itu.
- **Tugas yang belum selesai di hari lewat (web):** tanda segi delapan kosong dan jumlahnya, misalnya "1 not done".

### Membuka hari yang sudah lewat (web)

Disetujui Ryal 28 Desember 2026, menggantikan usulan jendela kecil. Di HP, membuka hari sudah bisa sejak sebelumnya.

- Klik hari yang sudah lewat, lalu kolomnya melebar menjadi kartu dan ringkasannya berganti menjadi daftar tugas hari itu.
- Hanya satu kartu yang terbuka. Membuka hari lain menutup yang sebelumnya. Klik lagi atau tekan X untuk menutup.
- **Urutan tugas:** yang selesai selalu paling atas, lalu yang belum selesai, lalu yang terlewat.
- Kartunya memakai satu garis emas tipis, supaya kartu hari ini tetap paling menonjol. Saat kursor di atas hari yang tertutup, latarnya biru sangat pucat.
- **Gerakannya** 0,3 detik, pelan di awal dan akhir (easeInOut). Ringkasan memudar lebih dulu, lalu daftar tugas muncul. Tanggalnya bergeser dari tengah ke kiri.
- **Perbandingan lebar kolom:** hari lewat yang tertutup 0,7, hari lewat yang terbuka 1,65, hari ini 1,7 (menjadi 1,6 saat ada kartu terbuka), hari lain 1.
- **Jendela sempit** (lebar kalender di bawah sekitar 840, misalnya jendela 1000 dengan menu samping penuh): ikon questline di kolom hari lain disembunyikan selama kartu terbuka, dan judul yang panjang turun ke baris berikutnya.

Gambar: animasi `mockup-hi-fi/tahap-10/w08-9-web-hari-lewat-animasi.gif` (hanya ada di PC, karena berkas GIF tidak ikut Git), [tertutup](../../mockup-hi-fi/tahap-10/w08-4-web-hari-lewat-tertutup.png), [terbuka, ada yang terlewat](../../mockup-hi-fi/tahap-10/w08-5-web-hari-lewat-terbuka.png), [terbuka, ada yang belum selesai](../../mockup-hi-fi/tahap-10/w08-6-web-hari-lewat-belum-selesai.png), [laptop kecil](../../mockup-hi-fi/tahap-10/w08-7-web-hari-lewat-laptop-kecil.png). Versi gelapnya di folder `gelap/`.

## Detail Questline

- Di atas ada garis perjalanan: lingkaran persen di kiri, hasil akhir di kanan.
- **Langkah berikutnya** hanya ada di bentuk Bertahap. **Tenggat terdekat** hanya ada di bentuk Daftar. Keduanya tidak pernah tampil bersamaan. Panelnya bergaya sama dengan Fokus Minggu Ini.
- **HP:** milestone memakai bintang empat sudut dari logo. Terisi berarti selesai, lebih besar dan bercahaya berarti sedang dikerjakan, garis tepi saja berarti belum. Tombol kirimnya selebar panel.
- **Web:** milestone tetap memakai angka. Panel Langkah berikutnya atau Tenggat terdekat selebar isi halaman, tingginya 68.
- **Kartu tugas di web:** yang aktif bergaris krem tipis tanpa biru, seperti di staging. Yang selesai berlatar abu-abu dan tercoret.
- **Menambah milestone atau kelompok** (web dan HP): lewat menu titik tiga di pojok kanan atas halaman, bukan lewat tombol di isi halaman.
- **Milestone kosong di web:** lampu dan tulisannya di tengah ruang yang tersisa.
- **Di bawah angka persen di web** tidak ada tulisan "x dari y". Hitungan per milestone atau kelompok tetap ada.
- **Bentuk Daftar di web:** hitungan selesai, belum, dan terlewat ada di bawah garis, di kiri, sebaris dengan tulisan tujuan.
- **Animasi:** garis, angka persen, dan lingkaran medali bergerak bersama selama 0,8 detik saat tugas dicentang. Tidak ada animasi saat halaman baru dibuka, atau kalau animasi di perangkat dimatikan.
- **Kotak pilih ikon di web:** tetap terbuka setelah memilih, ditutup dengan tombol X, tombol Esc, atau klik di luarnya.

## Tugas Terlewat (Missed)

Aturannya ada di [tugas-terlewat.md](../plan/tugas-terlewat.md). Bagian ini hanya tentang tampilannya.

- Tugas yang **hanya lewat tenggat** tampil seperti sekarang: tulisan merah di bawah atau di kanan judulnya, tanpa tanda lain.
- Tugas yang **Terlewat** diperlakukan seperti tugas selesai: judulnya redup, tetapi **tidak dicoret**. Tulisan "Terlewat" merah, tidak tebal.
- **Ikonnya** lingkaran bergaris merah redup dengan garis pendek di tengah. Lingkarannya tidak diisi putih, jadi mengikuti warna kartunya.
- Kalau kartunya berbingkai, bingkainya merah tipis dan tenang. Di web, kartu Terlewat di questline juga berlatar abu-abu.
- Di Weekly versi web, tandanya mengikuti bentuk centang di atasnya: segi delapan merah muda tanpa garis tepi, dengan garis pendek merah tua.
- Di atas Detail Questline ada jumlahnya, misalnya "1 missed", berwarna merah tua. Ujung garis kemajuannya juga merah.

| Layar | Yang tampil | HP | Web |
| --- | --- | --- | --- |
| Rencanakan Hari Ini, langkah 1 | Sakelar Terlewat di kanan atas tugas | [Gambar](../../mockup-hi-fi/tahap-10/05-1-bereskan-kemarin.png) | [Gambar](../../mockup-hi-fi/tahap-10/w05-1-web-bereskan-kemarin.png) |
| Review Minggu, langkah 2 | Sakelar yang sama. Di web letaknya di kiri tombol, supaya tiap tugas tetap satu baris | [Gambar](../../mockup-hi-fi/tahap-10/10-2-yang-tertunda.png) | [Gambar](../../mockup-hi-fi/tahap-10/w10-2-web-yang-tertunda.png) |
| Detail Tugas, lewat tenggat | Kotak "Can't hand it in anymore?" dengan tombol Biarkan terlewat, tanpa kalimat penjelas | [Gambar](../../mockup-hi-fi/tahap-10/22-3-detail-tugas-lewat-tenggat.png) | [Gambar](../../mockup-hi-fi/tahap-10/w22-3-web-detail-tugas-lewat-tenggat.png) |
| Detail Tugas, sudah terlewat | Kotak bergaris merah tipis dengan tombol Buka lagi | [Gambar](../../mockup-hi-fi/tahap-10/22-4-detail-tugas-terlewat.png) | [Gambar](../../mockup-hi-fi/tahap-10/w22-4-web-detail-tugas-terlewat.png) |
| Cari | Bagian "Terlewat" sendiri, dan pilihan status di filter | [Gambar](../../mockup-hi-fi/tahap-10/07-cari.png) | [Gambar](../../mockup-hi-fi/tahap-10/w07-web-cari.png) |

**Saat sakelar menyala:** judul dan keterangan tugas meredup, tulisan "Terlewat" di sebelah sakelar menjadi merah, dan tombol pindah jadwal (misalnya "Hari ini" dan "Pindah hari") ikut redup dan tidak bisa ditekan. **Hapus tetap bisa ditekan.** Kalau sakelarnya dimatikan, semuanya kembali.

Warnanya:

| Dipakai untuk | Terang | Gelap |
| --- | --- | --- |
| Tulisan "Terlewat" dan jumlahnya | `#9A3A33` | `#DC7263` |
| Ikon lingkaran, dan keterangan yang redup | `#BC827B` | `#B8746B` |
| Bingkai tipis | `#CF9F98` | `#8E564E` |
| Latar kartu selesai dan terlewat di web | `#E6E8E7`, garis `#D2D5D5` | `#2F3633`, garis `#454D49` |
| Segi delapan di Weekly versi web | `#F7E3DF` | `#513630` |

## Petunjuk pertama kali

Ryal meminta petunjuk untuk tarik dan lepas serta tugas Terlewat (28 Desember 2026). Aturannya sama dengan petunjuk yang sudah ada, di [fitur.md](fitur.md): sekali per akun, satu per satu, dan bisa ditutup dengan **Mengerti** atau mengetuk bagian yang redup. Petunjuk lama digambar ulang supaya sesuai dengan tampilan terbaru.

Gambar dan waktu munculnya kedua petunjuk baru **disetujui Ryal, 28 Desember 2026**.

| Petunjuk | Muncul saat | Gambar |
| --- | --- | --- |
| Daily Quest | Satu tugas selesai untuk pertama kali | [HP](../../mockup-hi-fi/tahap-10/petunjuk/04-4-petunjuk-daily-quest.png), [web](../../mockup-hi-fi/tahap-10/petunjuk/w04-4-web-petunjuk-daily-quest.png) |
| Geser untuk hapus | Hari Ini dibuka setelah petunjuk Daily Quest pernah tampil, dan ada tugas di sana. Dilewati kalau sudah pernah menggeser | [HP](../../mockup-hi-fi/tahap-10/petunjuk/04-7-petunjuk-geser-hapus.png) (hanya di HP) |
| Questline | Bagian Questline di Weekly pertama kali dibuka | [HP](../../mockup-hi-fi/tahap-10/petunjuk/11-2-petunjuk-questline.png), [web](../../mockup-hi-fi/tahap-10/petunjuk/w11-2-web-petunjuk-questline.png) |
| Tiga jenis habit | Tab Habit pertama kali dibuka | [HP](../../mockup-hi-fi/tahap-10/petunjuk/14-2-petunjuk-jenis-habit.png), [web](../../mockup-hi-fi/tahap-10/petunjuk/w14-2-web-petunjuk-jenis-habit.png) |
| Class | Pilih Class pertama kali dibuka | [HP](../../mockup-hi-fi/tahap-10/petunjuk/18-2-petunjuk-class.png), [web](../../mockup-hi-fi/tahap-10/petunjuk/w18-2-web-petunjuk-class.png) |
| **Tarik dan lepas** (baru) | HP: pertama kali membuka hari di Weekly yang berisi tugas belum selesai. Web: pertama kali membuka Weekly yang berisi tugas belum selesai. Dilewati kalau sudah pernah menarik tugas | [HP](../../mockup-hi-fi/tahap-10/petunjuk/08-3-petunjuk-tarik-lepas.png), [web](../../mockup-hi-fi/tahap-10/petunjuk/w08-3-web-petunjuk-tarik-lepas.png) |
| **Tugas Terlewat** (baru) | Pertama kali ada tugas lewat tenggat di layar yang punya pilihan Terlewat: Rencanakan Hari Ini langkah 1, Review Minggu langkah 2, atau Detail Tugas, mana yang lebih dulu dibuka | [HP](../../mockup-hi-fi/tahap-10/petunjuk/05-4-petunjuk-tugas-terlewat.png), [web](../../mockup-hi-fi/tahap-10/petunjuk/w05-4-web-petunjuk-tugas-terlewat.png) |

Isi petunjuk baru:

- **Tarik dan lepas, HP:** "Tekan dan tahan tugas, lalu seret ke hari lain. Lepas di Belum dijadwalkan kalau harinya belum pasti."
- **Tarik dan lepas, web:** "Seret tugas ke hari lain. Lepas di Belum dijadwalkan kalau harinya belum pasti."
- **Tugas Terlewat:** "Sudah tidak bisa dikumpulkan? Nyalakan Terlewat. Tugasnya tetap tercatat, tetapi tidak ditanyakan lagi." Di bawahnya: "Berubah pikiran? Matikan saja."

## Permintaan tahap 10 yang tidak perlu gambar baru

Dari pesan Ryal, 27 Desember 2026:

- Tugas questline otomatis mengikuti kategori questline-nya, dan tetap bisa diubah per tugas.
- Tulisan saat Fokus kosong di Hari Ini versi web dibuat tepat di tengah.
- Di Detail Tugas, pilihan hari dikerjakan ditambah "Minggu ini".
- Daftar Questline versi web disamakan dengan mockup: lingkaran persen di kiri dan kolom "Berikutnya" di kanan.
