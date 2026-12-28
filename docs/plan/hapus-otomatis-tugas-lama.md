# Hapus otomatis tugas lama

Status: **ditunda sampai tahap 10 selesai.** Aturannya sudah disetujui Ryal, 28 Desember 2026. Belum ada kode yang dibuat.

## Tujuan

Supaya database tidak terus membesar oleh tugas lama yang sudah tidak dipakai.

## Aturan yang disetujui

Yang dihapus otomatis hanya tugas yang **sudah selesai atau ditandai Terlewat lebih dari satu tahun**.

Yang selalu disimpan:

- Tugas yang belum selesai, setua apa pun.
- Tugas di questline yang masih berjalan, supaya persentase kemajuannya tidak berubah.
- Semua XP, jadi level tidak pernah turun.

## Gambaran cara kerjanya

- Supabase menjalankan satu pembersihan terjadwal di server (tugas yang berjalan sendiri pada jam tertentu). Tidak ada layanan tambahan dan tidak ada biaya tambahan.
- Penghapusannya ikut tersinkron ke HP dan web.
- Sub-tugas ikut terhapus bersama tugasnya.

## Akibat yang perlu diketahui

- Riwayat Weekly yang lebih tua dari satu tahun menjadi kosong.
- Aplikasi mulai dipakai Desember 2026, jadi belum ada tugas yang memenuhi syarat sebelum akhir 2027. Karena itu, menundanya aman.

## Yang dibahas saat mulai dikerjakan

- Questline yang sudah selesai akan kehilangan daftar tugasnya setelah satu tahun, sehingga hitungannya bisa tertulis 0 tugas. Perlu diputuskan: questline-nya ikut dihapus, atau jumlah tugasnya disimpan.
- Tanda Terlewat sendiri belum ada di aplikasi. Bagian aturan itu berlaku setelah fiturnya dibuat.
