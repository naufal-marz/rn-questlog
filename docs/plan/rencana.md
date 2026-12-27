# Rencana Aplikasi To-Do List Gamifikasi

Diperbarui: 23 Desember 2026. **Tenggat: 6 Januari 2027.**

## Tujuan

Tujuan utama dan urutan prioritas: [tujuan-utama.md](../tujuan-utama.md).

Aplikasi to-do list dan habit tracker untuk pekerja muda, agar lebih terorganisir dan termotivasi. Awalnya tugas kuliah, dan bisa dikembangkan menjadi aplikasi sungguhan.

## Isi rilis pertama

Daftar fitur versi dasar masih usulan.

**To-do list (paling lengkap)**
- Buat, lihat, ubah, hapus tugas
- Tandai selesai, tenggat, prioritas
- Kategori, tampilan "Hari ini" dan "Akan datang"

**Gamifikasi RPG (dasar)**
- Tugas selesai memberi XP, XP menaikkan level

**Habit tracker (dasar)**
- Kebiasaan baik atau buruk, catatan harian, streak

**Akun dan data**
- Daftar dan masuk dengan email kampus + password
- Bisa dipakai offline, tersinkron otomatis saat ada koneksi

**Pengingat**
- Notifikasi di Android untuk rencana pagi, Daily Quest, dan Review Minggu. Awalnya ditunda, lalu Ryal memasukkannya ke rilis 1.0.0 (27 Desember 2026). Dikerjakan di tahap 10.

## Teknologi

| Bagian | Pilihan |
| --- | --- |
| Framework | Flutter (Dart), Android dan web |
| IDE | Android Studio |
| Database dan auth | Supabase (PostgreSQL) |
| Sinkronisasi offline | PowerSync |
| Hosting web | Firebase Hosting (gratis) |
| Git | GitHub, sepenuhnya diurus Ryal |

## Dua hal yang perlu diuji lebih dulu

### 1. Daftar dengan email kampus

Pengguna mendaftar dengan email kampus, jadi tidak perlu email buatan. **Konfirmasi email dimatikan** di dashboard Supabase untuk rilis pertama (disetujui).

- Alasannya: pengirim email bawaan Supabase hanya mengirim ke anggota tim proyek, maksimal 2 email per jam. Jika konfirmasi aktif, teman sekelas tidak bisa mendaftar.
- Akibatnya: alamat email tidak diverifikasi, dan fitur lupa password belum ada.
- Jika nanti perlu verifikasi, pasang layanan SMTP sendiri.
- Daftar dan login pertama tetap butuh internet. Offline berlaku setelah login.

Sumber: [SMTP Supabase](https://supabase.com/docs/guides/auth/auth-smtp), [Password-based Auth](https://supabase.com/docs/guides/auth/passwords.md)

### 2. Offline dan sinkronisasi otomatis

Ini risiko terbesar terhadap tenggat.

| Cara | Kelebihan | Kekurangan |
| --- | --- | --- |
| **PowerSync (dipilih)** | Penyimpanan lokal dan sinkronisasi sudah disediakan | Satu layanan tambahan; dukungan web masih beta |
| Buat sendiri (database lokal + antrean sinkron) | Tidak ada layanan tambahan | Kode lebih banyak dan lebih rawan bug |

Paket gratis PowerSync: sinkron 2 GB per bulan, 50 koneksi bersamaan, dan dinonaktifkan setelah 1 minggu tidak dipakai. Supabase gratis juga dijeda setelah 1 minggu tidak aktif. **Cek keduanya sebelum demo.**

Sumber: [harga PowerSync](https://powersync.com/pricing.md), [Flutter web PowerSync](https://docs.powersync.com/client-sdks/frameworks/flutter-web-support.md), [harga Supabase](https://supabase.com/pricing.md)

## Jadwal

Lihat [grandplan.md](grandplan.md).

## Aturan kerja

Sebelum menulis kode, Claude Code menjabarkan apa yang akan dikerjakan dan menunggu persetujuan Ryal.
