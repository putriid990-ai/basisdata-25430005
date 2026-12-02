-- ============================================================
-- install_uts_25430005.sql
-- UTS Proyek Tahap 1 - pemasangan basis data Perpustakaan Putri Dewi dari nol
-- Nama : Putri Nur Rahma Dewi | NIM : 25430005 | Kelas : A
--
-- Cara menjalankan (dari folder repositori, misalnya C:\xampp\basisdata-25430005):
--   C:\xampp\mysql\bin\mysql.exe -u root < install_uts_25430005.sql
-- Perintah SOURCE di bawah memakai jalur relatif, sehingga mysql harus dijalankan
-- dari folder repositori tempat berkas p05 dan p06 berada.
-- (akun yang dipakai harus berhak membuat basis data; jika memakai dev_123, buat dulu
--  basis data perpus_25430005 oleh root karena dev_123 hanya berhak atas basis data itu)
-- ============================================================

-- Basis data proyek (dibuat jika belum ada; collation sesuai kebijakan Modul 5)
CREATE DATABASE IF NOT EXISTS perpus_25430005
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE perpus_25430005;

-- Milestone 5: struktur (DROP TABLE IF EXISTS anak -> induk, lalu CREATE induk -> anak)
SOURCE p05_ddl_25430005.sql;

-- Milestone 6: data sampel berbasis P = 6 (60 peminjaman)
SOURCE p06_data_25430005.sql;

-- Pemeriksaan hasil pemasangan (bukti instalasi bersih)
SHOW TABLES;
SELECT 'petugas' AS tabel, COUNT(*) AS jumlah_baris FROM petugas
UNION ALL SELECT 'anggota', COUNT(*) FROM anggota
UNION ALL SELECT 'buku', COUNT(*) FROM buku
UNION ALL SELECT 'eksemplar', COUNT(*) FROM eksemplar
UNION ALL SELECT 'peminjaman', COUNT(*) FROM peminjaman
UNION ALL SELECT 'detail_peminjaman', COUNT(*) FROM detail_peminjaman
UNION ALL SELECT 'denda', COUNT(*) FROM denda;
-- Harapan: 7 tabel; petugas 5, anggota 12, buku 10, eksemplar 25, peminjaman 60, detail_peminjaman 92, denda 8
