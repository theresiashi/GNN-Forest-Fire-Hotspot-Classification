// =============================================================================
// Impor graf heterogen Karhutla Riau ke Neo4j Desktop  (Kelompok 11, GSD)
// Sumber CSV: neo4j/import/*.csv  (dibuat oleh notebooks/05_ekspor_neo4j.ipynb)
// Cara: salin semua CSV ke folder "import" instance, lalu jalankan blok demi blok
//       (blok dipisah oleh titik koma) di tool Query.
// Neo4j 5.21+ memakai sintaks CALL (row) { ... }. Untuk versi lebih lama ganti
// menjadi CALL { WITH row ... }.
// =============================================================================

// 0. (Bila database sudah berisi impor lama) kosongkan dulu
MATCH (n) CALL (n) { DETACH DELETE n } IN TRANSACTIONS OF 5000 ROWS;

// 1. Constraint dan index
CREATE CONSTRAINT hotspot_id IF NOT EXISTS FOR (h:Hotspot) REQUIRE h.node_id IS UNIQUE;
CREATE CONSTRAINT nonhotspot_id IF NOT EXISTS FOR (n:NonHotspot) REQUIRE n.cell_id IS UNIQUE;
CREATE CONSTRAINT episode_id IF NOT EXISTS FOR (e:Episode) REQUIRE e.komponen IS UNIQUE;
CREATE INDEX hotspot_bulan IF NOT EXISTS FOR (h:Hotspot) ON (h.bulan);
CREATE INDEX hotspot_tanggal IF NOT EXISTS FOR (h:Hotspot) ON (h.tanggal);
CREATE INDEX hotspot_kelas IF NOT EXISTS FOR (h:Hotspot) ON (h.kelas_frp);
CREATE INDEX hotspot_komponen IF NOT EXISTS FOR (h:Hotspot) ON (h.komponen);

// 2. Simpul Hotspot (21.091)
LOAD CSV WITH HEADERS FROM 'file:///nodes_H.csv' AS row
CALL (row) {
  CREATE (:Hotspot {
    node_id: toInteger(row.node_id),
    lokasi: point({latitude: toFloat(row.latitude), longitude: toFloat(row.longitude)}),
    latitude: toFloat(row.latitude), longitude: toFloat(row.longitude),
    waktu: datetime(row.waktu), tanggal: date(row.tanggal), bulan: row.bulan,
    tahun: toInteger(row.tahun), jam_wib: toInteger(row.jam_wib),
    brightness: toFloat(row.brightness), bright_t31: toFloat(row.bright_t31),
    scan: toFloat(row.scan), track: toFloat(row.track),
    confidence: row.confidence, daynight: row.daynight,
    frp: toFloat(row.frp), label: toInteger(row.label), kelas_frp: row.kelas_frp,
    split: row.split, source: row.source, tipe_firms: row.tipe_firms,
    cell_id: toInteger(row.cell_id),
    derajat_hh: toInteger(row.derajat_hh), derajat_hn: toInteger(row.derajat_hn),
    komponen: toInteger(row.komponen), ukuran_klaster: toInteger(row.ukuran_klaster),
    kelompok_klaster: row.kelompok_klaster,
    prediksi_kelas: row.prediksi_kelas, prob_tinggi: toFloat(row.prob_tinggi),
    prediksi_benar: row.prediksi_benar = 'True'
  })
} IN TRANSACTIONS OF 2000 ROWS;

// 3. Simpul NonHotspot (19.206)
LOAD CSV WITH HEADERS FROM 'file:///nodes_N.csv' AS row
CALL (row) {
  CREATE (:NonHotspot {
    cell_id: toInteger(row.cell_id),
    lokasi: point({latitude: toFloat(row.latitude), longitude: toFloat(row.longitude)}),
    latitude: toFloat(row.latitude), longitude: toFloat(row.longitude),
    ix: toInteger(row.ix), iy: toInteger(row.iy),
    derajat_nn: toInteger(row.derajat_nn),
    jumlah_hotspot_terhubung: toInteger(row.jumlah_hotspot_terhubung),
    risiko_okt2026: toFloat(row.risiko_okt2026)
  })
} IN TRANSACTIONS OF 2000 ROWS;

// 4. Relasi H-H SPATIOTEMPORAL_NEAR (286.433): jarak <= 5 km dan selisih waktu <= 24 jam
LOAD CSV WITH HEADERS FROM 'file:///edges_HH.csv' AS row
CALL (row) {
  MATCH (a:Hotspot {node_id: toInteger(row.src_node_id)})
  MATCH (b:Hotspot {node_id: toInteger(row.dst_node_id)})
  CREATE (a)-[:SPATIOTEMPORAL_NEAR {split: row.split, jarak_km: toFloat(row.jarak_km), selisih_jam: toFloat(row.selisih_jam)}]->(b)
} IN TRANSACTIONS OF 5000 ROWS;

// 5. Relasi H-N SPATIAL_NEAR (96.292): jarak <= 5 km, maks 5 sel N, tanpa syarat waktu
LOAD CSV WITH HEADERS FROM 'file:///edges_HN.csv' AS row
CALL (row) {
  MATCH (h:Hotspot {node_id: toInteger(row.hotspot_id)})
  MATCH (n:NonHotspot {cell_id: toInteger(row.cell_id)})
  CREATE (h)-[:SPATIAL_NEAR {jarak_km: toFloat(row.jarak_km)}]->(n)
} IN TRANSACTIONS OF 5000 ROWS;

// 6. Relasi N-N ADJACENT (34.102): sel bersebelahan
LOAD CSV WITH HEADERS FROM 'file:///edges_NN.csv' AS row
CALL (row) {
  MATCH (a:NonHotspot {cell_id: toInteger(row.cell_a)})
  MATCH (b:NonHotspot {cell_id: toInteger(row.cell_b)})
  CREATE (a)-[:ADJACENT]->(b)
} IN TRANSACTIONS OF 5000 ROWS;

// 7. Lapisan analisis: Episode kebakaran (komponen H-H >= 10 hotspot) dan keanggotaannya
LOAD CSV WITH HEADERS FROM 'file:///nodes_Episode.csv' AS row
CALL (row) {
  CREATE (:Episode {
    komponen: toInteger(row.komponen), ukuran: toInteger(row.ukuran),
    mulai: datetime(row.mulai), selesai: datetime(row.selesai),
    frp_total: toFloat(row.frp_total), frp_maks: toFloat(row.frp_maks), pct_tinggi: toFloat(row.pct_tinggi),
    lokasi: point({latitude: toFloat(row.lat), longitude: toFloat(row.lon)}),
    nama: 'Episode ' + row.komponen + ' (' + row.ukuran + ' hotspot, ' + substring(row.mulai, 0, 10) + ')'
  })
} IN TRANSACTIONS OF 2000 ROWS;

LOAD CSV WITH HEADERS FROM 'file:///edges_bagian_dari.csv' AS row
CALL (row) {
  MATCH (h:Hotspot {node_id: toInteger(row.node_id)})
  MATCH (e:Episode {komponen: toInteger(row.komponen)})
  CREATE (h)-[:BAGIAN_DARI]->(e)
} IN TRANSACTIONS OF 5000 ROWS;

// 8. Verifikasi (hasil harus: Hotspot 21091, NonHotspot 19206,
//    SPATIOTEMPORAL_NEAR 286433, SPATIAL_NEAR 96292, ADJACENT 34102)
MATCH (n) RETURN labels(n)[0] AS label, count(*) AS jumlah ORDER BY label;
MATCH ()-[r]->() RETURN type(r) AS relasi, count(*) AS jumlah ORDER BY relasi;
