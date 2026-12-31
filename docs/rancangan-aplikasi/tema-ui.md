# Tema UI: Relik Kuno

Status: **ditetapkan Ryal** (24 Desember 2026) sebagai tema utama, untuk versi terang dan gelap.

Dokumen ini menjelaskan tampilan aplikasi: warna, huruf, bentuk, dan cara berganti tema. Isi tiap layar ada di [daftar-layar.md](daftar-layar.md). Tema lain yang pernah dipertimbangkan ada di [calon-tema-ui.md](calon-tema-ui.md).

## Gambaran singkat

Aplikasi terasa seperti peninggalan kuno yang masih menyala: latar bermotif pusaran, bingkai emas antik, dan garis bercahaya. Suasananya terinspirasi seri The Legend of Zelda, dengan lambang yang digambar sendiri.

- **Tema terang:** gading dan biru.
- **Tema gelap:** arang kehijauan yang lembut dan hijau giok.
- Bentuk dan tata letak kedua tema sama persis. Yang berbeda hanya warnanya.

| Terang | Gelap |
| --- | --- |
| ![Hari Ini terang](../../.eksplorasi-desain-ui/relik-v5-terang-hari-ini.png) | ![Hari Ini gelap](../../.eksplorasi-desain-ui/relik-v5-gelap-hari-ini.png) |
| ![Karakter terang](../../.eksplorasi-desain-ui/relik-v4-terang-karakter.png) | ![Karakter gelap](../../.eksplorasi-desain-ui/relik-v5-gelap-karakter.png) |

Folder `.eksplorasi-desain-ui` tidak ikut ke GitHub, jadi gambar hanya terlihat di komputer Ryal. Angka XP di gambar hanya contoh; aturan yang berlaku ada di [fitur.md](fitur.md).

## Prinsip

- Bersih dan mudah dibaca. Hiasan ada di header, bingkai, dan latar, bukan di sela-sela tugas.
- Datar: tanpa kesan 3D dan tanpa bayangan tebal.
- Warna aksen (biru atau giok) menandai hal yang aktif, bisa ditekan, atau sudah selesai.
- Merah hanya untuk hal yang terlambat dan ikon Api semangat.

## Warna

| Kegunaan | Terang | Gelap |
| --- | --- | --- |
| Latar | `#F6F3EB` | `#2A312F` |
| Motif pusaran di latar | `#EEEADF` | `#323A37` |
| Panel dan menu bawah | `#FFFEFA` | `#353D3A` |
| Teks utama | `#363B40` | `#F0ECE1` |
| Teks kedua | `#6C6F75` | `#BBBCB1` |
| Garis emas | `#B79C5E` | `#AE945F` |
| Judul emas | `#866A30` | `#DFC78F` |
| Garis emas pucat | `#E6DBBF` | `#5A594B` |
| Garis pemisah | `#E9E3D4` | `#48514D` |
| Aksen utama | `#3A78A6` | `#62CBAE` |
| Tombol besar dan papan nama Fokus | `#3A78A6` | `#4DAE94` |
| Tulisan di tombol besar | `#FFFEFA` | `#17201D` |
| Aksen muda (inti cahaya) | `#7DBCDF` | `#A9EAD7` |
| Sinar di sekeliling aksen | `#DCEDF6` | `#2B5148` |
| Merah (terlambat) | `#B2493F` | `#F59A86` |
| Header, sapuan utama | `#457C9E` | `#2F6154` |
| Header, sapuan muda | `#6B9DB9` | `#4B8674` |
| Header, sapuan tua | `#356A8B` | `#234C42` |
| Header, tepi pucat | `#A9CADB` | `#3D6257` |
| Judul di header | `#FFFDF5` | `#F6F2E6` |

Ikon di atas tombol beraksen memakai warna panel: putih gading di tema terang, arang di tema gelap. Di tema gelap, tombol besar memakai giok yang lebih redup supaya tidak silau.

### Warna lembut di baris level

Khusus untuk baris level di Hari Ini versi HP, supaya tugas lebih menonjol (permintaan Ryal, 25 Desember 2026):

