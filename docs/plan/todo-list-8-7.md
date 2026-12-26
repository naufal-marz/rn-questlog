# Langkah 8.7: Cari, Filter, dan Kategori

Status: **selesai. Sudah dicoba dan di-commit Ryal, dan lolos uji staging di HP asli dan Chrome** (25 Desember 2026).

## Yang sudah bisa dipakai

**Cari dan Filter (layar 07).** Dibuka lewat ikon kaca pembesar di kanan atas Hari Ini dan Weekly.

- Kotak pencarian langsung aktif, dan hasilnya muncul sambil mengetik.
- Empat filter: status, kategori, prioritas, dan questline. Filter yang aktif menampilkan pilihannya.
- Hasil dibagi dua: Belum selesai dan Selesai. Tugas bisa langsung dicentang, atau diketuk untuk membuka Detail Tugas.
- Pencarian terakhir bisa dipakai lagi dengan sekali ketuk.
- Kalau tidak ketemu, ada pesan singkat dan tombol untuk menghapus filternya.

**Kategori (layar 19).** Dibuka dari tab Karakter, atau dari pilihan kategori di Detail Tugas ("Atur kategori").

- Tambah, ubah, dan hapus kategori buatan sendiri, lalu pasangkan ke salah satu class.
- Saat dihapus, isinya pindah ke kategori bawaan dengan class yang sama. Tidak ada tugas yang ikut terhapus.

## Aturan yang kupilih sendiri

1. Yang dicari hanya nama tugas, bukan catatan atau sub-tugasnya.
2. Kalau mengetik beberapa kata, semuanya harus ada di nama tugas, dengan urutan bebas.
3. Hasil yang belum selesai diurutkan dari tanggal terdekat. Yang tanpa tanggal ada di bawah.
4. Pencarian terakhir menyimpan paling banyak lima kata, hanya di perangkat itu, dan terhapus saat Keluar. Katanya disimpan saat hasilnya dibuka atau tombol cari di keyboard ditekan.
5. Filter Questline hanya muncul kalau sudah ada questline.
6. Menghapus kategori selalu didahului peringatan, dan tidak ada Urungkan.
7. Nama kategori boleh sama dengan yang sudah ada.

## Yang sengaja belum ada

- Tulisan "+25 XP" di hasil yang selesai, dan bonus XP 20% yang disebut di layar Kategori: tahap 9, bersama XP.
- Tab Karakter masih sementara. Tombol Kategori pindah ke Pengaturan di tahap 9.

## Cara mencobanya

1. Buka Hari Ini, ketuk kaca pembesar, lalu ketik sebagian nama tugas.
2. Pasang filter Status dan Kategori. Tombolnya harus berubah warna dan menampilkan pilihannya.
3. Ketik kata yang tidak ada. Harus muncul "Tidak ketemu" dan tombol hapus filter.
4. Buka satu hasil, tutup, kosongkan kotaknya. Katanya harus ada di Pencarian terakhir.
5. Buka tab Karakter, **Kategori**, **Tambah kategori**. Buat "Organisasi" dengan class Warrior.
6. Pakai kategori itu di sebuah tugas, lalu hapus kategorinya. Tugasnya harus pindah ke Kerja.

## Hasil tes

- 178 tes otomatis lulus.
- Emulator Android: pencarian, filter, pencarian terakhir, dan "Tidak ketemu" lulus.
- Kategori ditambah, dipakai, diubah, lalu dihapus. Tugasnya pindah ke kategori bawaan yang benar, juga di database.
- Kategori yang dibuat saat offline sampai ke database setelah online.
- Satu perbaikan: tombol "Hapus filter" tadinya ikut menghapus kata yang diketik. Sekarang hanya filternya.

**Belum diuji saat itu:** HP asli dan staging. Catatan: setelah ini ditulis, Ryal menguji tahap 8 di HP asli dan staging, dan lolos. Lihat [uji-sinkronisasi.md](../pengujian/uji-sinkronisasi.md).
