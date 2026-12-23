# Environment Lokal

Tahap 3 grandplan. Data dari Ryal, 23 Desember 2026. Belum diverifikasi di PC (versi Flutter dan lainnya belum dicek).

| Kebutuhan | Status |
| --- | --- |
| Flutter SDK | Sudah ada |
| Android Studio Rabbit 3 dan plugin-nya | Sudah ada |
| Git, Chrome, Edge | Sudah ada |
| Emulator dan HP Android | Sudah ada |
| Akun Supabase | Belum ada |
| Akun PowerSync | Belum ada |
| Akun Firebase | Belum ada |

**Server Git:** GitHub, akun pribadi Ryal dengan email kampus (menggantikan Gitea kampus).

**PC:** RAM 32 GB, penyimpanan kosong lebih dari 900 GB.

**Cara uji:** sehari-hari di emulator; HP Android untuk pengujian besar.

## Tiga lingkungan terpisah (disetujui, 23 Desember 2026)

| | Lokal | Staging | Production |
| --- | --- | --- | --- |
| Kode (branch Git, GitHub) | branch fitur | `staging` | `main` |
| Database | Supabase di Docker | Proyek Supabase 1 | Proyek Supabase 2 |
| Sinkronisasi | PowerSync di Docker | Instance 1 | Instance 2 |
| Web | Chrome | Proyek Firebase staging | Proyek Firebase production |

- Database lokal dinyalakan dengan `supabase start` (butuh Docker Desktop, sudah ada). Lihat data, SQL, dan relasi di Supabase Studio: `http://localhost:54323`, menu Database > Schema Visualizer.
- Staging dan production dibuka lewat dashboard supabase.com.
- Perubahan database lewat file migration yang sama: lokal, lalu staging, lalu production.
- Production dibuat menjelang rilis agar tidak dijeda karena sepi.

## Masih dibahas

- CI/CD: deploy otomatis ke Firebase saat push.
