// =============================================================================
// Kartu dashboard Neo4j Desktop (tool "Dashboards")  —  Kelompok 11
// Setiap blok = satu kartu. Judul kartu dan tipe visualisasi ditulis di komentar.
// Warna yang disarankan: Rendah #2ca02c, Sedang #ff9800, Tinggi #d62728, NonHotspot abu-abu.
// =============================================================================

// ---------------------------- HALAMAN 1: RINGKASAN GRAF ----------------------
// [1.1] Single value — "Simpul Hotspot (H)"
MATCH (h:Hotspot) RETURN count(h) AS hotspot;

// [1.2] Single value — "Simpul NonHotspot (N)"
MATCH (n:NonHotspot) RETURN count(n) AS non_hotspot;

// [1.3] Bar chart — "Jumlah relasi per tipe"
MATCH ()-[r:SPATIOTEMPORAL_NEAR|SPATIAL_NEAR|ADJACENT]->()
RETURN type(r) AS relasi, count(r) AS jumlah ORDER BY jumlah DESC;

// [1.4] Pie chart — "Komposisi kelas FRP"
MATCH (h:Hotspot) RETURN h.kelas_frp AS kelas, count(*) AS jumlah ORDER BY kelas;

// [1.5] Line chart — "Hotspot per bulan 2021–2026"
MATCH (h:Hotspot) RETURN h.bulan AS bulan, count(*) AS jumlah ORDER BY bulan;

// [1.6] Graph — "Contoh ontologi: satu hotspot, tetangga H, sel N, dan N–N"
MATCH (h:Hotspot {node_id: 11805})
OPTIONAL MATCH p1 = (h)-[:SPATIOTEMPORAL_NEAR]-(:Hotspot)
WITH h, collect(p1)[..8] AS hh
OPTIONAL MATCH p2 = (h)-[:SPATIAL_NEAR]->(n:NonHotspot)
OPTIONAL MATCH p3 = (n)-[:ADJACENT]-(:NonHotspot)
RETURN hh, collect(DISTINCT p2) AS hn, collect(DISTINCT p3)[..10] AS nn;

// ------------------ HALAMAN 2: REVISI 4 — FRP RENDAH DAN SUMBER PANAS ---------
// [2.1] Bar chart (stacked/grouped) — "Kelas FRP menurut ukuran klaster"
MATCH (h:Hotspot)
RETURN h.kelompok_klaster AS klaster, h.kelas_frp AS kelas, count(*) AS jumlah
ORDER BY klaster, kelas;

// [2.2] Table — "Tipe deteksi FIRMS vs FRP (archive)"
MATCH (h:Hotspot) WHERE h.source = 'archive'
RETURN h.tipe_firms AS tipe, count(*) AS jumlah,
       round(percentileCont(h.frp, 0.5), 2) AS median_frp,
       round(100.0 * sum(CASE WHEN h.label = 0 THEN 1 ELSE 0 END) / count(*), 1) AS persen_rendah
ORDER BY jumlah DESC;

// [2.3] Graph — "Hotspot terisolasi ber-FRP rendah (kemungkinan bukan karhutla) dan sel N di sekitarnya"
MATCH p = (h:Hotspot {kelompok_klaster: '1 terisolasi', kelas_frp: 'Rendah'})-[:SPATIAL_NEAR]->(:NonHotspot)
WHERE h.tipe_firms = 'sumber statis darat'
RETURN p LIMIT 150;

// [2.4] Map (bila tersedia) — "Sebaran hotspot terisolasi ber-FRP rendah"
MATCH (h:Hotspot {kelompok_klaster: '1 terisolasi', kelas_frp: 'Rendah'})
RETURN h LIMIT 2000;

// --------------------- HALAMAN 3: REVISI 5 — EPISODE JULI 2025 -----------------
// [3.1] Bar chart — "Hotspot per hari, Juli 2025"
MATCH (h:Hotspot) WHERE h.bulan = '2025-07'
RETURN toString(h.tanggal) AS tanggal, count(*) AS jumlah ORDER BY tanggal;

// [3.2] Table — "10 episode kebakaran terbesar"
MATCH (e:Episode)
RETURN e.nama AS episode, e.ukuran AS hotspot, toString(e.mulai) AS mulai, toString(e.selesai) AS selesai,
       round(e.pct_tinggi, 1) AS persen_tinggi, round(e.frp_total) AS frp_total_MW
ORDER BY e.ukuran DESC LIMIT 10;

// [3.3] Graph — "Episode terbesar 16–20 Juli 2025: inti klaster dan sel N"
MATCH (e:Episode) WITH e ORDER BY e.ukuran DESC LIMIT 1
MATCH (h:Hotspot)-[:BAGIAN_DARI]->(e) WHERE h.derajat_hh >= 300
WITH collect(h) AS inti
UNWIND inti AS a
MATCH p = (a)-[:SPATIOTEMPORAL_NEAR]-(b:Hotspot) WHERE b IN inti
WITH inti, collect(p)[..300] AS hh
UNWIND inti AS a
OPTIONAL MATCH q = (a)-[:SPATIAL_NEAR]->(:NonHotspot)
RETURN hh, collect(q)[..120] AS hn;

// [3.4] Map (bila tersedia) — "Hotspot Juli 2025 menurut kelas"
MATCH (h:Hotspot) WHERE h.bulan = '2025-07' RETURN h;

// [3.5] Table — "10 hotspot paling sentral (degree centrality H–H)"
MATCH (h:Hotspot)
RETURN h.node_id AS id, toString(h.waktu) AS waktu_utc, h.kelas_frp AS kelas, h.frp AS frp_MW,
       h.derajat_hh AS derajat_HH, h.ukuran_klaster AS ukuran_klaster
ORDER BY h.derajat_hh DESC LIMIT 10;

// -------------------------- HALAMAN 4: HASIL MODEL ----------------------------
// [4.1] Bar chart — "Ketepatan GCN heterogen pada data uji per kelas"
MATCH (h:Hotspot {split: 'test'})
RETURN h.kelas_frp AS kelas_aktual,
       round(100.0 * sum(CASE WHEN h.prediksi_benar THEN 1 ELSE 0 END) / count(*), 1) AS persen_benar
ORDER BY kelas_aktual;

// [4.2] Table — "Matriks kebingungan data uji (aktual × prediksi)"
MATCH (h:Hotspot {split: 'test'})
RETURN h.kelas_frp AS aktual, h.prediksi_kelas AS prediksi, count(*) AS jumlah ORDER BY aktual, prediksi;

// [4.3] Graph — "Contoh salah klasifikasi pada data uji dan tetangganya"
MATCH (h:Hotspot {split: 'test', prediksi_benar: false}) WHERE h.derajat_hh >= 20
WITH h LIMIT 5
MATCH p = (h)-[:SPATIOTEMPORAL_NEAR]-(:Hotspot)
RETURN p LIMIT 120;

// [4.4] Table — "Opsi B: 20 sel non-hotspot dengan risiko tertinggi bulan depan"
MATCH (n:NonHotspot) WHERE n.risiko_okt2026 IS NOT NULL
RETURN n.cell_id AS sel, round(n.risiko_okt2026, 4) AS risiko, n.latitude AS lat, n.longitude AS lon,
       n.jumlah_hotspot_terhubung AS hotspot_terdekat
ORDER BY risiko DESC LIMIT 20;
