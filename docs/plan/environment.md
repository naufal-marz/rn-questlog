# Environment Lokal

Tahap 3 grandplan. Data dari Ryal, 23 Desember 2026. Diverifikasi di PC pada 24 Desember 2026; rinciannya di [fondasi.md](fondasi.md).

| Kebutuhan | Status |
| --- | --- |
| Flutter SDK | Sudah ada (3.47.9) |
| Android Studio Rabbit 3 dan plugin-nya | Sudah ada |
| Git, Chrome, Edge | Sudah ada |
| Emulator dan HP Android | Sudah ada |
| Akun Supabase | Sudah ada, belum ada proyek |
| Akun PowerSync | Sudah ada, belum ada proyek |
| Akun Firebase | Sudah ada, belum ada proyek |

**Server Git:** GitHub, akun pribadi Ryal dengan email kampus (menggantikan Gitea kampus).

**PC:** RAM 32 GB, penyimpanan kosong lebih dari 900 GB.

**Cara uji:** sehari-hari di emulator; HP Android untuk pengujian besar.

## Tiga lingkungan terpisah (disetujui, 23 Desember 2026)

| | Lokal | Staging | Production |
| --- | --- | --- | --- |
| Kode (branch Git, GitHub) | branch fitur dan `development` | `staging` | `main` |
| Database | Supabase di Docker | Proyek Supabase 1 | Proyek Supabase 2 |
| Sinkronisasi | PowerSync di Docker | Instance 1 | Instance 2 |
| Web | Chrome | Proyek Firebase staging | Proyek Firebase production |

- Database lokal dinyalakan dengan `supabase start` (butuh Docker Desktop, sudah ada). Lihat data, SQL, dan relasi di Supabase Studio: `http://localhost:54323`, menu Database > Schema Visualizer.
- Staging dan production dibuka lewat dashboard supabase.com.
- Perubahan database lewat file migration yang sama: lokal, lalu staging, lalu production.
- Production dibuat menjelang rilis agar tidak dijeda karena sepi.

## Alur branch dan CI/CD (disetujui, 24 Desember 2026)

```
branch fitur -> development -> staging -> main
                 (lokal)       (online)   (production)
```

| Branch | Dipakai untuk | Syarat naik ke tahap berikutnya |
| --- | --- | --- |
| Fitur | Mengerjakan satu fitur | Cek otomatis lolos |
| `development` | Pengetesan lokal | Fitur lolos dicoba di emulator dan Chrome |
| `staging` | Pengetesan online | Lolos di HP asli dan web, termasuk sinkronisasi dan offline |
| `main` | Production, dipakai pengguna | Rilis |

**Aturan Ryal (24 Desember 2026):** `staging` hanya boleh menerima dari `development`, dan `main` hanya boleh menerima dari `staging`. Karena `staging` tidak memuat `docs/`, `wireframe/`, dan `mockup-hi-fi/`, isi `development` dibersihkan dulu di branch sementara `rilis-staging`. Pull request yang melanggar aturan ini ditandai gagal secara otomatis.

Repo GitHub bersifat publik. Pekerjaan otomatis memakai GitHub Actions:
- **Setiap pull request:** cek kualitas kode, jalankan tes, dan pastikan aplikasi bisa dibuat.
- **Masuk ke `staging`:** database dan web staging langsung diperbarui, dan APK dibuat untuk dites.
- **Masuk ke `main`:** rilis menunggu Ryal menekan tombol.

Dibuat bertahap: cek otomatis dan staging lebih dulu, tombol production menjelang rilis. Semua commit, push, dan merge dikerjakan Ryal.

### Aturan rilis ke production

1. Pilih jam sepi. Usulan awal malam hari, disesuaikan setelah ada data pemakaian.
2. Cadangkan database sebelum rilis.
3. Urutannya: database, aturan sinkronisasi, lalu aplikasi.
4. Perubahan database hanya menambah, tidak menghapus atau mengganti nama kolom.
5. Kalau web bermasalah, kembalikan ke versi sebelumnya lewat Firebase.
6. Tidak ada rilis dalam 24 jam sebelum demo, kecuali perbaikan darurat.

### Tambahan dari Ryal

- Branch `staging` dan `main` hanya berisi file untuk build aplikasi. Folder seperti docs/ dan wireframe/ tidak ikut.
- Database tiap environment terpisah, dengan jalur untuk mencocokkannya.
- Staging dan production punya domain masing-masing.

### Perpindahan data antar environment (disetujui, 24 Desember 2026)

| Yang dipindah | Arah | Aturan |
| --- | --- | --- |
| Struktur (tabel, kolom, aturan akses) | Lokal ke staging ke production | Otomatis lewat file migration |
| Data dummy | Lokal dan staging | Dari satu file yang sama |
| Data production | Turun ke lokal atau staging | Email, nama, dan isi tugas disamarkan dulu. Dibuat setelah rilis |
| Data lokal | Naik ke production | **Tidak boleh**, karena bisa mencampur atau menimpa data pengguna |

### Tombol "Siapkan rilis staging"

Tombol **Run workflow** di tab Actions GitHub. Isinya file resep buatan kita di `.github/workflows/`, yang ditulis di tahap kode.

1. Isi `development` disalin ke branch sementara `rilis-staging`.
2. docs/, wireframe/, dan mockup-hi-fi/ dibuang dari salinan itu.
3. Ryal membuka pull request ke `staging` lewat tautan yang disediakan. Pull request buatan GitHub sendiri tidak menjalankan cek otomatis, jadi harus dibuka Ryal.
4. Cek kualitas dan tes berjalan di pull request itu.
5. Ryal memeriksa dan menekan Merge.

Dari `staging` ke `main` cukup merge biasa.

### Nama dan alamat

Nama aplikasi: **RN Quest Log**. Alamat web staging: `rn-questlog-staging.web.app`. Rencana alamat production: `rn-questlog.web.app`, baru pasti saat proyeknya dibuat.

Aplikasi Android menampilkan alamat web ini (lihat [daftar-layar.md](../rancangan-aplikasi/daftar-layar.md), bagian Alamat versi web). Karena itu alamatnya diatur per lingkungan: APK staging menampilkan alamat staging, dan APK rilis menampilkan alamat production.
