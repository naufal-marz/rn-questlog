# Rencana Langkah 9.6: Karakter

Status: **disetujui Ryal dan sudah dikerjakan, 26 Desember 2026**.

Sekarang tab Karakter hanya berisi akun dan tombol Keluar. Setelah langkah ini, isinya lengkap: level, angka-angka karakter, Daily Quest, Class, dan Pengaturan.

Rancangan layarnya ada di [daftar-layar.md](../rancangan-aplikasi/daftar-layar.md), layar 17 sampai 20 dan 23. Gambarnya ada di `mockup-hi-fi/section-e` dan `section-f`.

## Yang dikerjakan

1. **Karakter (17):** nama dan class, bingkai level, empat angka (Api semangat, rekor, tugas selesai, XP ke level berikutnya), Daily Quest, dan Pengaturan. Di web, karakter di kiri dan Pengaturan di kanan.
2. **Pilih Class (18):** empat kartu dengan bonus XP 20%. Tombol "Pilih Class" di popup level 5 juga dipasang.
3. **Tampilan (17-2):** Ikuti perangkat, Terang, atau Gelap. Warnanya langsung berubah dengan halus.
4. **Akun dan Sinkronisasi (20):** nama, email, status, daftar perubahan yang belum terkirim, dan Keluar dengan popup peringatan yang baru.
5. **Tentang Aplikasi (17-3)** dan panel **Lanjutkan di web** (hanya di Android).
6. **Kategori (19):** isinya sudah ada. Di web dipindah ke dalam kotak Pengaturan, sesuai mockup.
7. **Kotak kecil di kiri bawah web:** ditambah nama dan lambang class.

## Aturan yang diusulkan

| Hal | Usulan |
| --- | --- |
| Sebelum level 5 | Pilih Class bisa dibuka untuk melihat isinya, tetapi kartunya redup dan tertulis "Terbuka di level 5" |
| Setelah memilih | Berlaku untuk tugas yang dicentang sesudahnya. XP yang sudah didapat tidak berubah |
| Mengganti class | Boleh kapan saja, tetapi tidak bisa kembali ke Novice |
| Level turun ke 4 karena centang dibatalkan | Class yang sudah dipilih tetap dipakai |
| Popup Naik Level | Tombol "Pilih Class" dan "Nanti saja" tampil di level 5, selama belum punya class. Selain itu tombolnya "Lanjut" |
| Bonus 20% | Hanya untuk tugas, tidak untuk habit |
| Dua perangkat memilih class berbeda saat offline | Yang terakhir tersinkron yang dipakai |
| Angka "tugas selesai" | Dihitung dari riwayat XP. Jadi menghapus tugas yang sudah selesai tidak menguranginya, tetapi tugas yang selesai sebelum tahap 9 tidak ikut dihitung |
| Rekor | Api semangat terpanjang yang pernah dicapai |
| Tampilan | Disimpan di perangkat itu saja, dan sudah benar sejak aplikasi dibuka |
| Daftar "Menunggu dikirim" | Memakai kalimat biasa, misalnya "Tugas baru: Beli token listrik". Paling banyak lima baris, sisanya ditulis "dan 4 lainnya". XP tidak ditulis sendiri karena ikut dengan tugas atau habitnya |

## Yang perlu diperhatikan

- **Alamat web:** aplikasi staging menampilkan `rn-questlog-staging.web.app`, karena databasenya sama dengan web staging. Alamatnya disimpan di file konfigurasi, jadi versi rilis tinggal diisi alamatnya sendiri. Saat dijalankan dengan server lokal, panelnya tidak tampil karena alamatnya belum ada.
- **Tombol Buka dan tautan GitHub** memakai `url_launcher`, yaitu paket resmi Flutter untuk membuka browser. Paket ini gratis dan sudah ikut terpasang lewat Supabase. Yang berubah hanya dicantumkan langsung di `pubspec.yaml`.
- **Database tidak berubah.** Kolom class sudah ada sejak Fondasi.

## Yang tidak termasuk

- Baris **Petunjuk** di Pengaturan dan petunjuk Class: tahap 10, bersama petunjuk lainnya. Sampai saat itu barisnya tidak ditampilkan, supaya tidak ada tombol yang tidak berfungsi.
- Kenaikan class, misalnya Scholar menjadi Sage: ditunda sesuai fitur.md.
- Mengubah nama karakter: belum ada di rancangan.
- Latar ikon aplikasi yang baru: langkah 9.7.

## Cara mengujinya

- Tes otomatis untuk bonus class, rekor, jumlah tugas selesai, dan pilihan tema.
- Dibandingkan dengan mockup, terang dan gelap.
- Dicoba di Chrome dan emulator, termasuk saat offline, layar sempit, dan huruf besar.

Langkah ini selesai kalau class memberi bonus 20% dan tema bisa diganti.

## Catatan setelah dikerjakan

- Jumlah "perubahan menunggu" sekarang dihitung per hal, bukan per baris database. Misalnya satu tugas baru dengan dua sub-tugas dihitung satu, supaya sama dengan daftar yang tampil.
- Tugas yang dibuat lalu dihapus lagi saat offline tidak masuk daftar, karena tidak ada yang hilang kalau tidak terkirim.
- Di Android, warna layar pembuka (gambar sesaat sebelum aplikasi tampil) tetap mengikuti tema perangkat, karena digambar oleh Android sendiri. Setelah itu warnanya mengikuti pilihan di Tampilan.
- Baris "Petunjuk" di mockup belum ditampilkan sampai tahap 10, karena isinya belum ada.
