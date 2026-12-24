# Rencana Tahap 7: Fondasi

Status: **disetujui Ryal, 24 Desember 2026**, termasuk ID aplikasi `com.rnquestlog.app`. Dikerjakan satu langkah demi satu langkah.

Branch kerja: `build-fondasi`. Target di [grandplan.md](grandplan.md): 30 Desember.

## Hasil akhir tahap ini

Aplikasi masih polos, tetapi "tulang punggungnya" sudah jalan:

1. Bisa daftar, masuk, dan keluar.
2. Ada satu layar tugas sederhana untuk menambah, mencentang, mengubah, dan menghapus tugas.
3. Tugas tersimpan di perangkat, tetap jalan tanpa internet, lalu tersinkron antara Android dan web.
4. Sudah ada versi online percobaan (staging).

Yang **belum** dikerjakan: fitur to-do list lengkap, XP dan level, habit, questline, perkenalan aplikasi, petunjuk pertama kali, menu ganti tema, dan hiasan Relik Kuno.

## Istilah

| Istilah | Artinya |
| --- | --- |
| Migration | File berisi perintah untuk membuat atau mengubah tabel database |
| RLS | Aturan di database agar tiap akun hanya bisa menyentuh datanya sendiri |
| PowerSync | Kurir yang menyamakan data di perangkat dengan data di server |
| Docker | Aplikasi untuk menjalankan server tiruan di laptop |
| CLI | Alat yang dijalankan lewat perintah ketik |
| CI | Pemeriksaan otomatis di GitHub setiap ada pull request |

## Kondisi laptop (dicek 24 Desember)

| Alat | Keadaan |
| --- | --- |
| Flutter 3.47.9 (Dart 3.13.7) | Siap, `flutter doctor` tanpa masalah. Ada versi lebih baru, tetapi tidak diperbarui di tengah proyek |
| Android SDK 37 dan 4 emulator | Siap |
| Chrome, Edge, Node 24, GitHub CLI | Siap |
| Docker Desktop 29.9.3 | Menyala |
| Supabase CLI, PowerSync CLI | **Belum ada**, dipasang di langkah 1 |
| Firebase CLI | **Belum ada**, dipasang di langkah 6 |

## Langkah kerja

Setiap langkah ditutup dengan laporan singkat dan cara mencobanya. Ryal yang commit, lalu lanjut ke langkah berikutnya.

### Langkah 1: Persiapan

- Menambah isi `.gitignore` **sebelum** ada kunci atau file rahasia: `.env`, `.env.*` (kecuali `.env.example`), `*.jks`, `*.keystore`, `key.properties`, `node_modules/`, `build/`, `.dart_tool/`, dan file sementara Flutter serta Supabase.
- Memasang Supabase CLI dan PowerSync CLI **di dalam proyek** (dicatat di `package.json`), bukan untuk seluruh laptop. Versinya terkunci, sehingga sama di laptop dan di GitHub.
- Unduhan yang terjadi: dua alat itu, paket Flutter, gambar Docker (beberapa GB), serta huruf Cinzel dan Roboto Condensed.

### Langkah 2: Kerangka aplikasi

- Proyek Flutter untuk Android dan web di folder utama repo, berdampingan dengan `docs/` dan `wireframe/`.
- Folder kode sesuai [arsitektur.md](../rancangan-aplikasi/arsitektur.md): `core/`, `features/`, `game/`.
- Empat tab (Hari Ini, Weekly, Habit, Karakter) berisi halaman kosong, plus tombol tambah di tengah.
- Warna dan huruf dasar Relik Kuno, terang dan gelap, mengikuti perangkat.
- Bahasa Indonesia dan Inggris, mengikuti perangkat.

**Selesai jika:** aplikasi terbuka di emulator dan Chrome, keempat tab bisa dipindah, dan bahasa serta tema berubah mengikuti perangkat.

### Langkah 3: Database lokal

- Supabase lokal di Docker.
- Migration untuk **10 tabel** sesuai [database.md](../rancangan-aplikasi/database.md). Rancangannya sudah final, jadi dibuat sekaligus.
- RLS di semua tabel.
- Saat akun dibuat, server otomatis membuat profil dan 4 kategori bawaan.
- Data contoh dua akun (A dan B) untuk pengujian.
- Tes otomatis: akun B mencoba membaca dan mengubah data akun A, dan harus gagal.

