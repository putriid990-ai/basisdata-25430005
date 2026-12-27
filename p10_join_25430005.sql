-- ============================================================
-- p10_join_25430005.sql
-- Milestone Proyek 10 - Kueri lintas tabel Perpustakaan Putri Dewi
-- Nama : Putri Nur Rahma Dewi | NIM : 25430005 | Kelas : A
-- Basis data : perpus_25430005 (data Milestone 6)
-- Server : MySQL 8.4.3. ONLY_FULL_GROUP_BY aktif.
--
-- Syarat: minimal 5 kueri lintas tabel yang menjawab KI proyek;
--   minimal satu kueri tiga tabel,
--   satu LEFT JOIN untuk data tanpa pasangan,
--   satu self join atau JOIN dengan agregasi.
-- Setiap kueri dilengkapi jalur ERD, hasil yang diharapkan,
-- dan hasil aktual berdasarkan pengujian.
--
-- PETA PENGHUBUNG TABEL (dari ERD fisik Milestone 5):
--   peminjaman.id_anggota           -> anggota.id_anggota
--   peminjaman.id_petugas           -> petugas.id_petugas
--   detail_peminjaman.id_peminjaman -> peminjaman.id_peminjaman
--   detail_peminjaman.id_eksemplar  -> eksemplar.id_eksemplar
--   eksemplar.id_buku               -> buku.id_buku
--   denda.id_peminjaman             -> peminjaman.id_peminjaman
-- ============================================================

USE perpus_25430005;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ------------------------------------------------------------
-- KUERI 1 | KI-03 | JOIN lima tabel
-- Pertanyaan:
-- Buku apa yang sedang dipinjam, kode eksemplarnya, dan siapa peminjamnya?
-- Jalur ERD:
-- detail_peminjaman -> eksemplar -> buku
-- detail_peminjaman -> peminjaman -> anggota
-- Hasil yang diharapkan:
-- Daftar eksemplar dengan status peminjaman aktif beserta judul buku
-- dan nama anggota yang meminjam.
-- Hasil nyata:
-- 10 baris dari 6 transaksi aktif:
-- PJ-0036: BK002/EK005, BK004/EK011, BK005/EK012 - Putri Nur Rahma Dewi
-- PJ-0039: BK002/EK006, BK006/EK014 - Dimas Aryanto
-- PJ-0056: BK009/EK020 - Gita Pertiwi
-- PJ-0057: BK010/EK023 - Alya Zahira
-- PJ-0058: BK004/EK010 - Elsa Kurnia
-- PJ-0059: BK009/EK022, BK010/EK024 - Dimas Aryanto
-- ------------------------------------------------------------
SELECT
    p.no_peminjaman,
    b.kode_buku,
    b.judul_buku,
    e.kode_eksemplar,
    a.nama_anggota
FROM detail_peminjaman d
JOIN eksemplar e
    ON e.id_eksemplar = d.id_eksemplar
JOIN buku b
    ON b.id_buku = e.id_buku
JOIN peminjaman p
    ON p.id_peminjaman = d.id_peminjaman
JOIN anggota a
    ON a.id_anggota = p.id_anggota
WHERE d.status_peminjaman = 'aktif'
ORDER BY p.no_peminjaman;

-- ------------------------------------------------------------
-- KUERI 2 | KI-02 | LEFT JOIN data tanpa pasangan
-- Pertanyaan:
-- Eksemplar mana yang belum memiliki catatan pada detail peminjaman?
-- Jalur ERD:
-- buku -> eksemplar -> detail_peminjaman (LEFT JOIN)
-- Hasil yang diharapkan:
-- Eksemplar tanpa pasangan pada tabel detail_peminjaman tetap ditampilkan.
-- Hasil nyata:
-- 2 baris:
-- EK007 - BK003 - Jaringan Komputer Praktis - rusak
-- EK019 - BK008 - Kumpulan Cerita Pendek Senja - rusak
-- ------------------------------------------------------------
SELECT
    e.kode_eksemplar,
    b.kode_buku,
    b.judul_buku,
    e.kondisi_eksemplar
FROM eksemplar e
JOIN buku b
    ON b.id_buku = e.id_buku
LEFT JOIN detail_peminjaman d
    ON d.id_eksemplar = e.id_eksemplar
WHERE d.id_eksemplar IS NULL
ORDER BY e.kode_eksemplar;