| Bagian | Terang | Gelap |
| --- | --- | --- |
| Ikon Api semangat | `#D98C80` | `#DDA093` |
| Angka level, Api, dan Daily Quest | `#74797C` | `#B4B8B2` |
| Nama Class | `#A48C56` | `#C9B587` |
| Bingkai level | `#CDBB90` | `#8C7C56` |

Garis XP memakai aksen utama yang dipudarkan: garis 2 dp dengan kepekatan 55%, titik 60%, dan sinar 40%.

### Warna lingkaran tugas dan bagian Selesai

Permintaan Ryal, 25 Desember 2026:

| Bagian | Terang | Gelap |
| --- | --- | --- |
| Garis lingkaran, prioritas Tinggi | `#DB857C` | `#E8958A` |
| Garis lingkaran, prioritas Sedang | `#E0A045` | `#E0A045` |
| Garis lingkaran, Rendah dan tanpa prioritas | Garis emas biasa | Garis emas biasa |
| Latar bagian Selesai | `#E7E8E8` | `#313534` |
| Garis bagian Selesai | `#D3D5D6` | `#474C4B` |

Setelah tugas selesai, lingkarannya terisi warna aksen seperti biasa. Di bagian Selesai, lingkarannya dipudarkan menjadi 62%, sedangkan tulisannya memakai warna teks kedua tanpa dipudarkan.

## Huruf

- **Cinzel** untuk judul layar, nama bagian, nama class, dan angka level.
- **Roboto Condensed** untuk semua teks lain.

## Bentuk komponen

| Komponen | Bentuk |
| --- | --- |
| Header | Tipis, sapuan cat air dengan tepi bawah tidak rata, dua garis emas, dan motif pusaran samar |
| Panel | Kotak dengan garis tipis dan ukiran gulungan emas di empat sudut |
| Panel Fokus | Lebih menonjol dari panel lain: bingkai emas ganda bersudut potong, sinar biru di sekelilingnya, corak segitiga relik, dan papan nama biru berisi "Fokus" serta jumlah yang selesai. Ukuran tulisannya sama dengan tugas biasa. Hanya dipakai untuk Fokus di Hari Ini |
| Baris level | Satu baris pendek di bawah header Hari Ini versi HP: Api semangat di kiri, segi delapan kecil berisi angka level dengan nama Class dan garis XP di tengah, Daily Quest di kanan. Tanpa kotak dan tanpa angka XP |
| Bingkai level | Dipakai di Karakter, Naik Level, dan Hari Ini versi web. Segi delapan dengan garis emas dan corak segitiga di setiap sisi. Garis XP menyala mengikuti sisinya. Isinya lambang class dan angka level |
| Garis penghubung | Garis beraksen dengan sinar tipis, menghubungkan bingkai level dengan angka di sekitarnya |
| Tombol + dan - (Ikrar) | Satu lempeng segi delapan memanjang: + di atas berwarna penuh, - di bawah. Ada permata kecil di sambungannya |
| Tombol habit tunggal | Segi delapan kecil |
| Tombol habit di Hari Ini (HP) | Bentuknya sama, ukurannya 68%. Area sentuhnya tetap dibuat lebih besar |
| Keadaan tombol habit | Terisi biru berarti sudah ditekan hari ini. Terang dengan garis emas berarti belum |
| Tombol dropdown sub-tugas (HP) | Kotak kecil bersudut potong berisi panah, di sisi kanan tugas yang punya sub-tugas. Panah ke bawah berarti tertutup. Sub-tugasnya berupa daftar polos tanpa latar warna |
| Judul bagian (HP) | Nama bagian, garis, jumlah, dan panah kecil. Bisa diketuk untuk menciutkan isinya |
| Tombol hapus di tugas | Hanya di web, dan hanya muncul saat mouse berada di atas baris tugasnya. Latar barisnya `#EEF4F6`. Ikon tempat sampahnya merah tua `#8C241A` di atas kotak merah muda pucat |
| Tombol tambah | Lingkaran di tengah menu bawah |
| Tombol Lewati | Bingkai tipis bersudut potong tanpa warna isi, di kanan header. Terlihat bisa ditekan, tetapi tidak menyaingi tombol Lanjut |
| Menu bawah | Warna panel, bukan warna header. Tab aktif ditandai garis dan titik menyala |
| Menu samping (web) | Berwarna panel, isinya sama dengan menu bawah ditambah tombol Tambah tugas. Bisa diperkecil jadi ikon saja lewat tombol segi delapan di tepinya |
| Garis progres | Datar seperti garis cahaya: jalur tipis warna emas pucat, garis beraksen dengan sinar muda di belakangnya, dan titik di ujungnya. Tanpa kilau di tengah supaya tidak terlihat 3D. Garis XP di bingkai level memakai gaya yang sama |