**Selesai jika:** tabel terlihat di Supabase Studio (`http://localhost:54323`) dan tes dua akun lolos.

### Langkah 4: Daftar, masuk, keluar

- Layar Daftar dan Masuk sesuai wireframe: email, password minimal 8 karakter berisi huruf dan angka, serta konfirmasi password.
- Tetap masuk setelah aplikasi ditutup.
- Tombol Keluar (sementara di tab Karakter).

**Selesai jika:** bisa daftar, keluar, dan masuk lagi di Android dan web, dan pesan salah tampil dalam dua bahasa.

### Langkah 5: Sinkronisasi dan uji awal (bagian paling berisiko)

- PowerSync dijalankan lokal di Docker, disambungkan ke Supabase lokal.
- Aturan sinkronisasi: perangkat hanya mengunduh data milik akun yang masuk.
- Layar tugas sederhana di tab Hari Ini.
- Tarik ke bawah untuk refresh (web: tombol refresh).
- Peringatan saat Keluar kalau masih ada perubahan yang belum terkirim.
- Menjalankan uji nomor 1-5 dan 7-9 di [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md), dan hasilnya dicatat di sana.

**Selesai jika:** semua nomor itu lulus 5 dari 5. Jika web belum lulus setelah satu hari, web memakai mode online saja (sudah disetujui). Jika Android belum lulus, pekerjaan berhenti dan dibahas dulu.

### Langkah 6: Staging dan cek otomatis

- Ryal membuat proyek di Supabase, PowerSync, dan Firebase (paket gratis) dengan panduan. Password dan kunci rahasia dimasukkan Ryal sendiri.
- Konfirmasi email dimatikan di Supabase staging (sudah disetujui).
- GitHub Actions: setiap pull request diperiksa kualitas kodenya, dites, dan dipastikan bisa dibuat.
- Tombol "Siapkan rilis staging" dan pembaruan otomatis saat masuk `staging`, sesuai [environment.md](environment.md).
- Branch `staging` dibuat tanpa `docs/` dan `wireframe/`. `main` dibuat ulang sebagai branch kosong tanpa riwayat (*orphan*). Perintah Git-nya disiapkan untuk dijalankan Ryal.
- Uji online di HP asli dan web.

**Selesai jika:** tugas yang dibuat di HP asli muncul di web staging, dan sebaliknya.

## Catatan hasil

### Langkah 1: Persiapan (selesai dikerjakan, 24 Desember)

- `.gitignore` ditambah. Sudah dicek: file rahasia dan folder sementara diabaikan, sedangkan `package.json` dan `pubspec.lock` tetap ikut Git.
- Supabase CLI 3.8.0 dan PowerSync CLI 0.10.7 terpasang di proyek dan bisa dijalankan.
- Setelah mengambil repo di komputer lain, jalankan `npm ci` untuk memasang alat yang sama.
- `npm audit` melaporkan 32 peringatan. Yang tingkatnya tinggi ada di dalam alat bawaan PowerSync CLI, bukan di aplikasi yang dipakai pengguna.

### Langkah 2: Kerangka aplikasi (selesai dikerjakan, 24 Desember)

- Proyek Flutter untuk Android dan web dibuat, dengan ID `com.rnquestlog.app` dan nama tampil RN Quest Log.
- Empat tab, tombol tambah, tema terang dan gelap, huruf Cinzel dan Roboto Condensed, serta dua bahasa sudah jalan. Bahasa perangkat selain Indonesia memakai Bahasa Inggris.
- Diuji di emulator Medium Phone API 37 dan di web: pindah tab, tema, bahasa, dan tombol tambah. Enam tes otomatis lolos.
- Temuan yang sudah diperbaiki: tombol tambah ikut naik saat pesan muncul di bawah layar.
- Build Android yang dijalankan Claude Code gagal ("Unable to establish loopback connection") jika memakai folder sementara bawaan Windows. Jalan keluarnya memakai `C:\Users\Public\rnq-tmp`. Belum diketahui apakah terminal Ryal juga terkena.
- Belum ada: tata letak khusus layar lebar di web, ikon aplikasi, dan hiasan Relik Kuno.

### Langkah 3: Database lokal (selesai, 24 Desember)

