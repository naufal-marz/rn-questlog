# Grandplan

Gambaran besar dari awal sampai pengumpulan. Tiap tahap dirinci dan didiskusikan saat gilirannya. **Tenggat: 6 Januari 2027.** Tanggal di bawah masih usulan.

| Tahap | Isi | Hasil | Target |
| --- | --- | --- | --- |
| 1. Grandplan | Sepakati urutan besar | Dokumen ini disetujui | 23 Des |
| 2. Rancangan aplikasi dan fitur | Fitur, alur pengguna, aturan XP/level dan habit | Daftar fitur rilis pertama yang dikunci | 24-25 Des |
| 3. Environment lokal | Flutter, Android Studio, emulator/HP, Claude Code, akun Supabase, PowerSync, Firebase | Panduan setup yang sudah dicoba | 26 Des |
| 4. Wireframe | Fokus UX dan alur pengguna agar navigasi mudah dan nyaman | Wireframe disetujui | 27 Des |
| 5. Desain UI | Tampilan (warna, huruf, komponen) dan mockup Hi-Fi | Mockup Hi-Fi disetujui | 28 Des |
| 6. Arsitektur dan database | Struktur kode, tabel, aturan sinkronisasi | Dokumen rancangan disetujui | 29 Des |
| 7. Fondasi | Proyek Flutter, login, uji sinkronisasi offline di Android dan web | Login dan sinkronisasi jalan | 30 Des |
| 8. To-do list | Fitur tugas lengkap | To-do list bisa dipakai | 31 Des - 1 Jan |
| 9. Gamifikasi dan habit tracker | Versi dasar ([rincian](gamifikasi-habit.md)) | XP/level dan streak jalan | 2-3 Jan |
| 10. Uji dan perbaikan | Android, web, kondisi offline, serta easter egg Tingle | Daftar bug penting selesai | 4 Jan |
| 11. Rilis dan pengumpulan | Web ke Firebase Hosting, APK, dokumen tugas | Terkumpul | 5 Jan (6 Jan cadangan) |

## Catatan

- Tahap 1-6 hanya diskusi, dokumen, dan desain. Kode mulai di tahap 7.
- Sebelum menulis kode, Claude Code menjabarkan rencananya dan menunggu persetujuan Ryal. Git diurus Ryal.
- Risiko terbesar adalah sinkronisasi offline, apalagi di web (dukungan PowerSync masih beta). Karena itu diuji di awal tahap 7.
- Jadwalnya padat. Kalau tertinggal, yang dikurangi lebih dulu adalah kedalaman gamifikasi dan habit tracker.