Lempeng + dan - digabung supaya terbaca sebagai satu tombol dengan dua pilihan. Bentuk ini tetap dipakai di Habit hari ini, yang tersusun sebagai daftar. Area sentuh tiap bagiannya dibuat lebih besar daripada gambarnya, agar tidak salah tekan.

Ilustrasi karakter belum dibuat. Untuk saat ini class ditunjukkan dengan lambang, misalnya tunas untuk Novice.

## Tarik ke bawah untuk menyinkronkan

Ditetapkan Ryal, 24 Desember 2026. Contoh gambarnya: [04-3](../../mockup-hi-fi/section-b/04-3-hari-ini-tarik-refresh.png). Berlaku di semua layar yang bisa ditarik; daftarnya ada di [penjelasan-wireframe.md](../../wireframe/penjelasan-wireframe.md), bagian 04-3. Untuk letak penandanya, ikuti dokumen ini, karena di wireframe penandanya masih di bawah judul.

**Yang harus terlihat**
1. Saat layar ditarik, seluruh isinya ikut turun sedikit mengikuti jari: judul, baris level, dan semua panel.
2. Header cat air biru ikut bertambah tinggi, seolah catnya memanjang. Tidak boleh ada celah kosong di atas header.
3. Ikon dan tulisan "Menyinkronkan..." masuk dari luar layar bagian atas, lalu berhenti di dalam header, di atas judul.
4. Setelah selesai, penanda keluar lagi ke atas. Header dan isi layar kembali ke tempat semula dengan halus.

Menu bawah, tombol tambah, dan jam di baris status tidak ikut bergerak.

**Usulan ukurannya**, bisa disesuaikan saat dicoba di HP:

| Hal | Nilai awal |
| --- | --- |
| Jarak turun saat menyinkronkan | 48 dp (satuan ukuran layar di Android), sama dengan tambahan tinggi header |
| Batas mulai menyinkronkan | Ditarik minimal 72 dp, lalu dilepas. Jika kurang, layar kembali tanpa menyinkronkan |
| Rasa tarikan | Makin jauh ditarik makin berat |
| Ikon | Berputar selama proses berjalan |
| Lama tampil | Minimal 0,6 detik, supaya tidak berkedip |
| Gerak kembali | Sekitar 0,3 detik, melambat di akhir |

Saat offline, layar langsung kembali dan muncul pesan singkat bahwa data tetap tersimpan di perangkat. Jika animasi dimatikan di perangkat, penanda langsung tampil tanpa bergeser.

Untuk pengerjaan: `RefreshIndicator` bawaan Flutter tidak cocok karena penandanya melayang di atas isi layar, dan isinya tidak ikut turun. Buat satu komponen sendiri yang dipakai semua layar, dengan satu nilai jarak tarikan yang mengatur posisi isi, tinggi header, dan posisi penanda sekaligus.

## Ganti tema

### Transisi (ditetapkan Ryal)

Perpindahan antara terang dan gelap harus halus, tidak boleh langsung patah. Semua warna berubah bersamaan secara bertahap.

Usulan rinciannya, bisa disesuaikan saat dicoba:
- Lama perubahan sekitar 400 milidetik, pelan di awal dan akhir.
- Posisi layar, isian yang sedang diketik, dan panel yang terbuka tidak berubah.
- Jika pengguna mematikan animasi di perangkatnya, tema berganti tanpa animasi.

