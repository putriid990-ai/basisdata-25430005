-- ============================================================
-- p10_join_kopma_25430005.sql
-- Pertemuan 10 - JOIN (latihan Kopma)
-- Nama : Putri Nur Rahma Dewi | NIM : 25430005 | Kelas : A
-- Basis data : kopma_lanjutan (data lanjutan dari dosen: 30 anggota, 30 barang, 30 nota)
-- Server : MySQL 8.4.3 (Laragon). ONLY_FULL_GROUP_BY aktif.
--
-- Catatan data: contoh di buku memakai data 75 nota (Roti Cokelat 18 teratas, Wafer Cokelat belum
-- terjual, 75 x 146 = 10.950 baris Kartesius). Data saya berbeda, sehingga hasil yang diharapkan
-- di bawah dihitung dari data saya sendiri.
-- Jalankan kueri SATU PER SATU. Isi baris 'Hasil nyata' setelah dijalankan.
-- ============================================================

USE kopma_lanjutan;

-- ------------------------------------------------------------
-- D.1 INNER JOIN: barang terlaris Oktober 2026 (KI-02)
-- Jalur ERD: barang -> detail_penjualan -> penjualan
-- Catatan: ada seri pada qty 4 (Pulpen, Roti Keju, Air Mineral). Agar hasilnya pasti,
-- ditambahkan urutan kedua b.kode_barang.
-- Hasil yang diharapkan: 5 baris
--   MKN-005 Mi Instan Goreng 8 | ATK-008 Stabilo 7 | MKN-010 Permen Mint 7
--   ATK-001 Pulpen Gel 0.5 4   | MKN-007 Roti Keju 4
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang    b ON b.id_barang    = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC, b.kode_barang
LIMIT 5;

-- TITIK ANALISIS 1 (tulis sendiri): informasi apa untuk petugas gudang dan kueri gabungan
-- apa yang kamu usulkan? (petunjuk: gabungkan barang terlaris dengan stok_barang dan stok_min_barang)

-- ------------------------------------------------------------
-- D.2 JOIN tiga tabel: anggota dengan belanja terbesar (KI-04)
-- Jalur ERD: anggota -> penjualan -> detail_penjualan
-- Hasil yang diharapkan: 5 baris
--   A-0501 Ahmad F. 4 nota 76500.00 | A-0502 Bunga L. 3 nota 69500.00
--   A-0508 Intan M. 2 nota 60500.00 | A-0513 Nurul A. 1 nota 51000.00
--   A-0505 Fajar H. 2 nota 45000.00
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p        ON p.id_anggota   = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- ------------------------------------------------------------
-- D.3 LEFT JOIN: barang yang belum pernah terjual
-- Jalur ERD: barang -> detail_penjualan (LEFT)
-- Hasil yang diharapkan: 6 baris
--   ATK-002 Buku Tulis 58 | ATK-009 Kertas HVS A4 (rim) | MKN-009 Pisang Sale
--   MNM-005 Jus Jeruk Kotak | MNM-008 Air Mineral 1500 | MNM-010 Yogurt Botol
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- Variasi (langkah 5): ganti COUNT(d.id_barang) menjadi COUNT(*).
-- Prediksi: 0 baris (barang tanpa pasangan bernilai 1, sehingga HAVING ... = 0 tidak terpenuhi).
-- TITIK ANALISIS 2 (tulis sendiri): mengapa? Kaitkan dengan perilaku COUNT terhadap NULL (Modul 9).
-- SELECT b.kode_barang, b.nama_barang, COUNT(*) AS baris_terjual
-- FROM barang b
-- LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
-- GROUP BY b.id_barang, b.kode_barang, b.nama_barang
-- HAVING COUNT(*) = 0;

-- ------------------------------------------------------------
-- D.4 Membuktikan perkalian Kartesius
-- Hasil yang diharapkan: 1800 baris (30 penjualan x 60 detail)
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
SELECT COUNT(*) AS jumlah_baris FROM penjualan, detail_penjualan;

-- Dengan syarat penggabungan, jumlahnya kembali sebanyak baris detail (60).
-- Hasil yang diharapkan: 60
-- Hasil nyata  : (isi)
SELECT COUNT(*) AS jumlah_baris
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;

-- TITIK ANALISIS 3 (tulis sendiri): satu cara cepat mendeteksi perkalian Kartesius
-- sebelum agregasi, tanpa menghitung manual.

-- ------------------------------------------------------------
-- LATIHAN E (tulis sendiri)
-- E1. Setiap nota Oktober beserta nama kasir dan nama anggota; pembeli umum tampil sebagai 'Umum'.
--     Acuan: 12 nota Oktober, dan 3 di antaranya 'Umum'.
-- E2. Buktikan AB-04: nota yang memuat Pulpen Gel 0.5 (ATK-001) sebelum dan sesudah 15 Oktober,
--     beserta harga_satuan_detail_penjualan dan harga_jual_barang saat ini.
--     Acuan: harga di nota 4000.00 pada 4 nota (2 September sampai 7 Oktober),
--     4500.00 pada 2 nota (15 dan 20 Oktober); harga_jual_barang saat ini 4500.00.
-- ------------------------------------------------------------
