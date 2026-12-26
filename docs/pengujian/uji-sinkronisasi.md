# Uji Sinkronisasi

Topik 6 tahap arsitektur. Status: **ditetapkan Ryal, 24 Desember 2026**, termasuk angka target dan rencana cadangannya.

## Tujuan

1. Memastikan PowerSync cukup andal di Android dan web **sebelum** fitur dibangun di atasnya.
2. Memastikan tidak ada data yang hilang, dobel, atau tercampur antar akun.
3. Menyiapkan bukti untuk demo.

## Yang diuji

"Lulus" berarti berhasil 5 kali dari 5 percobaan. Untuk uji yang memakai waktu, setiap percobaan harus memenuhi targetnya.

| No | Yang diuji | Caranya | Cara mengukur | Lulus jika |
| --- | --- | --- | --- | --- |
| 1 | Tampilan langsung berubah | Centang, ubah, dan hapus tugas | Selisih waktu di log antara tombol ditekan dan tampilan berubah | Di bawah 0,3 detik, tanpa refresh, juga saat offline |
| 2 | Android ke web dan sebaliknya | Tambah tugas di satu perangkat, lihat perangkat lain | Stopwatch atau rekaman layar | Muncul sendiri dalam 5 detik |
| 3 | Offline lalu online lagi | Mode pesawat, buat 10 perubahan, nyalakan lagi internetnya | Stopwatch, lalu bandingkan isi database di Supabase Studio | Ke-10 perubahan sampai dalam 30 detik, tidak ada yang hilang atau dobel |
| 4 | Aplikasi ditutup saat offline | Buat perubahan offline, tutup aplikasi atau browser, buka lagi | Hitung tugas sebelum dan sesudah | Jumlah dan isinya sama, lalu terkirim setelah online |
| 5 | Dua perangkat mengubah tugas yang sama | Keduanya offline, ubah tugas yang sama, lalu online | Bandingkan hasil di dua perangkat dan di server | Kolom berbeda: keduanya tersimpan. Kolom sama: yang terakhir sampai di server menang. Ketiganya berakhir sama |
| 6 | XP tidak dobel | Centang tugas yang sama di dua perangkat offline, lalu online | Hitung baris di `xp_events` | Tepat satu baris |
| 7 | Data dua akun terpisah | Masuk dengan akun A dan B di perangkat berbeda | Periksa layar, database di perangkat, dan coba akses lewat SQL | Tidak ada satu pun baris milik akun lain |
| 8 | Keluar dari akun | Keluar saat antrean kosong, lalu saat ada 3 perubahan tertunda | Amati peringatan, lalu masuk dengan akun lain | Kosong: tanpa peringatan. Ada 3: peringatan menyebut 3. Akun berikutnya tidak melihat data lama |
| 9 | Tarik ke bawah untuk refresh | Tarik saat online, lalu saat offline | Amati layar | Online: data terbaru muncul. Offline: ada pesan singkat, data tetap ada |

Nomor 6 baru bisa diuji setelah gamifikasi dibuat.

Batas nomor 1 semula 0,2 detik, lalu dinaikkan Ryal menjadi 0,3 detik pada 24 Desember 2026.

## Kapan dijalankan

| Waktu | Tahap grandplan | Tempat | Yang diuji |
| --- | --- | --- | --- |
| **Uji awal** | Awal tahap 7, Fondasi (target 30 Des) | Lokal: emulator dan Chrome | Nomor 1-5 dan 7-9, dengan satu layar sederhana dan tabel `tasks` |
| **Uji online** | Akhir tahap 7 | Staging: HP asli dan web | Sama seperti uji awal |
| **Uji per fitur** | Tahap 8 dan 9, setiap fitur selesai | Lokal | Nomor 1-3 untuk data fitur itu. Nomor 6 saat gamifikasi selesai |
| **Uji lengkap** | Tahap 10 (target 4 Jan) | Staging: HP asli dan web | Semua nomor, dengan semua tabel |
| **Cek terakhir** | Sebelum demo | Production | Nomor 2, 3, dan 7, serta memastikan Supabase dan PowerSync tidak sedang dijeda |

## Keputusan setelah uji awal

- **Lulus di Android dan web:** lanjut membangun fitur.
- **Web belum lulus setelah satu hari:** versi web memakai Supabase langsung, jadi hanya bisa dipakai saat online. Android tetap bisa offline, dan datanya tetap sama (disetujui Ryal).
- **Android belum lulus:** pembangunan fitur ditahan dan cara sinkronisasi dibahas ulang, karena offline di Android adalah syarat rilis pertama.
- **Nomor 7 gagal:** tidak boleh naik ke staging atau production sampai diperbaiki.

## Catatan hasil

Setiap uji dicatat di sini: tanggal, tempat, perangkat, hasil tiap nomor, dan masalah yang ditemukan.

### Uji awal, 24 Desember 2026

**Tempat:** Supabase dan PowerSync di laptop, emulator Medium Phone API 37, dan Chrome. Tombol dan ketikan dijalankan oleh skrip.

**Kesimpulan:** nomor 2-5 dan 7-9 lulus. **Nomor 1 belum lulus.** Pengujian dihentikan karena batas waktu 20 menit dari Ryal.

