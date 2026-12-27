# Logo, Ikon Aplikasi, dan Splash Screen

Ditetapkan 24 Desember 2026. Gambarnya ada di folder `mockup-hi-fi/`.

## Arti logo

Lambang berupa segi delapan emas yang terbuka. Di dalamnya, pena bulu dan goresan tinta membentuk tanda centang: tugas selesai dan tercatat. Bintang di sudutnya melambangkan pencapaian.

Tulisannya dibuat dari Cinzel, font judul aplikasi, lalu beberapa hurufnya digambar ulang. Tulisan di berkas logo sudah berupa bentuk gambar, jadi tidak membutuhkan font.

## Pakai yang mana?

| Berkas (`mockup-hi-fi/logo/`) | Dipakai untuk |
|---|---|
| `logo-utama` | Header web (termasuk halaman home), dokumen, laporan |
| `logo-judul-di-bawah` | Tempat yang tinggi dan sempit |
| `tulisan-utama` | Tempat yang sudah menampilkan lambang |
| `logo-tebasan` | Momen istimewa, lihat daftar di bawah |
| `tulisan-tebasan` | Sama, tetapi tanpa lambang |
| `lambang` | Menu kecil, foto profil |

Akhiran nama berkas menunjukkan latarnya: `terang`, `gelap`, `di-atas-warna`, `hitam`, dan `putih` (satu warna).

## Kapan memakai tebasan pedang?

Tebasan dipakai **saat pengguna baru bertemu aplikasi atau memulai sesuatu**, dan logonya tampil besar.

| Pakai tebasan | Jangan pakai tebasan |
|---|---|
| Splash screen (dengan animasi) | Header web dan menu |
| Halaman masuk | Ikon aplikasi dan tab browser |
| Layar pertama pengenalan aplikasi | Dokumen dan laporan panjang |
| Halaman "Tentang aplikasi" | Email dan pemberitahuan |
| Sampul GitHub, Play Store, dan presentasi | Ukuran kecil, lebar di bawah 300 piksel |

Animasi tebasan hanya ada di splash screen. Di tempat lain, gambarnya diam.

Efek kilat tebasannya sendiri, tanpa logo, boleh dipakai saat naik level.

## Aturan singkat

- Logo utama tingginya minimal 28 piksel. Di bawah itu, pakai lambang saja.
- Untuk ukuran 48 piksel ke bawah, pakai `favicon`. Bingkainya dihilangkan dan bentuknya ditebalkan.
- Jangan memiringkan, menarik, atau mengganti warna logo.

## Ikon aplikasi (`mockup-hi-fi/ikon-aplikasi/`)

- **Android:** gambar depan dan belakang dipisah, karena tiap HP memotong ikon dengan bentuk berbeda. Versi monokrom dipakai saat pengguna menyalakan ikon bertema.
- **Web:** ikon tab browser, ikon saat dipasang di layar utama, dan ikon Apple.
- **Latar:** cat air "Lembut" (ditetapkan final oleh Ryal, 27 Desember 2026, menggantikan "Cahaya dari tengah"). Susunannya seperti header web: biru tua di atas (`#6797B4`), sapuan biru sedang di pojok kanan (`#8DB6CC`), dan tepi biru muda yang tidak rata di bawah (`#D0E4EE`). Ketiganya biru header yang dimudakan.
- **Lambang:** sekitar 12% lebih besar dari sebelumnya, dengan emas terang yang sama seperti logo di header web. Jangan dibesarkan lagi, karena bintangnya akan terpotong di HP yang ikonnya bulat.
- Latar dan lambang ini dipakai di ikon Android, Play Store, ikon web di layar utama, dan ikon Apple. Versi monokrom hanya ikut membesar. Ikon tab browser dan splash screen tidak berubah.

## Splash screen (`mockup-hi-fi/splash-screen/`)

1. **Ikon.** Android 12 ke atas selalu menampilkan ikon di atas warna polos. Bagian ini bawaan sistem.
2. **Nama muncul** di bawah lambang.
3. **Tebasan pedang** melintasi tulisan, lalu aplikasi terbuka.

- Tahap 2 dan 3 sekitar satu detik. Jangan menahan pengguna demi animasi.
- Garis cahaya di bawah logo hanya muncul kalau data masih dimuat. Rinciannya di [tema-ui.md](tema-ui.md), bagian Loading.
- Kalau pengguna mematikan animasi di HP, langsung tampilkan gambar akhirnya.
- Warnanya mengikuti tema terang atau gelap.

## Sampul (`mockup-hi-fi/sampul/`)

- `github-1280x640`: gambar yang muncul saat tautan repositori dibagikan.
- `play-store-1024x500`: gambar sampul di Play Store, kalau nanti aplikasinya dirilis di sana.
