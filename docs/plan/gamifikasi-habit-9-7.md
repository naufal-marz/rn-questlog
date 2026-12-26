# Rencana Langkah 9.7: Ikon, Uji Akhir, dan Staging

Status: **disetujui Ryal, 26 Desember 2026**, termasuk XP yang memuat bonus class. Bagian Claude selesai, tinggal rilis dan uji oleh Ryal.

Ini langkah terakhir tahap 9. Tidak ada layar baru. Ikon baru dipasang, bagian tahap 9 yang belum pernah dicoba di layar diuji, lalu semuanya dirilis ke staging supaya bisa kamu coba di HP asli.

## Yang dikerjakan Claude

1. **Ikon aplikasi baru.** Latar "Cahaya dari tengah" dipasang di ikon Android (semua ukuran), ikon web di layar utama, dan ikon Apple. Lambang, ikon tab browser, ikon monokrom, dan splash screen tidak berubah. Aturannya ada di [logo.md](../rancangan-aplikasi/logo.md).
2. **XP yang tertulis di tugas ikut bonus class.** Sekarang tugas sulit yang cocok dengan class-mu tertulis 50 XP, padahal setelah dicentang kamu mendapat 60. Nantinya langsung ditulis 60. Berlaku di semua tempat yang menampilkan XP tugas. Hitungan XP-nya sendiri tidak berubah.
3. **Uji akhir** di emulator dan Chrome dengan server lokal, lalu bug yang ditemukan diperbaiki.
4. **Daftar uji untuk HP asli:** [uji-staging-tahap-9.md](../pengujian/uji-staging-tahap-9.md).

## Yang diuji di uji akhir

Yang sudah lulus di langkah sebelumnya tidak diulang semua. Yang diutamakan adalah yang belum pernah dicoba di layar:

| Bagian | Yang dicek |
| --- | --- |
| Dua perangkat, satu akun | XP, level, habit, dan class sama di emulator dan web, juga setelah keduanya offline lalu tersambung lagi. Bonus Daily Quest tidak tercatat dua kali |
| Class di Android | Memilih class di popup level 5, mengganti class, dan tombol "Nanti saja" |
| XP | Batas 200 XP sehari, serta bonus streak habit hari ke-7 dan ke-30 |
| Hari Minggu dan Senin | Ajakan Review Minggu, dengan tanggal yang disimulasikan di browser |
| Tata letak web | Semua layar baru di jendela kecil, sedang, dan lebar, terang dan gelap |
| Ikon | Tampilan di layar utama Android dan ikon web |

Data uji dihapus lagi setelah selesai.

## Yang dikerjakan Ryal

1. Commit dan push hasil 9.7.
2. Buat pull request dari `build-gamifikasi` ke `development`, tunggu cek otomatisnya hijau, lalu merge.
3. Di GitHub, buka tab Actions, pilih **Siapkan rilis staging**, lalu tekan Run workflow.
4. Buat pull request dari `rilis-staging` ke `staging`, lalu merge. Web dan APK dibuat otomatis.
5. Pasang APK-nya di HP, lalu ikuti daftar uji.

Database tidak berubah, jadi data staging yang sudah ada tetap aman. Tugas yang sudah selesai sebelum tahap 9 tidak mendapat XP susulan.

## Soal waktu

Besok, 27 Desember, adalah hari Minggu. Kalau rilis staging selesai hari ini, ajakan Review Minggu bisa langsung dicoba di HP asli besok, dan ajakan hari Senin lusa. Kalau terlewat, kesempatan berikutnya baru tanggal 3 dan 4 Januari, dua hari sebelum tenggat.

## Tidak termasuk

- Splash screen, intro, petunjuk pertama kali, dan Tingle: tahap 10.
- Uji sinkronisasi lengkap 5 kali per nomor: tahap 10.
- Rilis ke production.

## Selesai jika

Ryal sudah mencoba di HP asli dan menyatakan tahap 9 lolos.

## Hasil uji akhir

Diuji di emulator dan Chrome dengan server lokal. Tidak ada bug fungsi.

| Bagian | Hasil |
| --- | --- |
| Ikon | Lambang utuh di layar utama dan laci aplikasi Android, serta di ikon web |
| Dua perangkat, satu akun | XP, level, Daily Quest, habit, dan class sama. Setelah keduanya offline lalu online, bonus Daily Quest hanya tercatat satu kali |
| Class di Android | Popup level 5, "Nanti saja", memilih, dan mengganti class lolos. XP yang tertulis sama dengan yang didapat |
| XP | Berhenti tepat di 200 sehari. Bonus streak hari ke-7 dan ke-30 masuk, dan ditarik kalau catatannya dibatalkan |
| Minggu dan Senin | Ajakan, rekap habit, dan bonus 50 XP sekali saja lolos (tanggal disimulasikan) |
| Tata letak web | Empat ukuran jendela, terang dan gelap, tidak ada yang meluap |

**Diperbaiki setelah uji:** di jendela web kecil, judul Weekly mengecil dan pilihan "Minggu / Questline" menempel ke tepi atas. Sekarang ukurannya tetap. Perbaikan ini diperiksa lewat tes otomatis dan gambar layar, belum dicoba di Chrome.

**Belum diuji:** HP asli, server staging, dan Review Minggu di emulator.

## Catatan versi Flutter

Proyek ini memakai Flutter **3.47.9**, sama di laptop dan GitHub. Pada 26 Desember 2026 Flutter di laptop sempat naik ke 3.50.4, dan semua tes di folder proyek gagal dijalankan. Uji layar di atas memakai salinan sementara dengan 3.50.4. Tes otomatisnya lulus di kedua versi. Naik versi Flutter sebaiknya menunggu setelah tugas selesai.