Untuk pengerjaan: Flutter sudah bisa menganimasikan pergantian tema lewat `themeAnimationDuration` dan `themeAnimationCurve` di `MaterialApp`. Warna khusus Relik Kuno perlu disimpan sebagai `ThemeExtension` dengan fungsi `lerp` (pencampur dua warna), supaya ikut berubah bertahap. Warna tidak boleh ditulis langsung di tiap layar, karena akan berganti mendadak.

### Cara mengganti (dipilih Ryal)

Lewat baris **Tampilan** di bagian Pengaturan pada layar Karakter (17). Baris ini membuka lembar bawah dengan tiga pilihan:

| Pilihan | Artinya |
| --- | --- |
| Ikuti perangkat | Mengikuti mode terang atau gelap di HP atau browser. Ini pilihan awal |
| Terang | Selalu biru |
| Gelap | Selalu hijau giok |

- Tema langsung berubah saat pilihan diketuk, tanpa tombol Simpan, sehingga transisinya terlihat.
- Pilihan disimpan per perangkat, bukan per akun. Jadi HP bisa gelap sementara web tetap terang, dan tidak perlu kolom baru di database.

## Loading

Status: **final**, ditetapkan Ryal pada 24 Desember 2026. Tujuannya memberi tahu pengguna bahwa aplikasi sedang bekerja, bukan macet. Bentuknya mengikuti apa yang sedang ditunggu:

| Bentuk | Dipakai saat | Yang terlihat | Contoh |
| --- | --- | --- | --- |
| Layar penuh | Belum ada halaman yang bisa tampil: baru masuk di perangkat baru, atau web pertama kali dibuka | Logo dan **garis cahaya**, sama dengan splash screen | HP: [terang](../../mockup-hi-fi/loading/1-layar-penuh.gif), [gelap](../../mockup-hi-fi/loading/gelap/1-layar-penuh-gelap.gif). Web: [terang](../../mockup-hi-fi/loading/1-layar-penuh-web.gif), [gelap](../../mockup-hi-fi/loading/gelap/1-layar-penuh-web-gelap.gif) |
| Area isi | Pindah ke halaman yang datanya belum siap. Header, menu bawah, dan tombol + tetap tampil | **Tiga permata** berputar, tanpa tulisan | [terang](../../mockup-hi-fi/loading/2-area-isi.gif), [gelap](../../mockup-hi-fi/loading/gelap/2-area-isi-gelap.gif) |
| Dalam tombol | Menunggu jawaban server, misalnya Masuk dan Daftar | Tulisan **"Sedang memuat"** dengan tiga titik yang bergerak | [terang](../../mockup-hi-fi/loading/3-dalam-tombol.gif), [gelap](../../mockup-hi-fi/loading/gelap/3-dalam-tombol-gelap.gif) |
| Gagal memuat | Terlalu lama atau gagal | Panel dengan tombol Coba lagi | [terang](../../mockup-hi-fi/loading/4-gagal-memuat.png), [gelap](../../mockup-hi-fi/loading/gelap/4-gagal-memuat-gelap.png) |

**Aturannya**
- Loading baru muncul jika menunggu lebih dari 0,3 detik, supaya tidak berkedip di HP yang cepat.
- Setelah muncul, tampil minimal 0,5 detik, lalu memudar dan isi halaman masuk.
- Setelah 15 detik (usulan), loading diganti panel gagal memuat. Untuk layar penuh, hitungannya dimulai sejak garisnya berhenti maju.
- Selama tombol memuat, tombolnya tidak bisa ditekan lagi dan lebarnya tidak berubah.
- Jika animasi dimatikan di perangkat, permata dan titik tampil diam. Garis cahaya tetap maju karena menunjukkan kemajuan.

**Ukuran dan gerak** (nilai awal)

