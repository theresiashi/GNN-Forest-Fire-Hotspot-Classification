// ============================================================================
// Query Dashboard NeoDash / Neo4j Browser
// ============================================================================

// [1] KPI: Total Hotspot (harusnya 21091)
MATCH (h:Hotspot) RETURN count(h) AS Total_Hotspot;

// [1b] KPI: Total NonHotspot (harusnya 19206)
MATCH (n:NonHotspot) RETURN count(n) AS Total_NonHotspot;

// [2] Peta Interaktif (Map): Juli 2025 + sel penyangga N
MATCH (h:Hotspot {bulan: '2025-07'})
OPTIONAL MATCH (h)-[r:SPATIAL_NEAR]->(n:NonHotspot)
RETURN h, n LIMIT 1500;

// [3] Graph: Episode Kebakaran Terbesar (18-19 Juli 2025, inti derajat >= 150)
MATCH (h1:Hotspot)-[r1:SPATIOTEMPORAL_NEAR]-(h2:Hotspot)
WHERE h1.timestamp >= datetime('2025-07-18T00:00:00Z')
  AND h1.timestamp <= datetime('2025-07-19T23:59:59Z')
  AND h1.degree_hh >= 150
OPTIONAL MATCH (h1)-[r2:SPATIAL_NEAR]->(n:NonHotspot)
RETURN h1, r1, h2, r2, n LIMIT 400;

// [4] Graph: Hotspot Terisolasi FRP Rendah (indikasi sumber panas non-karhutla)
MATCH (h:Hotspot {degree_hh: 0, kelas_frp: 'Rendah'})-[r:SPATIAL_NEAR]->(n:NonHotspot)
RETURN h, r, n LIMIT 120;

// [5] Bar Chart: Tren Hotspot Bulanan
MATCH (h:Hotspot)
RETURN h.bulan AS Bulan, count(h) AS Jumlah_Hotspot
ORDER BY Bulan;

// [6] Table: Top 10 Hotspot Paling Sentral (Hub)
MATCH (h:Hotspot)
RETURN h.node_id AS ID, h.ts_iso AS Waktu_UTC, h.kelas_frp AS Kelas,
       h.frp AS FRP_MW, h.degree_hh AS Derajat_HH, h.latitude AS Lat, h.longitude AS Lon
ORDER BY h.degree_hh DESC LIMIT 10;