| No | Android | Web | Keterangan |
| --- | --- | --- | --- |
| 1. Tampilan langsung berubah | **Belum lulus**, 39 dari 40 | **Belum lulus**, 38 dari 40 | Umumnya di bawah 0,2 detik. Yang melewati 0,3 detik: 1,01 detik di Android (hapus), serta 0,54 (tambah) dan 0,38 detik (hapus) di web |
| 2. Antar perangkat | Lulus | Lulus | HP ke web paling lama 0,7 detik (5 kali). Web ke HP paling lama 2,7 detik (10 kali) |
| 3. Offline lalu online | Lulus 5 dari 5 | Lulus 5 dari 5 | 10 perubahan sampai dalam 2-7 detik. Satu percobaan Android tidak terukur waktunya. Tambahan: 30 tugas offline sampai semua, tanpa dobel |
| 4. Ditutup saat offline | Lulus 5 dari 5 | Lulus 5 dari 5 | Di web, halamannya dimuat ulang saat server data terputus |
| 5. Mengubah tugas yang sama | Lulus 5 dari 5 | Lulus 5 dari 5 | Kolom berbeda dan kolom sama |
| 7. Data dua akun terpisah | Lulus | Lulus | Ganti akun 12 kali berturut-turut di HP. Database di HP, akses SQL, dan PowerSync juga diperiksa |
| 8. Keluar dari akun | Lulus 5 dari 5 | Lulus 5 dari 5 | Peringatan menyebut 3 perubahan |
| 9. Refresh | Lulus 5 dari 5 | Lulus 5 dari 5 | Pesan offline di HP muncul sekitar 4 detik setelah ditarik |

**Masalah yang ditemukan dan sudah diperbaiki**
1. Masuk lagi ke akun yang sama membuat sinkronisasi tidak tersambung sampai aplikasi dibuka ulang. Perubahan yang tertahan tidak hilang: 30 dari 30 terkirim setelah diperbaiki.
2. Perbaikan pertama untuk masalah nomor 1 membuat layar HP kadang masih menampilkan daftar akun sebelumnya. Cara mengenali pergantian akun lalu diganti. Kedua masalah sekarang dijaga tes otomatis.

**Yang belum selesai**
- Penyebab lonjakan di nomor 1 belum pasti. Dugaan: penyimpanan sesekali menunggu PowerSync yang sedang menulis ke database yang sama.
- Setelah kedua perbaikan itu, nomor 5 diulang 2 kali dan nomor 4 di Android 2 kali, semuanya berhasil. Nomor 3 dan nomor 4 di web tidak diulang, selain uji 30 tugas di Android.

**Catatan percobaan yang tidak dihitung:** beberapa percobaan awal nomor 2 dan 4 gagal karena dua skrip memakai HP bersamaan atau ketikan skrip meleset. Percobaannya diulang satu per satu. Nomor 2 juga sempat terukur 5,4 detik karena skrip lambat membaca layar HP, lalu diukur ulang dari tangkapan layar.

### Uji online singkat, 24 Desember 2026

**Tempat:** server staging, HP Android asli milik Ryal, dan Chrome di laptop. Dijalankan Ryal dengan tangan dan dinilai dengan mata.

**Kesimpulan:** semua yang dicoba lolos. Ini versi singkat, belum 5 kali per nomor dan tanpa pengukur waktu.

| Yang dicoba | Hasil |
| --- | --- |
| Tugas dari HP muncul di web (nomor 2) | Lolos |
| Tugas dari web muncul di HP (nomor 2) | Lolos |
| Mode pesawat, tambah tugas, tutup aplikasi, buka lagi, lalu online (nomor 3 dan 4) | Lolos |
| Akun B di web tidak melihat tugas akun A (nomor 7) | Lolos |
| Centang dan hapus di HP terasa seketika (nomor 1) | Lolos menurut pengamatan Ryal, belum diukur |

**Temuan:** pada percobaan pertama, aplikasi di HP tidak bisa dibuka saat mode pesawat dan menampilkan "You're offline". Dugaan bahwa yang terpasang adalah versi web dari Chrome cocok dengan percobaan ulang: setelah memakai APK, aplikasi terbuka normal tanpa internet. Versi web memang belum mendukung hal ini. Ryal juga merasakan APK lebih cepat daripada versi web di HP.

**Yang belum diuji online:** nomor 5, 8, dan 9, serta pengukuran nomor 1. Dijalankan di uji lengkap tahap 10.

### Uji staging tahap 8 (To-do list), 25 Desember 2026

**Tempat:** server staging, APK di HP Android asli milik Ryal, dan Chrome. Dijalankan Ryal dengan tangan dan dinilai dengan mata.

**Kesimpulan:** Ryal menyatakan tahap 8 lolos uji staging. Hasil tiap nomor tidak dicatat satu per satu, dan tidak memakai pengukur waktu.

**Daftar uji yang disarankan sebelum Ryal menguji:**
1. Tambah tugas di HP lalu muncul di web, dan sebaliknya.
2. Rencanakan Hari Ini yang sudah selesai di HP tidak muncul lagi di web.
3. Tarik tugas ke hari lain di Weekly.
4. Review Minggu, lalu merencanakan minggu depan.
5. Questline dibuat di HP dan tugasnya dicentang di web.
6. Cari dan Kategori.
7. Papan Quest atau Paket Persiapan.
8. Mode pesawat di HP, lalu online lagi.
9. Akun kedua tidak melihat data akun pertama.

**Belum dijalankan:** uji lengkap 5 kali per nomor dan pengukuran kecepatan tampilan (nomor 1). Keduanya tetap dijadwalkan di tahap 10.
