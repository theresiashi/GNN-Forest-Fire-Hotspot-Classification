# Impor ke Neo4j (subset 18–20 Juli 2025: 1.103 node, 77.586 edge)
Subset dipilih karena periode terpadat (puncak karhutla). Graf penuh (±1,4 juta edge) terlalu besar untuk AuraDB Free (batas 400 ribu relasi).

## Neo4j Desktop / Server
1. Salin `hotspot_nodes.csv` dan `hotspot_edges.csv` ke folder `import` (Desktop: ... > Open folder > Import).
2. Buka Neo4j Browser, jalankan `import.cypher` blok demi blok.
3. Kalau `apoc` belum terpasang, pakai 3 query `SET h:Rendah/Sedang/Tinggi` di komentar.

## AuraDB Free (cloud)
`LOAD CSV` butuh URL publik: unggah 2 CSV ke GitHub, ambil link *Raw*, lalu ganti `file:///hotspot_nodes.csv` dengan URL raw tersebut.

## Konvensi graf
Tidak berarah (query tanpa tanda panah `-[:SPATIOTEMPORAL_NEAR]-`), tidak berbobot (jarak_km & selisih_jam hanya atribut/syarat, bukan bobot), warna node = kelas FRP, ukuran = derajat.