- Ryal menyalakan Supabase lokal dan menjalankan tiga file migration: tabel, aturan akses, dan otomatisasi. Sepuluh tabel ada, dan RLS aktif di semuanya.
- Tes otomatis lolos 21 dari 21. Lewat jalur yang dipakai aplikasi, akun B hanya melihat tugasnya sendiri, dan pengunjung yang belum masuk ditolak.
- Rincian yang diputuskan saat menulis tabel:
  - Kategori bawaan tidak bisa diubah atau dihapus oleh pengguna.
  - Jika nama karakter kosong saat mendaftar, dipakai bagian email sebelum tanda @.
  - `seen_hints` dan `schedule_days` disimpan sebagai teks yang dipisah koma, supaya mudah disinkronkan.

| Keperluan | Perintah |
| --- | --- |
| Menyalakan | `npx supabase start -x "logflare,vector"` |
| Mematikan, data tetap ada | `npx supabase stop` |
| Menerapkan migration baru | `npx supabase migration up` |
| Mengulang dari nol dengan data contoh (**menghapus isi database lokal**) | `npx supabase db reset` |
| Menjalankan tes | `npx supabase test db` |

Akun contoh dan password-nya ada di `supabase/seed.sql`. Repo ini publik, jadi sebelum staging dibuat, password akun contoh di sana harus diganti dengan yang tidak tertulis di repo.

### Langkah 4: Daftar, masuk, keluar (selesai dikerjakan, 24 Desember)

**Yang dibuat**
- Layar Masuk dan Daftar sesuai wireframe 01, 02, dan 02-2, dalam bahasa Indonesia dan Inggris.
- Tab Karakter sementara berisi nama, email, dan tombol Keluar.
- Pengguna yang belum masuk selalu dibawa ke layar Masuk. Yang sudah masuk tetap masuk walau aplikasi ditutup.
- Aplikasi terhubung ke Supabase di laptop tanpa pengaturan tambahan. Alamat untuk staging dan production diisi nanti di langkah 6.

**Yang diuji**
- 13 tes otomatis lolos.
- Di Medium Phone API 37: daftar, masuk, keluar, tetap masuk setelah aplikasi ditutup, password salah, email sudah terdaftar, popup syarat password, tanpa internet lalu Coba lagi, dan pesan dalam dua bahasa.
- Di web: daftar, popup syarat password, tetap masuk setelah halaman dimuat ulang, keluar, lalu masuk lagi.

**Yang belum diuji**
- Syarat password di sisi server. Pengaturannya sudah diubah di `supabase/config.jsonc`, tetapi baru berlaku setelah Supabase dimatikan dan dinyalakan lagi.

**Catatan**
- Saat pengujian, layar emulator macet: gambarnya berhenti, dan aplikasi Pengaturan pun ikut macet. Pengujian diteruskan dengan membaca isi layar, bukan melihat gambarnya. Tampilan Daftar di Android belum sempat dilihat langsung.
- Logo di layar Masuk belum dipasang, karena file logonya dikerjakan di thread lain dan belum di-commit.
- Bagian `analytics` (pencatat log) Supabase lokal dimatikan di pengaturan. Perintah menyalakannya tetap sama seperti di tabel langkah 3.
- Akun uji `uji.android@contoh.test` dan `uji.web@contoh.test` ada di database lokal. Keduanya hilang saat `npx supabase db reset`.

### Langkah 5: Sinkronisasi (dikerjakan 24 Desember, uji nomor 1 belum lulus)

**Yang dibuat**
- PowerSync berjalan di Docker laptop dan tersambung ke Supabase lokal. Tiap perangkat hanya mengunduh data milik akun yang masuk.
- Tab Hari Ini berisi daftar tugas sederhana: tambah, centang, ganti nama (ketuk namanya), dan hapus.
- Baris status di atas daftar: "Semua tersimpan", "Menyinkronkan...", atau "Offline, 3 perubahan menunggu".
- Tarik ke bawah untuk refresh di HP, tombol refresh di web.
- Peringatan saat Keluar kalau ada perubahan yang belum terkirim. Tombol utamanya Batal.
- Setiap akun punya file database sendiri di perangkat, dan isinya dihapus saat Keluar.

**Hasil uji** ada di [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md).

**Perintah PowerSync** (Supabase harus menyala lebih dulu)

| Keperluan | Perintah |
| --- | --- |
| Menyalakan | `npx powersync docker start` |
| Mematikan, data tetap ada | `npx powersync docker stop` |
| Memeriksa keadaan | `npx powersync status` |

Urutan mematikan: PowerSync dulu, baru Supabase. Cara mengulang database dari nol (`npx supabase db reset`) saat PowerSync terpasang **belum diuji**, jadi jangan dijalankan dulu.

