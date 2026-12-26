# Langkah 8.5: Questline

Status: **selesai. Sudah dicoba dan di-commit Ryal, dan lolos uji staging di HP asli dan Chrome** (25 Desember 2026).

Questline adalah pekerjaan besar yang dipecah menjadi langkah kecil, misalnya "Skripsi" atau "UAS Semester 5". Tempatnya di tab **Weekly**, pilihan **Questline**.

## Yang sudah bisa dipakai

**Daftar questline (layar 11).** Setiap kartu menunjukkan bentuk, kategori, tenggat, kemajuan, dan apa yang perlu dikerjakan berikutnya. Yang tenggatnya paling dekat tampil di atas. Questline yang sudah tuntas dilipat di bawah.

**Buat Questline (layar 12), empat langkah:**

1. Nama, hasil akhir, kategori, dan bentuknya: **Bertahap** (berurutan, seperti bab skripsi) atau **Daftar** (tanpa urutan, seperti tugas per mata kuliah).
2. Tenggat, lewat kalender satu bulan. Boleh dikosongkan.
3. Bagian besarnya: 2 sampai 5 milestone untuk Bertahap, atau kelompok bebas untuk Daftar. Bisa diubah namanya, dihapus, dan digeser urutannya.
4. Tugas kecilnya. Hanya bagian pertama yang ditawarkan, sisanya boleh diisi nanti.

**Detail Questline (layar 13 dan 13-2).**

- Bertahap: ada panel "Langkah berikutnya" dengan tombol **Kirim tugas ke minggu ini**. Milestone yang sedang berjalan terbuka, yang lain terlipat.
- Daftar: satu panel per kelompok, dengan tenggat setiap tugas.
- Saat satu milestone selesai, muncul ajakan mengisi milestone berikutnya. Saat semua tugas selesai, muncul pertanyaan apakah questline-nya sudah tuntas.
- Menu titik tiga: ubah, tandai selesai, buka lagi, hapus. Menghapus selalu memperingatkan jumlah tugas di dalamnya (layar 13-3).

**Sambungan ke layar lain:**

- Label nama questline di samping tugasnya, di Hari Ini dan panel Fokus.
- Baris Questline di Tambah Cepat dan Detail Tugas.
- Questline bisa menjadi fokus minggu, dihitung bersama tugas (paling banyak 3).
- Saat menyebar tugas ke hari, langkah dari questline yang menjadi fokus ikut ditawarkan.

## Aturan yang kupilih sendiri

Mohon dicek. Semuanya mudah diubah.

1. Tugas dari questline **Bertahap** baru muncul di "Belum dijadwalkan" setelah dikirim ke minggu ini. Kalau tidak, 11 tugas skripsi langsung memenuhi Weekly. Tugas dari bentuk **Daftar** langsung muncul.
2. "Kirim tugas ke minggu ini" mengirim semua tugas milestone yang sedang berjalan dan belum punya hari.
3. Milestone kosong belum dianggap selesai. Jadi questline tidak akan ditanya "sudah tuntas?" selama masih ada milestone tanpa tugas.
4. Bentuk questline tidak bisa diganti setelah dibuat.
5. Menghapus questline, milestone, atau kelompok tidak punya Urungkan, karena sudah ada peringatan lebih dulu.
6. Tugas baru yang ditambahkan dari questline mengikuti kategori questline-nya, dan harinya kosong.
7. Menekan Batal saat membuat questline menanyakan dulu kalau sudah ada isinya.
8. Persentase dibulatkan, tetapi 100% hanya muncul kalau semua tugas memang selesai.
9. Judul questline di header dipotong setelah 24 huruf, supaya tidak menjadi terlalu kecil. Nama lengkapnya ada di panel pertama.

## Yang sengaja belum ada

- Petunjuk pertama kali (11-2): tahap 10.
- XP dan ikon Paket Persiapan di kiri atas: tahap 9 dan langkah 8.8.
- Tampilan web yang lebar: langkah 8.8.

## Cara mencobanya

1. Buka **Weekly**, pilih **Questline**, tekan **Buat Questline**.
2. Isi nama "Skripsi", pilih **Bertahap**, lanjut, pilih tanggal, lanjut.
3. Tulis dua milestone, lanjut, lalu tulis dua tugas kecil dan tekan **Buat questline**.
4. Di halaman detailnya, tekan **Kirim 2 tugas ke minggu ini**. Kembali ke **Weekly > Minggu**: keduanya ada di "Belum dijadwalkan".
5. Kembali ke questline-nya, centang keduanya. Harus muncul ajakan mengisi milestone kedua.
6. Buat satu lagi dengan bentuk **Daftar**, beri tenggat pada tugasnya, lalu hapus satu kelompok lewat titik tiga. Harus muncul peringatan.
7. Buka **Rencanakan Minggu**, pilih questline sebagai fokus, lanjut. Langkahnya harus ikut bisa disebar ke hari.
8. Matikan internet, ubah sesuatu, nyalakan lagi. Perubahannya harus sampai ke web.

## Hasil tes

- 139 tes otomatis lulus saat langkah ini dibuat. Setelah 8.8, seluruhnya 178 dan lulus semua.
- Emulator Android: buat kedua bentuk questline, kirim ke minggu ini, jadikan fokus minggu, sebar ke hari, dan hapus kelompok. Semua lulus.
- Mode pesawat: satu tugas dan satu questline dibuat saat offline, lalu sampai lengkap ke database setelah online.
- Chrome: buat sampai detail, tersimpan setelah halaman dimuat ulang.
- Satu bug ditemukan dan sudah diperbaiki: tanggal di "Langkah berikutnya" tertulis dengan huruf kecil semua.

**Belum diuji saat itu:** HP asli, staging, dan satu akun yang mengubah questline di HP dan web bersamaan. Catatan: setelah ini ditulis, Ryal menguji tahap 8 di HP asli dan staging, dan lolos. Lihat [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md).
