# Fitur Loading

Status: **menunggu persetujuan Ryal.** Belum ada kode yang ditulis. Bagian dari [rencana tahap 8](todo-list.md).

Desainnya sudah final (Ryal, 24 Desember 2026). Gambar, ukuran, dan geraknya ada di [tema-ui.md](../rancangan-aplikasi/tema-ui.md), bagian Loading.

## Hasil akhirnya

Kalau aplikasi perlu menunggu, pengguna selalu melihat bahwa aplikasi sedang bekerja. Kalau gagal, pengguna mendapat tombol Coba lagi, bukan loading tanpa akhir.

## Yang dibuat

| Bagian | Di mana | Cara kerjanya |
| --- | --- | --- |
| Layar penuh di web | Saat web pertama dibuka, sebelum Flutter siap | Logo dan garis cahaya ditulis dengan HTML dan CSS di `web/index.html`. Garisnya maju perlahan sampai 90%, lalu memudar saat aplikasi siap |
| Layar penuh di aplikasi | Baru masuk di perangkat yang belum punya data akun itu | Logo dan garis cahaya. Garisnya mengikuti jumlah data yang sudah diunduh, karena PowerSync memberi tahu angkanya |
| Area isi | Sekarang Hari Ini, menggantikan tulisan "Memuat tugas". Layar 8.3 dan seterusnya memakai komponen yang sama | Tiga permata berputar. Header dan menu bawah tetap tampil |
| Dalam tombol | Masuk dan Daftar, menggantikan lingkaran berputar | "Sedang memuat" dengan tiga titik bergerak. Lebar tombol tidak berubah |
| Gagal memuat | Layar penuh dan area isi | Panel dengan tombol Coba lagi |

**Aturan waktunya** dibuat di satu tempat dan dipakai semua bentuk, kecuali tombol: muncul setelah 0,3 detik, tampil minimal 0,5 detik, dan berganti ke panel gagal setelah 15 detik. Titik di tombol langsung bergerak, supaya pengguna tahu ketukannya diterima.

## Ikut dibereskan

Sesaat setelah Masuk, sempat tertulis "Offline" padahal aplikasi baru menyambung. Nanti yang tertulis "Menyinkronkan..." sampai tersambung. "Offline" baru muncul jika 5 detik berlalu tanpa sambungan. Selama itu data di perangkat tetap bisa dipakai.

## Yang belum

- Splash screen dengan animasi tebasan pedang: tahap 10. Di sini logonya diam.
- Layar Weekly, Questline, dan lainnya: loading-nya dipasang saat layarnya dibuat.

## Berkas yang ditulis

| Berkas | Isi |
| --- | --- |
| `core/widgets/loading/` (baru) | Garis cahaya, tiga permata, titik bergerak, panel gagal, dan aturan waktu |
| `core/sync/sync_service.dart` | Kemajuan unduhan dan keadaan "sedang menyambung" |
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