| Hal | Nilai |
| --- | --- |
| Logo di layar penuh | Lebar 420 dp di web dan 338 dp di HP. Di monitor besar tetap 420 dp, tidak ikut membesar |
| Garis cahaya | Lebar 132 dp di HP dan 180 dp di web, 56 dp dan 48 dp di bawah logo. Gayanya sama dengan garis progres: garis beraksen, sinar muda, dan titik di ujung |
| Permata, satu putaran | 1,4 detik, kecepatan tetap, searah jarum jam |
| Permata, membesar dan mengecil | Dua kali per putaran, dari 0,65 sampai 1,3 kali ukuran dasar. Tiap permata bergeser sepertiga siklus |
| Permata, ukuran dasar | Jari-jari 8 dp, jarak dari titik tengah 21,6 dp |
| Permata, warna | Aksen utama, aksen muda, dan garis emas, dengan sinar di sekelilingnya |
| Titik di tombol | Naik 4,5 dp bergantian dari kiri, satu siklus 1,1 detik, jeda antar titik 0,16 siklus. Tulisannya diam |

**Untuk pengerjaan**
- Garis cahaya sebaiknya mengikuti jumlah data yang sudah diunduh. Kalau jumlahnya tidak diketahui, garis maju perlahan sampai sekitar 90%, lalu penuh saat selesai.
- Permata tidak punya tulisan, jadi beri label "Memuat" untuk pembaca layar (fitur HP yang membacakan isi layar bagi tunanetra).
- Di web, Flutter sendiri perlu diunduh dulu. Loading untuk saat itu harus ditulis dengan HTML dan CSS di `web/index.html`, karena komponen Flutter belum bisa tampil.
- Loading menutupi waktu menunggu data. Kalau halaman lambat karena berat digambar, animasinya bisa ikut tersendat, jadi halamannya yang perlu diringankan.

## Animasi tugas selesai

Permintaan Ryal, 25 Desember 2026: tugas yang dicentang tercoret dulu dengan animasi, lalu pindah ke Selesai dengan halus, supaya tidak mengagetkan. Tugas di panel Fokus tetap di tempatnya.

| Urutan | Lama |
| --- | --- |
| 1. Garis coret berjalan dari kiri ke kanan | 0,4 detik |
| 2. Jeda | 0,2 detik |
| 3. Baris melipat dan memudar, lalu hitungan Selesai bertambah | 0,3 detik |

Ketiga angka ini ditetapkan Ryal dan menggantikan angka lama di kode (0,35, 0,6, dan 0,3 detik). [Contoh gerakannya](../../mockup-hi-fi/section-b/04-11-tugas-selesai-animasi.gif) dibuat sebelum angka ini ditetapkan, jadi belum memperlihatkan jedanya.

## Gerakan di Hari Ini

Disetujui Ryal, 25 Desember 2026. Kalau animasi dimatikan di perangkat, semuanya langsung berubah tanpa gerak. Di web, menciutkan bagian dan coretan tugas selesai sama seperti di HP. Geser untuk hapus dan header yang mengecil hanya ada di HP.

### Geser untuk hapus

Contoh: [terang](../../mockup-hi-fi/section-b/04-6-geser-hapus-animasi.gif), [gelap](../../mockup-hi-fi/section-b/gelap/04-6-geser-hapus-animasi-gelap.gif).

- Kartu digeser ke kiri. Awalnya ringan, makin lama makin berat, lalu mentok.
- Kartu bergeser paling jauh 72 dp, saat jari sudah bergerak 150 dp. Rumusnya: `72 x (1 - (1 - u)^2)`, dengan `u` = gerak jari dibagi 150, paling besar 1.
- HP bergetar ringan satu kali saat kartu mentok.
- Kalau dilepas saat mentok, tugas terhapus: barisnya melipat, lalu muncul "Tugas dihapus" dengan tombol **Urungkan**. Kalau belum mentok, kartunya kembali ke tempat semula.
- Warna di balik kartu makin gelap selama digeser: `#EBC3BC` di awal, `#CF8076` di 70% jarak, dan `#C46C60` saat mentok. Ikon tempat sampahnya merah tua `#8C241A`, makin jelas dan sedikit membesar saat mentok. Warnanya sama di tema terang dan gelap.

### Geser untuk menutup notifikasi review

