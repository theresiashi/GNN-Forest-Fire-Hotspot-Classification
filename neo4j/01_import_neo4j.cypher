// ============================================================================
// Impor Graf Heterogen Karhutla Riau ke Neo4j Desktop
// Catatan: Jalankan blok per blok di Neo4j Browser.
// Jika Neo4j kamu versi < 5.21 dan error pada 'CALL (row) {',
// ganti menjadi 'CALL { WITH row' pada baris yang sama.
// ============================================================================

// 1. Constraint & Index (wajib agar impor cepat)
CREATE CONSTRAINT hotspot_id IF NOT EXISTS FOR (h:Hotspot) REQUIRE h.node_id IS UNIQUE;
CREATE CONSTRAINT cell_id    IF NOT EXISTS FOR (n:NonHotspot) REQUIRE n.cell_id IS UNIQUE;
CREATE INDEX hotspot_bulan   IF NOT EXISTS FOR (h:Hotspot) ON (h.bulan);
CREATE INDEX hotspot_kelas   IF NOT EXISTS FOR (h:Hotspot) ON (h.kelas_frp);

// 2. Load Simpul Hotspot (21.091)
LOAD CSV WITH HEADERS FROM 'file:///nodes_H.csv' AS row
CALL (row) {
  CREATE (:Hotspot {
    node_id: toInteger(row.node_id),
    latitude: toFloat(row.latitude),
    longitude: toFloat(row.longitude),
    location: point({latitude: toFloat(row.latitude), longitude: toFloat(row.longitude)}),
    timestamp: datetime(row.ts_iso),
    bulan: row.bulan,
    tahun: toInteger(row.tahun),
    brightness: toFloat(row.brightness),
    bright_t31: toFloat(row.bright_t31),
    confidence: row.confidence,
    daynight: row.daynight,
    frp: toFloat(row.frp),
    source: row.source,
    split: row.split,
    kelas_frp: row.kelas_frp,
    degree_hh: toInteger(row.degree_hh)
  })
} IN TRANSACTIONS OF 1000 ROWS;

// 3. Load Simpul NonHotspot (19.206)
LOAD CSV WITH HEADERS FROM 'file:///nodes_N.csv' AS row
CALL (row) {
  CREATE (:NonHotspot {
    cell_id: toInteger(row.cell_id),
    latitude: toFloat(row.latitude),
    longitude: toFloat(row.longitude),
    location: point({latitude: toFloat(row.latitude), longitude: toFloat(row.longitude)})
  })
} IN TRANSACTIONS OF 1000 ROWS;

// 4. Load Edge H-H (286.433)
LOAD CSV WITH HEADERS FROM 'file:///edges_HH.csv' AS row
CALL (row) {
  MATCH (a:Hotspot {node_id: toInteger(row.src_node_id)})
  MATCH (b:Hotspot {node_id: toInteger(row.dst_node_id)})
  CREATE (a)-[:SPATIOTEMPORAL_NEAR {split: row.split}]->(b)
} IN TRANSACTIONS OF 1000 ROWS;

// 5. Load Edge H-N (96.292)
LOAD CSV WITH HEADERS FROM 'file:///edges_HN.csv' AS row
CALL (row) {
  MATCH (h:Hotspot {node_id: toInteger(row.hotspot_id)})
  MATCH (n:NonHotspot {cell_id: toInteger(row.cell_id)})
  CREATE (h)-[:SPATIAL_NEAR {jarak_km: toFloat(row.jarak_km)}]->(n)
} IN TRANSACTIONS OF 1000 ROWS;

// 6. Load Edge N-N (34.102)
LOAD CSV WITH HEADERS FROM 'file:///edges_NN.csv' AS row
CALL (row) {
  MATCH (a:NonHotspot {cell_id: toInteger(row.cell_a)})
  MATCH (b:NonHotspot {cell_id: toInteger(row.cell_b)})
  CREATE (a)-[:ADJACENT]->(b)
} IN TRANSACTIONS OF 1000 ROWS;