**Flutter harus dipanggil dari alamat tanpa spasi**

Paket database PowerSync gagal dibangun kalau alamat Flutter mengandung spasi, seperti `C:\Users\Ryal Naufal\...`. Pesan salahnya: `'C:\Users\Ryal' is not recognized`. Flutter-nya tidak dipindah; hanya dibuat jalan pintas folder di `C:\Users\Public\rnq-flutter`. Pakai alamat itu untuk menjalankan Flutter dan sebagai Flutter SDK path di Android Studio.

**Yang perlu diingat**
- `web/sqlite3.wasm` dan `web/powersync_db.worker.js` adalah mesin database untuk web. Keduanya ikut Git dan harus diunduh ulang setiap kali versi PowerSync dinaikkan.
- Di web, membuka ulang halaman **tanpa internet sama sekali** belum didukung, karena file halamannya masih diambil dari server. Yang sudah jalan: halaman tetap terbuka saat internet putus, dan perubahannya tidak hilang.
- Tampilan lengkap Hari Ini dan animasi tarik bergaya Relik Kuno dibuat di tahap 8.

### Langkah 6: Staging dan cek otomatis (selesai, 24 Desember)

Dibagi menjadi enam bagian. Setiap bagian diperiksa dan di-commit Ryal dulu.

| Bagian | Isi | Keadaan |
| --- | --- | --- |
| A | Cek otomatis di GitHub | Selesai, 5 dari 5 cek lolos di GitHub |
| B | Proyek Supabase, PowerSync, dan Firebase | Selesai |
| C | Pembaruan otomatis ke staging dan tombol "Siapkan rilis staging" | Selesai. Rilis pertama berhasil dalam 7,5 menit |
| D | Kunci rahasia di GitHub Secrets | Selesai, lima kunci |
| E | Branch `staging` dan `main` | Selesai |
| F | Uji online di HP asli dan web | Selesai, uji singkat lolos |

**Bagian A: cek otomatis** (`.github/workflows/cek.yml`)

Berjalan sendiri di setiap pull request, atau lewat tombol **Run workflow** di tab Actions. Isinya lima pemeriksaan:

1. **Aturan branch:** pull request ke `staging` hanya boleh dari `rilis-staging`, dan ke `main` hanya boleh dari `staging`.
2. **Kualitas kode dan tes:** kerapian penulisan, kesalahan kode, dan tes otomatis aplikasi.
3. **Tes database:** membuat database dari file migration, lalu memastikan akun B tidak bisa menyentuh data akun A.
4. **Web bisa dibuat.**
5. **Android bisa dibuat.**

Pemeriksaan ini tidak memakai kunci rahasia dan tidak mengubah apa pun di luar GitHub.

**Bagian B: server staging** (semua paket gratis)

| Layanan | Nama | Lokasi |
| --- | --- | --- |
| Supabase | `rn-questlog-staging` | Singapura |
| PowerSync | `rn-questlog`, instance **Development** | Jepang (Singapura tidak tersedia) |
| Firebase | `rn-questlog-staging`, alamat `https://rn-questlog-staging.web.app` | Diatur Google |

- PowerSync masuk ke Supabase memakai pengguna khusus `powersync_role` yang hanya bisa membaca. Password-nya disimpan Ryal.
- Supabase dan PowerSync gratis **tertidur kalau sekitar seminggu tidak dipakai**. Bangunkan lewat dashboard masing-masing.
- Jangan pernah menjalankan `npx supabase db reset` dengan `--remote`, karena isi database online akan terhapus.

**Bagian C: rilis ke staging**

Cara merilis:

1. Buka tab **Actions** di GitHub, pilih **Siapkan rilis staging**, lalu **Run workflow**. Isi `development` disalin ke branch `rilis-staging` tanpa `docs/`, `wireframe/`, dan `mockup-hi-fi/`.
2. Buka hasilnya, lalu klik tautan **Buat pull request ke staging**.
3. Tunggu lima cek otomatis hijau, lalu Ryal menekan **Merge**.
4. **Perbarui staging** berjalan sendiri: database dulu, lalu aturan sinkronisasi, lalu web dan APK dibuat bersamaan. Kalau database atau sinkronisasi gagal, web dan APK tidak dibuat.
5. APK diunduh dari halaman hasil **Perbarui staging**, bagian **Artifacts**. Disimpan 30 hari.

