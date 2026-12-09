// ===== Impor graf hotspot Riau (18-20 Jul 2025) ke Neo4j =====
// Taruh hotspot_nodes.csv & hotspot_edges.csv di folder "import" Neo4j (Desktop: Open folder > Import).
// Jalankan blok demi blok di Neo4j Browser.

// 1) Constraint
CREATE CONSTRAINT hotspot_id IF NOT EXISTS FOR (h:Hotspot) REQUIRE h.hotspotId IS UNIQUE;

// 2) Node (label Hotspot + Rendah/Sedang/Tinggi agar bisa diberi warna beda)
LOAD CSV WITH HEADERS FROM 'file:///hotspot_nodes.csv' AS r
CREATE (h:Hotspot {hotspotId: toInteger(r.`hotspotId:ID`), latitude: toFloat(r.`latitude:float`), longitude: toFloat(r.`longitude:float`),
  waktu: datetime(r.waktu), brightness: toFloat(r.`brightness:float`), bright_t31: toFloat(r.`bright_t31:float`),
  scan: toFloat(r.`scan:float`), track: toFloat(r.`track:float`), confidence: r.confidence, daynight: r.daynight,
  frp: toFloat(r.`frp:float`), kelas: r.kelas, sumber: r.sumber})
WITH h, r.kelas AS k
CALL apoc.create.addLabels(h, [toUpper(left(k,1)) + substring(k,1)]) YIELD node RETURN count(node);
// Jika APOC tidak ada, pakai 3 query ini sebagai pengganti baris CALL di atas:
// MATCH (h:Hotspot {kelas:'rendah'}) SET h:Rendah;  MATCH (h:Hotspot {kelas:'sedang'}) SET h:Sedang;  MATCH (h:Hotspot {kelas:'tinggi'}) SET h:Tinggi;

// 3) Edge (tidak berarah & tidak berbobot: disimpan sekali, diquery tanpa arah)
LOAD CSV WITH HEADERS FROM 'file:///hotspot_edges.csv' AS r
MATCH (a:Hotspot {hotspotId: toInteger(r.`:START_ID`)}), (b:Hotspot {hotspotId: toInteger(r.`:END_ID`)})
CREATE (a)-[:SPATIOTEMPORAL_NEAR {jarak_km: toFloat(r.`jarak_km:float`), selisih_jam: toFloat(r.`selisih_jam:float`)}]->(b);

// ===== Verifikasi =====
MATCH (h:Hotspot) RETURN h.kelas AS kelas, count(*) AS jumlah;
MATCH ()-[r:SPATIOTEMPORAL_NEAR]-() RETURN count(r)/2 AS jumlah_edge;

// ===== Tampilan graf (jawaban visual dosen) =====
// Episode kecil agar jelas (tanpa panah: tulis relasi tanpa >)
MATCH (a:Hotspot)-[r:SPATIOTEMPORAL_NEAR]-(b:Hotspot)
WITH a, count(r) AS derajat WHERE derajat >= 4 AND derajat <= 8
WITH a LIMIT 1
MATCH p=(a)-[:SPATIOTEMPORAL_NEAR]-(b) RETURN p;

// Derajat (jumlah tetangga) per kelas: dasar ukuran node
MATCH (h:Hotspot)-[r:SPATIOTEMPORAL_NEAR]-() RETURN h.kelas, avg(count(r)) AS rata2_derajat;
// (jika error agregasi: MATCH (h:Hotspot) OPTIONAL MATCH (h)-[r:SPATIOTEMPORAL_NEAR]-() WITH h, count(r) AS d RETURN h.kelas, avg(d))

// Homophily: proporsi edge dengan kelas sama
MATCH (a)-[:SPATIOTEMPORAL_NEAR]->(b) RETURN avg(CASE WHEN a.kelas=b.kelas THEN 1.0 ELSE 0.0 END) AS homophily;

// ===== Styling di Neo4j Browser (ketik ":style" lalu atur manual, atau paste GRASS ini) =====
// Rendah = hijau #2ca02c, Sedang = oranye #ff9f1c, Tinggi = merah #d62728; Size node = degree; Edge width sama; tanpa panah.