-- ------------------------------------------------------------
-- KUERI 3 | KI-04 | JOIN dengan agregasi
-- Pertanyaan:
-- Apa lima judul buku yang paling sering dipinjam?
-- Jalur ERD:
-- buku -> eksemplar -> detail_peminjaman
-- Hasil yang diharapkan:
-- Lima judul dengan jumlah catatan peminjaman terbanyak,
-- diurutkan dari jumlah terbesar.
-- Hasil nyata:
-- 5 baris:
-- BK009 Kebiasaan Belajar Efektif                 : 13
-- BK010 Rekayasa Perangkat Lunak                  : 13
-- BK001 Basis Data Dasar                          : 12
-- BK004 Struktur Data dan Algoritma               : 12
-- BK002 Pemrograman Python untuk Pemula           : 11
-- ------------------------------------------------------------
SELECT
    b.kode_buku,
    b.judul_buku,
    COUNT(*) AS jumlah_peminjaman
FROM buku b
JOIN eksemplar e
    ON e.id_buku = b.id_buku
JOIN detail_peminjaman d
    ON d.id_eksemplar = e.id_eksemplar
GROUP BY
    b.id_buku,
    b.kode_buku,
    b.judul_buku
ORDER BY
    jumlah_peminjaman DESC,
    b.kode_buku ASC
LIMIT 5;

-- ------------------------------------------------------------
-- KUERI 4 | KI-05
-- Pertanyaan:
-- Siapa anggota yang terlambat mengembalikan buku?
-- Jalur ERD:
-- anggota -> peminjaman -> detail_peminjaman
-- Hasil yang diharapkan:
-- Daftar pengembalian yang tanggal kembalinya melewati tanggal jatuh tempo.
-- Hasil nyata:
-- 8 baris keterlambatan pengembalian ditemukan.
-- Data yang tampil:
-- Intan Permatasari | PJ-0004 | jatuh tempo 2026-09-15 | kembali 2026-09-19
-- Dimas Aryanto     | PJ-0003 | jatuh tempo 2026-09-15 | kembali 2026-09-20
-- Dimas Aryanto     | PJ-0002 | jatuh tempo 2026-09-14 | kembali 2026-09-22
-- Hafiz Mubarok     | PJ-0020 | jatuh tempo 2026-09-24 | kembali 2026-09-26
-- Putri Nur Rahma Dewi | PJ-0019 | jatuh tempo 2026-09-23 | kembali 2026-09-28
-- Intan Permatasari | PJ-0017 | jatuh tempo 2026-09-23 | kembali 2026-09-30
-- Elsa Kurnia       | PJ-0031 | jatuh tempo 2026-10-02 | kembali 2026-10-10
-- Elsa Kurnia       | PJ-0035 | jatuh tempo 2026-10-07 | kembali 2026-10-12
-- ------------------------------------------------------------
SELECT
    a.nama_anggota,
    p.no_peminjaman,
    p.tanggal_jatuh_tempo,
    d.tanggal_kembali
FROM anggota a
JOIN peminjaman p
    ON p.id_anggota = a.id_anggota
JOIN detail_peminjaman d
    ON d.id_peminjaman = p.id_peminjaman
WHERE d.status_peminjaman = 'dikembalikan'
  AND d.tanggal_kembali > p.tanggal_jatuh_tempo
ORDER BY d.tanggal_kembali;

-- ------------------------------------------------------------
-- KUERI 5 | KI-02 | LEFT JOIN dengan agregasi
-- Pertanyaan:
-- Berapa jumlah eksemplar tersedia dan berkondisi baik untuk setiap judul?
-- Jalur ERD:
-- buku -> eksemplar
-- Hasil yang diharapkan:
-- Semua judul buku ditampilkan, termasuk yang tidak memiliki eksemplar
-- tersedia dan berkondisi baik.
-- Hasil nyata:
-- 10 judul:
-- BK001 Basis Data Dasar                          : 3
-- BK002 Pemrograman Python untuk Pemula           : 1
-- BK003 Jaringan Komputer Praktis                 : 1
-- BK004 Struktur Data dan Algoritma               : 1
-- BK005 Kalkulus Dasar                            : 1
-- BK006 Statistika untuk Sains Data               : 1
-- BK007 Sejarah Indonesia Modern                  : 2
-- BK008 Kumpulan Cerita Pendek Senja              : 1
-- BK009 Kebiasaan Belajar Efektif                 : 1
-- BK010 Rekayasa Perangkat Lunak                  : 1
-- ------------------------------------------------------------
SELECT
    b.kode_buku,
    b.judul_buku,
    COUNT(e.id_eksemplar) AS jumlah_tersedia
FROM buku b
LEFT JOIN eksemplar e
    ON e.id_buku = b.id_buku
    AND e.status_eksemplar = 'tersedia'
    AND e.kondisi_eksemplar = 'baik'
GROUP BY
    b.id_buku,
    b.kode_buku,
    b.judul_buku
ORDER BY b.kode_buku;