| Berkas | Gunanya |
| --- | --- |
| `.github/workflows/siapkan-rilis-staging.yml` | Tombol rilis |
| `.github/workflows/perbarui-staging.yml` | Pembaruan otomatis |
| `config/staging.json` | Alamat server staging. Isinya memang boleh publik, bukan rahasia |
| `firebase.json` | Pengaturan web: browser selalu memeriksa versi terbaru |
| `android/app/build.gradle.kts` | Memakai kunci tanda tangan tetap kalau tersedia. Di laptop tetap memakai kunci debug |

Rahasia yang diisi di bagian D, di GitHub environment `staging` (hanya bisa dipakai branch `staging`): `SUPABASE_ACCESS_TOKEN`, `POWERSYNC_TOKEN`, `FIREBASE_SERVICE_ACCOUNT`, `ANDROID_KEYSTORE_BASE64`, dan `ANDROID_KEYSTORE_PASSWORD`.

Menjalankan aplikasi di laptop dengan server staging: tambahkan `--dart-define-from-file=config/staging.json` pada `flutter run`.

**Yang harus disimpan Ryal**
- File `rnquestlog-staging.jks` beserta password-nya. Kalau hilang, APK staging baru tidak bisa dipasang menimpa yang lama. Kunci production dibuat terpisah nanti.
- Token Supabase punya masa berlaku. Kalau **Perbarui staging** tiba-tiba gagal di bagian database, periksa masa berlakunya lebih dulu.

**Bagian E: branch rilis**

`staging` dan `main` berawal dari satu commit kosong yang sama, tanpa riwayat `development`. `main` dibiarkan kosong sampai rilis production.

**Bagian F: uji online**

Hasilnya ada di [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md). Untuk menguji di HP, pakai APK. Jangan pakai tombol "Install" di Chrome, karena itu memasang versi web yang tidak bisa dibuka tanpa internet. Cara membedakannya: ikon APK bernama **RN Quest Log**, sedangkan versi web bernama **Quest Log**.

**Yang belum selesai dari Fondasi**
- Uji nomor 1 (kecepatan tampilan) belum diukur di HP asli. Ryal menilainya cepat dengan mata.
- Uji online lengkap, 5 kali per nomor, belum dijalankan.
- Ikon aplikasi dan ikon web masih bawaan Flutter. Logo finalnya sudah ada di `mockup-hi-fi/`.

**Keputusan lain**
- Akun contoh A dan B tidak dikirim ke staging, karena password-nya tertulis di repo publik. Akun uji di staging didaftarkan lewat aplikasi.
- Uji nomor 1 (kecepatan tampilan) dibiarkan dulu atas keputusan Ryal, dan diukur lagi di HP asli.

## Risiko

| Risiko | Penanganan |
| --- | --- |
| Dokumentasi PowerSync tidak memberi contoh langsung untuk pasangan "PowerSync lokal + Supabase lokal", terutama cara PowerSync memeriksa tanda masuk pengguna | Dicoba paling awal di langkah 5. Kalau buntu setengah hari, usulannya memakai PowerSync dan Supabase staging untuk uji sinkronisasi (perlu persetujuan Ryal) |
| Dukungan web PowerSync masih beta | Rencana cadangan mode online sudah disetujui |
| Emulator tidak mengenal `localhost` laptop | Port diteruskan dengan perintah `adb reverse` |
| HP asli tidak bisa memakai server di laptop | HP asli diuji di staging (langkah 6) |
| CLI PowerSync masih beta | Kalau bermasalah, memakai file Docker Compose buatan sendiri |

## Yang disetujui kalau rencana ini disetujui

1. Langkah 1 sampai 6 di atas, dikerjakan berurutan.
2. Unduhan di langkah 1 dan Firebase CLI di langkah 6.
3. **ID aplikasi Android:** `com.rnquestlog.app`. ID ini tidak bisa diganti setelah aplikasi terbit di Play Store, jadi koreksi sekarang jika ingin yang lain.

Semua commit, push, dan merge tetap dikerjakan Ryal.

## Sumber

- [PowerSync: menjalankan secara lokal](https://docs.powersync.com/self-hosting/local-development)
- [PowerSync: Flutter web](https://docs.powersync.com/client-sdks/frameworks/flutter-web-support)
- [PowerSync dengan Supabase](https://docs.powersync.com/integrations/supabase/guide)
- [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started)