- Notifikasi review hari Minggu ([gambar](../../mockup-hi-fi/section-b/04-12-ajakan-minggu.png)) ditutup dengan digeser ke kiri atau ke kanan. Tidak ada tanda X.
- Kartunya mengikuti jari dan makin pudar ([saat digeser](../../mockup-hi-fi/section-b/04-12-2-ajakan-minggu-digeser.png)). Kalau dilepas sebelum cukup jauh, kartunya kembali ke tempat semula.
- Di web, geser dengan mouse.

### Menciutkan bagian

Contoh: [terang](../../mockup-hi-fi/section-b/04-9-bagian-diciutkan-animasi.gif), [gelap](../../mockup-hi-fi/section-b/gelap/04-9-bagian-diciutkan-animasi-gelap.gif). Isinya melipat dan memudar sekitar 0,3 detik, dan panahnya berputar.

### Header mengecil saat digulir

Contoh: [terang](../../mockup-hi-fi/section-b/04-8-daftar-panjang-animasi.gif), [gelap](../../mockup-hi-fi/section-b/gelap/04-8-daftar-panjang-animasi-gelap.gif), [gambar diam](../../mockup-hi-fi/section-b/04-8-2-daftar-panjang-tengah.png).

Perubahannya mengikuti jari selama 90 dp pertama, dan berbalik saat digulir kembali ke paling atas:

| Bagian | Paling atas | Setelah digulir |
| --- | --- | --- |
| Baris level dan tanggal | Terlihat | Memudar sampai hilang |
| Tinggi header | Sekitar 118 dp | Sekitar 84 dp |
| Jari-jari kedua tombol | 18 dp | 14 dp |
| Judul "Hari Ini" | 28, di tengah | 20, di kiri, tepat di sebelah tombol daftar |

Tepi bawah header kecil tetap cat air yang tidak rata dan sebagian transparan. Jangan dibuat lurus.

**Tahap 10:** aturan ini berlaku untuk **semua halaman HP yang bisa digulir**, bukan hanya Hari Ini (keputusan Ryal, 27 Desember 2026). Judul halaman pindah ke kiri, dan tombol di header tetap ada. Contoh Weekly dan Rencanakan Minggu: [gambar](../../mockup-hi-fi/tahap-10/00-header-mengecil.png).

Sudah diterapkan di 10.5. Judul yang panjang dipotong dengan "..." supaya tidak menimpa tombol, halaman pendek tidak mengecil, dan kotak pencarian di header ukurannya tetap.

## Animasi Perkenalan

Disetujui Ryal, 24 Desember 2026. Contohnya: [terang](../../mockup-hi-fi/section-a/24-animasi-perkenalan.gif), [gelap](../../mockup-hi-fi/section-a/gelap/24-animasi-perkenalan-gelap.gif). Di GIF, halaman berganti sendiri dan lingkaran samar menandai ketukan jari. Di aplikasi, halaman hanya berganti jika pengguna menekan tombol, mengetuk titik, atau menggeser layar.

- **Masuk:** gambar, judul, dan kalimat muncul berurutan, memudar sambil naik sedikit.
- **Keluar:** semua isi memudar sambil bergeser ke kiri, lalu halaman berikutnya masuk.
- **Tetap diam:** header, tombol kiri dan kanan. Titik aktif meluncur ke posisi berikutnya.
- **Setelah Daftar atau Masuk ditekan:** isi memudar, lalu layar tujuan muncul perlahan.

| Halaman | Gerakan khasnya |
| --- | --- |
| 24-1 | Lingkaran 2/3 terisi, lalu tugas muncul satu per satu |
| 24-2 | Tanggal hari ini muncul membesar, lalu tugas masuk dari kanan |
| 24-3 | Garis tergambar dari Skripsi ke tiap bab, lalu ke tugas |
| 24-4 | Bingkai level membesar, garis menyambung ke empat angka, lalu garis XP terisi |
| 24-5 | Web masuk dari kiri, Android dari kanan, lalu ikon sinkron berputar |

Nilai awal, bisa disesuaikan saat dicoba di HP:

| Hal | Nilai |
| --- | --- |
| Lama satu bagian masuk | 0,42 detik, cepat di awal dan melambat di akhir |
| Jeda antar bagian | 0,065 detik |
| Lama garis tergambar atau terisi | 0,55 sampai 0,8 detik |
| Animasi keluar | 0,28 detik, bergeser 36 dp |
| Titik aktif meluncur | 0,45 detik |

