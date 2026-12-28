# Fitur Loading

Status: **selesai dibuat, menunggu tinjauan Ryal** (disetujui Ryal, 24 Desember 2026, dikerjakan bersama [langkah 8.3](todo-list-8-3.md)). Bagian dari [rencana tahap 8](todo-list.md).

Desainnya sudah final (Ryal, 24 Desember 2026). Gambar, ukuran, dan geraknya ada di [tema-ui.md](../rancangan-aplikasi/tema-ui.md), bagian Loading.

## Hasil akhirnya

Kalau aplikasi perlu menunggu, pengguna selalu melihat bahwa aplikasi sedang bekerja. Kalau gagal, pengguna mendapat tombol Coba lagi, bukan loading tanpa akhir.

## Yang dibuat

| Bagian | Di mana | Cara kerjanya |
| --- | --- | --- |
| Layar penuh di web | Saat web pertama dibuka, sebelum Flutter siap | Logo dan garis cahaya ditulis dengan HTML dan CSS di `web/index.html`. Garisnya maju perlahan sampai 90%, lalu memudar saat aplikasi siap |
| Layar penuh di aplikasi | Menunggu data akun siap: setelah Masuk di perangkat baru, atau saat aplikasi baru dibuka dan datanya belum terbuka dalam 0,3 detik | Logo dan garis cahaya. Garisnya mengikuti jumlah data yang sudah diunduh, karena PowerSync memberi tahu angkanya |
| Area isi | Sekarang Hari Ini, menggantikan tulisan "Memuat tugas". Layar 8.3 dan seterusnya memakai komponen yang sama | Tiga permata berputar. Header dan menu bawah tetap tampil |
| Dalam tombol | Masuk dan Daftar, menggantikan lingkaran berputar | "Sedang memuat" dengan tiga titik bergerak. Lebar tombol tidak berubah |
| Gagal memuat | Layar penuh dan area isi | Panel dengan tombol Coba lagi |

**Aturan waktunya** dibuat di satu tempat dan dipakai semua bentuk, kecuali tombol: muncul setelah 0,3 detik, tampil minimal 0,5 detik, dan berganti ke panel gagal setelah 15 detik. Titik di tombol langsung bergerak, supaya pengguna tahu ketukannya diterima. Hitungan 15 detik dimulai lagi setiap kali unduhannya maju.

**Kalau layar penuh gagal**, panelnya tampil di dalam Hari Ini, dengan menu bawah tetap ada. Jadi Karakter dan tombol Keluar masih bisa dibuka.

**Di web, sebelum aplikasi siap,** pesan gagal muncul setelah 30 detik tanpa berkas baru yang selesai diunduh. Batasnya lebih lama karena satu berkas aplikasi cukup besar. Kalau unduhannya akhirnya selesai, pesannya hilang sendiri.

## Ikut dibereskan

Sesaat setelah Masuk, sempat tertulis "Offline" padahal aplikasi baru menyambung. Nanti yang tertulis "Menyinkronkan..." sampai tersambung. "Offline" baru muncul jika 5 detik berlalu tanpa sambungan. Selama itu data di perangkat tetap bisa dipakai. Aturan yang sama berlaku saat internet putus di tengah pemakaian, jadi putus sekejap tidak lagi menampilkan "Offline".

## Yang belum

- Splash screen dengan animasi tebasan pedang: tahap 10. Di sini logonya diam.
- Masuk dan Daftar: tampilan lainnya sudah disamakan dengan mockup di tahap 10.5 Bagian C (selesai).
- Layar Weekly, Questline, dan lainnya: loading-nya dipasang saat layarnya dibuat.

## Berkas yang ditulis

| Berkas | Isi |
| --- | --- |
| `core/widgets/loading/` (baru) | Garis cahaya, tiga permata, titik bergerak, panel gagal, dan aturan waktu |
| `core/sync/sync_service.dart` | Kemajuan unduhan dan keadaan "sedang menyambung" |
| `core/widgets/relic_images.dart`, `main.dart` | Menyiapkan gambar header dan logo sebelum layar pertama tampil |
| `core/navigation/app_shell.dart` | Menampilkan layar penuh selama data pertama diunduh |
| `hari_ini_screen.dart`, `account_page.dart` | Memakai loading yang baru |
| `web/index.html` dan gambar logo | Layar penuh di web |
| `app_id.arb`, `app_en.arb`, `test/` | Teks dua bahasa dan tes baru |

Tidak ada paket baru, layanan berbayar, atau perubahan database.

## Kapan dianggap selesai

1. Keempat bentuk mendekati mockup, di terang dan gelap.
2. Di HP yang cepat, pindah tab tidak menampilkan loading sama sekali.
3. Dengan internet yang sengaja dilambatkan, loading tampil lalu isi masuk tanpa kedipan.
4. Internet diputus saat unduhan pertama: panel gagal muncul, dan Coba lagi berfungsi.
5. Tulisan "Offline" tidak lagi muncul sesaat setelah Masuk.
6. Tes otomatis lama dan baru lolos.

## Hasil uji

Diuji 24 Desember 2026 di emulator Android dan Chrome.

| Yang diuji | Hasil |
| --- | --- |
| Pemeriksaan kode dan 87 tes otomatis | Lulus |
| Setelah Masuk di perangkat tanpa data: tombol "Sedang memuat", layar penuh, lalu isi | Lulus. Sekitar 2,7 detik dari ketuk sampai isi tampil di versi profile, tanpa Hari Ini yang kosong |
| "Offline" sesaat setelah Masuk | Tidak muncul lagi |
| Pindah tab cepat | Lulus, tanpa loading |
| Server sinkron dimatikan saat unduhan pertama | Lulus. Panel gagal muncul setelah 15 detik, menu bawah tetap bisa dipakai, dan data masuk sendiri setelah server menyala |
| Internet putus saat dipakai | Lulus. "Offline" muncul setelah sekitar 6 detik, data tetap bisa diubah, dan terkirim 3 detik setelah tersambung |
| Web dengan internet lambat, lebar 1280 dan 390 | Lulus. Logo dan garisnya menyambung sampai aplikasi siap |

**Diperbaiki selama pengujian:** permata dan logo sempat tampil berurutan setelah Masuk, Hari Ini yang kosong sempat terlihat sebelum logo, tombol sempat kembali bertuliskan "Masuk", header sempat putih, dan garis di web sempat mundur.

**Perlu diketahui:** kalau jumlah unduhan belum diketahui, garis merayap sendiri sampai sekitar 90%, juga saat server mati. Ini sesuai desainnya, dan panel gagal tetap muncul setelah 15 detik.

Belum diuji: HP asli, staging, animasi yang dimatikan di perangkat, dan pesan gagal di web setelah 30 detik tanpa kemajuan (hanya dicoba saat berkas aplikasinya tidak bisa diunduh).

## Cara mencobanya

1. Di Karakter ketuk **Keluar**, lalu **Masuk** lagi. Perhatikan tombolnya, lalu layar logo.
2. Matikan server sinkron, keluar, lalu masuk lagi. Setelah 15 detik muncul panel gagal. Nyalakan servernya dan tekan **Coba lagi**.
3. Di Chrome, buka alat pengembang (F12), tab Network, pilih kecepatan lambat, lalu muat ulang halaman.
