-- ============================================================
-- p09_agregasi_25430005.sql
-- Milestone Proyek 9 - Laporan ringkasan Perpustakaan Putri Dewi
-- Nama : Putri Nur Rahma Dewi | NIM : 25430005 | Kelas : A
-- Basis data : perpus_25430005 (data Milestone 6: 60 peminjaman, 10 x P dengan P = 6)
-- Server : MySQL 8.4.3 (Laragon). ONLY_FULL_GROUP_BY aktif.
--
-- Syarat: minimal 5 laporan ringkasan, masing-masing dipetakan ke KI;
--         minimal satu memakai HAVING dan satu memakai WITH ROLLUP;
--         setiap laporan memiliki minimal 3 kelompok.
-- Setiap laporan: kode KI, pertanyaan, hasil yang diharapkan (tulis SEBELUM dijalankan),
-- hasil nyata (isi setelah dijalankan).
-- ============================================================

USE perpus_25430005;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ------------------------------------------------------------
-- LAPORAN 1 | KI-07
-- Pertanyaan : berapa peminjaman terjadi pada setiap tanggal pinjam?
-- Hasil yang diharapkan: (tulis prediksimu sendiri)
-- Hasil nyata  : 30 baris (satu per tanggal), jumlah seluruh jumlah_peminjaman = 60
-- ------------------------------------------------------------
SELECT tanggal_pinjam, COUNT(*) AS jumlah_peminjaman
FROM peminjaman
GROUP BY tanggal_pinjam;

-- ------------------------------------------------------------
-- LAPORAN 2 | KI-07 | memakai HAVING
-- Pertanyaan : anggota mana yang meminjam lebih dari N kali?
-- Alasan memilih N: (tulis sendiri setelah melihat hasil tanpa HAVING)
-- Hasil yang diharapkan: (tulis prediksimu sendiri)
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
-- (tulis kueri langkah A, lalu langkah B dengan HAVING)

-- ------------------------------------------------------------
-- LAPORAN 3 | KI-06 | memakai WITH ROLLUP (disarankan)
-- Pertanyaan : (tulis sendiri; misalnya total denda per status pembayaran)
-- Hasil yang diharapkan: (tulis prediksimu sendiri)
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- LAPORAN 4 | KI-01
-- Pertanyaan : (tulis sendiri; misalnya jumlah anggota per prodi dan status)
-- Hasil yang diharapkan: (tulis prediksimu sendiri)
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- LAPORAN 5 | KI-04
-- Pertanyaan : (tulis sendiri; misalnya lima judul paling sering dipinjam)
-- Hasil yang diharapkan: (tulis prediksimu sendiri)
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