**Versi web** ([contoh](../../mockup-hi-fi/section-a/w00-web-home-animasi.gif)): kelima isinya ada di halaman home. Gerakan khasnya sama, dan dimulai saat sekitar setengah bagian itu sudah masuk ke layar. Garis cahaya di tengah memanjang mengikuti guliran, dan nomor menyala saat garis sampai di sana. Tiap gerakan hanya diputar sekali. Di GIF, halaman menggulir sendiri supaya terlihat semuanya.

Usulan tambahan yang belum ada di GIF:
- Saat mundur, arah geser keluarnya dibalik ke kanan.
- Tombol tetap bisa ditekan selama animasi berjalan, jadi pengguna tidak perlu menunggu.
- Jika animasi dimatikan di perangkat, halaman langsung berganti tanpa gerak.

## Supaya tetap ringan

Aturan untuk pengerjaan, supaya hiasan tidak memperlambat aplikasi:

- **Tepi cat air dan motif pusaran** disimpan sebagai gambar jadi, satu set per tema. Jangan dihitung ulang dengan efek acak saat aplikasi berjalan.
- **Latar dan header** dipisahkan dari isi layar dengan `RepaintBoundary`, supaya tidak ikut digambar ulang saat daftar digulir atau tugas dicentang.
- **Sinar** digambar sebagai garis tebal berwarna muda, bukan efek kabur (blur).
- **Daftar panjang** hanya membuat baris yang terlihat di layar, dengan `ListView.builder` atau sliver. Ukiran sudut dipasang per panel, bukan per tugas.
- **Animasi** hanya berjalan saat dibutuhkan. Tidak ada hiasan yang bergerak terus-menerus.
- **Huruf** cukup dua keluarga, dengan ketebalan yang memang dipakai.

Hasilnya diukur di HP asli dengan syarat di [pengujian-aplikasi.md](../pengujian/pengujian-aplikasi.md). Jika tidak lolos, motif latar dan corak segitiga dikurangi lebih dulu, karena tidak memengaruhi fungsi.

## Easter egg

Penghormatan kecil untuk Tingle dari seri The Legend of Zelda. Ide dan gambarnya disukai Ryal.

| Easter egg | Yang terlihat | Gambar |
| --- | --- | --- |
| Siluet hijau | Sosok berkepala runcing dan berhidung merah lembut mengintip, lalu bersembunyi lagi. Di HP dari balik menu bawah, di web dari balik kartu akun di menu samping | [HP](../../mockup-hi-fi/easter-egg/siluet-mengintip.png), [web](../../mockup-hi-fi/easter-egg/w-siluet-mengintip.png) |
| Balon Peta Tersesat | Balon merah pembawa gulungan peta terbang dari pojok kanan atas. Jika diketuk, muncul kartu cerita dan gelar "Sahabat Peta" | Kartu: [HP](../../mockup-hi-fi/easter-egg/kartu-sahabat-peta.png), [web](../../mockup-hi-fi/easter-egg/w-kartu-sahabat-peta.png) |
| Jalur balon | Garis terbang dan tempat berhentinya di tiap tab | HP: [Hari Ini](../../mockup-hi-fi/easter-egg/balon-hari-ini-jalur.png), [Weekly](../../mockup-hi-fi/easter-egg/balon-weekly-jalur.png), [Questline](../../mockup-hi-fi/easter-egg/balon-questline-jalur.png), [Habit](../../mockup-hi-fi/easter-egg/balon-habit-jalur.png). Web: [Hari Ini](../../mockup-hi-fi/easter-egg/w-balon-hari-ini-jalur.png), [Weekly](../../mockup-hi-fi/easter-egg/w-balon-weekly-jalur.png), [Questline](../../mockup-hi-fi/easter-egg/w-balon-questline-jalur.png), [Habit](../../mockup-hi-fi/easter-egg/w-balon-habit-jalur.png) |
| Gelar "Sahabat Peta" | Tertulis di layar Karakter, di dekat nama | [HP](../../mockup-hi-fi/easter-egg/gelar-sahabat-peta.png), [web](../../mockup-hi-fi/easter-egg/w-gelar-sahabat-peta.png) |

