-- =========================================================
-- MODUL 11: SUBQUERY DAN OPERASI HIMPUNAN
-- LATIHAN KOPMA
-- Database: kopma_lanjutan
-- NPM: 25430005
-- =========================================================

USE kopma_lanjutan;

-- =========================================================
-- D.1 SUBQUERY SKALAR
-- Menampilkan barang dengan harga jual di atas rata-rata.
-- =========================================================
SELECT
    kode_barang,
    nama_barang,
    harga_jual_barang
FROM barang
WHERE harga_jual_barang > (
    SELECT AVG(harga_jual_barang)
    FROM barang
)
ORDER BY harga_jual_barang DESC;


-- =========================================================
-- D.2 PERBANDINGAN NOT IN DAN NOT EXISTS
-- A. NOT IN: dapat menghasilkan 0 baris jika subquery
--    mengandung NULL pada id_anggota.
-- =========================================================
SELECT
    no_anggota,
    nama_anggota
FROM anggota
WHERE id_anggota NOT IN (
    SELECT id_anggota
    FROM penjualan
);


-- B. NOT EXISTS: mencari anggota yang belum memiliki penjualan.
SELECT
    a.no_anggota,
    a.nama_anggota,
    a.status_anggota
FROM anggota AS a
WHERE NOT EXISTS (
    SELECT 1
    FROM penjualan AS p
    WHERE p.id_anggota = a.id_anggota
)
ORDER BY a.no_anggota;


-- =========================================================
-- TA 1. PERBAIKAN NOT IN TANPA MENGGANTI NOT IN
-- NULL disaring dari subquery agar tidak merusak perbandingan.
-- =========================================================
SELECT
    no_anggota,
    nama_anggota,
    status_anggota
FROM anggota
WHERE id_anggota NOT IN (
    SELECT id_anggota
    FROM penjualan
    WHERE id_anggota IS NOT NULL
)
ORDER BY no_anggota;


-- =========================================================
-- D.3 DERIVED TABLE
-- Menghitung rata-rata total nilai per nota.
-- Tahap pertama: hitung total setiap nota.
-- Tahap kedua: hitung rata-rata dari total nota tersebut.
-- =========================================================
SELECT
    ROUND(AVG(t.total_nota), 0) AS rata_rata_total_nota
FROM (
    SELECT
        d.id_penjualan,
        SUM(
            d.qty_detail_penjualan *
            d.harga_satuan_detail_penjualan
        ) AS total_nota
    FROM detail_penjualan AS d
    GROUP BY d.id_penjualan
) AS t;


-- =========================================================
-- TA 2. CONTOH YANG KELIRU: rata-rata per baris detail,
-- bukan rata-rata total per nota. Jalankan hanya untuk
-- membandingkan hasil dengan query D.3.
-- =========================================================
SELECT
    ROUND(AVG(
        d.qty_detail_penjualan *
        d.harga_satuan_detail_penjualan
    ), 0) AS rata_rata_nilai_per_baris_detail
FROM detail_penjualan AS d;


-- =========================================================
-- D.4 OPERASI HIMPUNAN
-- INTERSECT: barang yang pernah dibeli dan pernah dijual.
-- =========================================================
SELECT id_barang
FROM detail_pembelian
INTERSECT
SELECT id_barang
FROM detail_penjualan;


-- EXCEPT: barang yang pernah dibeli tetapi belum pernah dijual.
SELECT id_barang
FROM detail_pembelian
EXCEPT
SELECT id_barang
FROM detail_penjualan;


-- =========================================================
-- TA 3. KAPAN MENGGUNAKAN OPERASI HIMPUNAN ATAU JOIN?
-- Operasi himpunan cocok untuk membandingkan/menggabungkan
-- kumpulan nilai dengan bentuk kolom yang sepadan.
-- JOIN cocok jika perlu mengambil kolom dari tabel terkait.
-- =========================================================


-- =========================================================
-- E.1 MENULIS ULANG INTERSECT DENGAN IN
-- DISTINCT menjaga agar setiap id_barang hanya muncul sekali.
-- =========================================================
SELECT DISTINCT
    dp.id_barang
FROM detail_pembelian AS dp
WHERE dp.id_barang IN (
    SELECT dpen.id_barang
    FROM detail_penjualan AS dpen
)
ORDER BY dp.id_barang;


-- E.1 MENULIS ULANG INTERSECT DENGAN EXISTS
SELECT DISTINCT
    dp.id_barang
FROM detail_pembelian AS dp
WHERE EXISTS (
    SELECT 1
    FROM detail_penjualan AS dpen
    WHERE dpen.id_barang = dp.id_barang
)
ORDER BY dp.id_barang;


-- =========================================================
-- E.2 UNION ALL KONTAK ANGGOTA DAN PEMASOK
-- =========================================================
SELECT
    nama,
    telepon,
    jenis
FROM (
    SELECT
        nama_anggota AS nama,
        no_hp_anggota AS telepon,
        'Anggota' AS jenis
    FROM anggota

    UNION ALL

    SELECT
        nama_pemasok AS nama,
        telepon_pemasok AS telepon,
        'Pemasok' AS jenis
    FROM pemasok
) AS kontak
ORDER BY nama;


-- =========================================================
-- AKHIR FILE MODUL 11 - LATIHAN KOPMA
-- =========================================================
