-- ============================================================
-- p09_agregasi_kopma_25430005.sql
-- Pertemuan 9 - Agregasi dan GROUP BY (latihan Kopma)
-- Nama : Putri Nur Rahma Dewi | NIM : 25430005 | Kelas : A
-- Basis data : kopma_lanjutan (data lanjutan dari dosen: 30 anggota, 30 barang, 30 nota)
--
-- Catatan data: contoh di buku memakai 75 nota (September 39 nota Rp691.000, Oktober 36 nota
-- Rp507.500). Berkas data lanjutan yang saya terima dari dosen berisi 30 nota, sehingga
-- hasil yang diharapkan di bawah dihitung dari data itu, bukan dari angka di buku.
-- Server: MySQL 8.4.3 (Laragon). Mode ketat ONLY_FULL_GROUP_BY sudah aktif bawaan.
-- Jalankan kueri SATU PER SATU. Isi baris 'Hasil nyata' setelah dijalankan.
-- ============================================================

USE kopma_lanjutan;

-- ------------------------------------------------------------
-- D.1 Mode dan data
-- ------------------------------------------------------------
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- Hasil yang diharapkan: 30 nota, awal 2026-09-01 08:00:00, akhir 2026-10-27 09:13:00
-- Hasil nyata  : (isi)
SELECT COUNT(*) AS nota, MIN(tgl_penjualan) AS awal, MAX(tgl_penjualan) AS akhir FROM penjualan;

-- ------------------------------------------------------------
-- D.2 Total satu nota (jawaban pertanyaan tertunda Pertemuan 7)
-- Pertanyaan : berapa total nota PJ-2609-0001?
-- Hasil yang diharapkan: 1 baris, PJ-2609-0001, 10500.00
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
SELECT p.no_nota_penjualan,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0001'
GROUP BY p.id_penjualan, p.no_nota_penjualan;

-- TITIK ANALISIS 1 (buka komentar untuk mencoba): hapus p.no_nota_penjualan dari GROUP BY.
-- Prediksi menurut buku (MariaDB): ERROR 1055. Pada MySQL 8.4 kueri ini kemungkinan tetap berjalan
-- karena MySQL mengenali bahwa kolom itu ditentukan oleh kunci primer p.id_penjualan.
-- Catat apa yang benar-benar terjadi dan jelaskan mengapa lebih aman menuliskan semua kolom
-- non-agregat di GROUP BY.
-- SELECT p.no_nota_penjualan,
--        SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS jumlah
-- FROM penjualan p
-- JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
-- WHERE p.no_nota_penjualan = 'PJ-2609-0001'
-- GROUP BY p.id_penjualan;

-- ------------------------------------------------------------
-- D.3 Laporan omzet harian dan bulanan (KI-01)
-- Catatan: pada buku tertulis '2026-0908'; yang benar '2026-09-08'.
-- Pertanyaan : berapa nota dan omzet per hari pada minggu pertama September, beserta totalnya?
-- Hasil yang diharapkan: 5 baris
--   2026-09-01 | 1 | 10500.00
--   2026-09-02 | 2 | 59000.00
--   2026-09-04 | 1 | 14000.00
--   2026-09-07 | 1 | 11500.00
--   NULL       | 5 | 95000.00   (baris total dari WITH ROLLUP)
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
SELECT DATE(p.tgl_penjualan) AS tanggal,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-09-08'
GROUP BY DATE(p.tgl_penjualan) WITH ROLLUP;

-- Pertanyaan : berapa nota dan omzet per bulan?
-- Hasil yang diharapkan: 3 baris
--   2026-09 | 18 | 470500.00
--   2026-10 | 12 | 243500.00
--   NULL    | 30 | 714000.00
-- Hasil nyata  : (isi)
SELECT DATE_FORMAT(p.tgl_penjualan, '%Y-%m') AS bulan,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS omzet
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY DATE_FORMAT(p.tgl_penjualan, '%Y-%m') WITH ROLLUP;

-- TITIK ANALISIS 2: COUNT(*) lawan COUNT(DISTINCT) pada data September.
-- Hasil yang diharapkan: COUNT(*) = 36 (baris detail), COUNT(DISTINCT p.id_penjualan) = 18 (nota)
-- Hasil nyata  : (isi) | Penjelasan selisih: (tulis sendiri, kaitkan dengan satu nota - banyak detail)
SELECT COUNT(*) AS baris_detail, COUNT(DISTINCT p.id_penjualan) AS nota
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
WHERE p.tgl_penjualan >= '2026-09-01' AND p.tgl_penjualan < '2026-10-01';

-- ------------------------------------------------------------
-- D.4 Menyaring kelompok dengan HAVING
-- Catatan: ambang 20 dari buku menghasilkan 0 baris pada data 30 nota (kasir terbanyak 8 nota),
-- sehingga ambang diganti menjadi 5. Tulis alasan pemilihan angkamu sendiri.
-- Pertanyaan : kasir mana yang melayani lebih dari 5 nota?
-- Hasil yang diharapkan: 3 baris (K01 Dimas 8, K02 Sari 8, K03 Rina 8)
-- Hasil nyata  : (isi)
-- ------------------------------------------------------------
SELECT pt.kode_petugas, pt.nama_petugas, COUNT(*) AS nota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
GROUP BY pt.id_petugas, pt.kode_petugas, pt.nama_petugas
HAVING COUNT(*) > 5;

-- Pertanyaan : barang mana yang total qty terjualnya kurang dari 10?
-- Hasil yang diharapkan: 19 baris (barang yang pernah terjual saja)
-- Hasil nyata  : (isi)
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS total_qty
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING SUM(d.qty_detail_penjualan) < 10;

-- ------------------------------------------------------------
-- TITIK ANALISIS 3 (tulis sendiri): rata-rata belanja per nota untuk anggota saja.
-- Pertanyaan pemandu: apakah syarat "anggota saja" ditulis di WHERE atau HAVING?
-- Jelaskan dengan urutan evaluasi (FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY),
-- lalu tulis kuerinya. Petunjuk: rata-rata per NOTA berarti total tiap nota dihitung lebih dulu.
-- Acuan pengecekan setelah kamu menjalankan: nota anggota = 24, rata-rata = 24937.50.
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- LATIHAN E (tulis sendiri)
-- E1. Total nota lengkap dengan diskon 5% untuk anggota aktif (AB-02), bandingkan dengan
--     bayar_penjualan, lalu tampilkan nota yang kembaliannya lebih dari Rp4.000.
-- E2. Omzet per kategori barang per bulan dengan WITH ROLLUP, dan jelaskan arti setiap
--     baris NULL yang muncul.
-- ------------------------------------------------------------