Versi gelapnya ada di folder `gelap/` di tempat yang sama. Animasinya (berkas `*-animasi.gif`) hanya ada di PC, karena berkas GIF tidak ikut Git.

Semua gambar dan aturan di bawah disetujui Ryal, 29 Desember 2026. Dikerjakan di langkah 10.9.

**Kapan muncul:**
- Keduanya muncul di HP dan web, dan bisa muncul di kelima tab: Hari Ini, Weekly, Questline, Habit, dan Karakter.
- Undiannya satu kali setiap aplikasi dibuka, bukan setiap pindah halaman. Peluang masing-masing 1 dari 30.
- Keduanya tidak pernah muncul bersamaan. Kalau sama-sama terpilih, balon yang muncul.
- Balon terus punya peluang muncul sampai diketuk. Setelah diketuk, balon tidak muncul lagi di akun itu. Siluet tetap muncul sesekali.
- Tidak muncul di halaman isian, popup, Review Minggu, Rencanakan Hari Ini, Rencanakan Minggu, Masuk, dan Daftar. Kalau terpilih saat pengguna ada di sana, easter egg menunggu sampai pengguna kembali ke salah satu tab.
- Kalau pengguna mematikan animasi di perangkatnya, keduanya tidak muncul.

**Gerakan balon:**
- Masuk dari pojok kanan atas dan terbang sekitar 6 detik **di belakang** tombol, teks, dan kartu.
- Berhenti di bagian header yang kosong, terlihat utuh, dan menunggu diketuk. Kartu cerita terbuka setelah diketuk. Ketuk di mana saja untuk menutupnya.
- Kalau dibiarkan, balon menunggu 10 detik, lalu pergi sendiri.
- Di HP, bar status bisa menutupi titik pada gambar. Karena itu balon berhenti di ruang kosong header di bawah bar status. Kalau header penuh (misalnya huruf sangat besar), balon berhenti sedikit di bawah header.

Titik berhentinya, dihitung dari kiri atas area layar pada gambar:

| Tab | HP (lebar 390) | Web (lebar 1280) |
| --- | --- | --- |
| Hari Ini | x 306, y 34 | x 640, y 37 |
| Weekly | x 306, y 34 | x 740, y 37 |
| Questline | x 306, y 34 | x 800, y 37 |
| Habit | x 322, y 36 | x 640, y 37 |

Tab Karakter tidak digambar dan mengikuti pola yang sama. Di lebar layar lain, yang diikuti adalah prinsipnya: berhenti di ruang kosong header, tidak menutupi teks atau tombol. Di Questline versi web, balon sempat tertutup penuh oleh kartu pertama selama 1-2 detik.

**Gerakan siluet (sekitar 5 detik):**
- Tangan muncul di tepi, kepala naik, menoleh ke kanan dan kiri, lalu cepat bersembunyi lagi. Siluet juga bersembunyi saat disentuh.
- Tidak menutupi tugas atau tombol. Di HP, siluet hanya muncul jika area di atas menu bawah kosong.
- Di web, siluet tidak muncul saat menu samping diperkecil. Balon tetap bisa muncul.

**Gelar "Sahabat Peta"** (Inggris: "Friend of Maps"):
- Didapat dengan mengetuk balon, dan menetap di akun ([rinciannya](../plan/gelar-sahabat-peta.md)).
- Di web, gelar menjadi satu baris dengan ikon balon kecil di bawah lambang Class. Di HP, gelar ada di header di bawah nama, dan headernya 20 piksel lebih tinggi.
- Sebelum balon diketuk, tidak ada petunjuk apa pun tentang gelar ini.

Easter egg tidak memberi XP, supaya XP tetap berasal dari menyelesaikan tugas.

Tingle adalah karakter milik Nintendo. Sebelum aplikasi dirilis ke publik di luar tugas kuliah, bentuk siluetnya perlu ditinjau lagi.
