-- =========================================================
-- MODUL 11: SUBQUERY DAN OPERASI HIMPUNAN
-- MILESTONE F - PROYEK MANDIRI PERPUSTAKAAN
-- Database: perpus_25430005
-- NPM: 25430005
--
-- Catatan:
-- 1. Jalankan seluruh file pada database perpus_25430005.
-- 2. INTERSECT dan EXCEPT tersedia pada MySQL 8.0.31+;
--    database kerja pengguna menggunakan MySQL 8.4.
-- 3. Hasil aktual dicatat setelah seluruh query dijalankan.
-- =========================================================

USE perpus_25430005;


-- =========================================================
-- F.1 SUBQUERY SKALAR
-- Menampilkan buku yang jumlah eksemplarnya lebih besar
-- daripada rata-rata jumlah eksemplar per judul buku.
-- LEFT JOIN pada subquery rata-rata memastikan buku yang
-- belum memiliki eksemplar tetap dihitung sebagai 0.
-- =========================================================
SELECT
    b.kode_buku,
    b.judul_buku,
    (
        SELECT COUNT(*)
        FROM eksemplar AS e
        WHERE e.id_buku = b.id_buku
    ) AS jumlah_eksemplar
FROM buku AS b
WHERE (
    SELECT COUNT(*)
    FROM eksemplar AS e
    WHERE e.id_buku = b.id_buku
) > (
    SELECT AVG(r.jumlah_eksemplar)
    FROM (
        SELECT
            b2.id_buku,
            COUNT(e2.id_eksemplar) AS jumlah_eksemplar
        FROM buku AS b2
        LEFT JOIN eksemplar AS e2
            ON e2.id_buku = b2.id_buku
        GROUP BY b2.id_buku
    ) AS r
)
ORDER BY jumlah_eksemplar DESC, b.kode_buku;


-- =========================================================
-- F.2 EXISTS
-- Menampilkan anggota yang memiliki setidaknya satu
-- peminjaman dengan detail berstatus aktif.
-- =========================================================
SELECT
    a.no_anggota,
    a.nama_anggota,
    a.status_anggota
FROM anggota AS a
WHERE EXISTS (
    SELECT 1
    FROM peminjaman AS p
    INNER JOIN detail_peminjaman AS dp
        ON dp.id_peminjaman = p.id_peminjaman
    WHERE p.id_anggota = a.id_anggota
      AND dp.status_peminjaman = 'aktif'
)
ORDER BY a.no_anggota;


-- =========================================================
-- F.2 NOT EXISTS
-- Menampilkan buku yang belum pernah tercatat dipinjam.
-- =========================================================
SELECT
    b.kode_buku,
    b.judul_buku
FROM buku AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM eksemplar AS e
    INNER JOIN detail_peminjaman AS dp
        ON dp.id_eksemplar = e.id_eksemplar
    WHERE e.id_buku = b.id_buku
)
ORDER BY b.kode_buku;


-- =========================================================
-- UJI NULL TRAP: NOT IN
-- Periksa apakah kolom id_anggota pada peminjaman memiliki
-- nilai NULL. Berdasarkan struktur tabel yang diperiksa,
-- kolom ini NOT NULL, sehingga subquery tidak mengandung
-- NULL pada kolom pembanding.
-- Hasil query pemeriksaan seharusnya 0.
-- =========================================================
SELECT
    COUNT(*) AS jumlah_id_anggota_null
FROM peminjaman
WHERE id_anggota IS NULL;


-- Karena peminjaman.id_anggota didefinisikan NOT NULL,
-- NOT IN aman dari NULL trap untuk kolom pembanding ini.
-- Menampilkan anggota yang belum pernah melakukan peminjaman.
SELECT
    a.no_anggota,
    a.nama_anggota
FROM anggota AS a
WHERE a.id_anggota NOT IN (
    SELECT p.id_anggota
    FROM peminjaman AS p
)
ORDER BY a.no_anggota;


-- Pembanding dengan NOT EXISTS untuk kebutuhan yang sama.
SELECT
    a.no_anggota,
    a.nama_anggota
FROM anggota AS a
WHERE NOT EXISTS (
    SELECT 1
    FROM peminjaman AS p
    WHERE p.id_anggota = a.id_anggota
)
ORDER BY a.no_anggota;


-- =========================================================
-- F.3 DERIVED TABLE
-- Menghitung rata-rata jumlah transaksi peminjaman per anggota
-- yang memiliki transaksi. Derived table menghitung jumlah
-- peminjaman setiap anggota terlebih dahulu.
-- =========================================================
SELECT
    ROUND(AVG(r.jumlah_peminjaman), 2)
        AS rata_rata_peminjaman_per_anggota
FROM (
    SELECT
        p.id_anggota,
        COUNT(*) AS jumlah_peminjaman
    FROM peminjaman AS p
    GROUP BY p.id_anggota
) AS r;


-- =========================================================
-- F.4 OPERASI HIMPUNAN: INTERSECT
-- Buku yang memiliki setidaknya satu eksemplar sedang dipinjam
-- DAN setidaknya satu eksemplar tersedia.
-- =========================================================
SELECT e.id_buku
FROM eksemplar AS e
INNER JOIN detail_peminjaman AS dp
    ON dp.id_eksemplar = e.id_eksemplar
WHERE dp.status_peminjaman = 'aktif'

INTERSECT

SELECT e.id_buku
FROM eksemplar AS e
WHERE e.status_eksemplar = 'tersedia';


-- =========================================================
-- F.5 OPERASI HIMPUNAN: EXCEPT
-- Buku yang tidak pernah muncul dalam catatan peminjaman.
-- =========================================================
SELECT b.id_buku
FROM buku AS b

EXCEPT

SELECT e.id_buku
FROM eksemplar AS e
INNER JOIN detail_peminjaman AS dp
    ON dp.id_eksemplar = e.id_eksemplar;


-- =========================================================
-- PEMBANDING SUBQUERY DAN JOIN
-- Kebutuhan sama: menampilkan anggota yang pernah meminjam.
-- Versi subquery menggunakan EXISTS.
-- =========================================================
SELECT
    a.no_anggota,
    a.nama_anggota
FROM anggota AS a
WHERE EXISTS (
    SELECT 1
    FROM peminjaman AS p
    WHERE p.id_anggota = a.id_anggota
)
ORDER BY a.no_anggota;


-- Versi JOIN. DISTINCT mencegah anggota muncul berulang
-- jika anggota mempunyai lebih dari satu transaksi.
SELECT DISTINCT
    a.no_anggota,
    a.nama_anggota
FROM anggota AS a
INNER JOIN peminjaman AS p
    ON p.id_anggota = a.id_anggota
ORDER BY a.no_anggota;


-- =========================================================
-- AKHIR FILE MODUL 11 - PROYEK MANDIRI PERPUSTAKAAN
-- =========================================================
