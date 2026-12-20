# Panduan Neo4j Desktop: impor, Explore, dan Dashboard

Isi folder:

| Berkas | Fungsi |
|---|---|
| `import/*.csv` | Data siap impor, dibuat oleh `notebooks/05_ekspor_neo4j.ipynb` |
| `01_import.cypher` | Skrip impor: constraint, simpul, relasi, lapisan Episode, dan verifikasi |
| `02_dashboard.cypher` | 19 query kartu dashboard dalam 4 halaman |

## A. Impor (sekitar 5 menit)
1. Jalankan notebook 01 → 05 supaya `neo4j/import/` terisi (9 CSV).
2. Di Neo4j Desktop: buat atau pilih instance (Neo4j 5.21 ke atas), lalu **Start**.
3. Buka folder **import** milik instance (menu `…` pada instance → buka folder instance → `import`). Salin semua CSV dari `neo4j/import/` ke sana.
4. Buka tool **Query**, lalu jalankan `01_import.cypher` **blok demi blok** (blok 0 menghapus isi lama; lewati blok itu jika database masih kosong).
5. Blok 8 harus menghasilkan: Hotspot 21.091 · NonHotspot 19.206 · Episode 279 · SPATIOTEMPORAL_NEAR 286.433 · SPATIAL_NEAR 96.292 · ADJACENT 34.102.

Jika muncul error sintaks pada `CALL (row) {`, ganti setiap `CALL (row) {` menjadi `CALL { WITH row` (Neo4j versi lama). Jika muncul error *"can only be executed in an implicit transaction"*, tambahkan `:auto ` di awal blok itu.

## B. Tampilan graf yang bagus di **Explore** (Bloom)
Explore cocok untuk screenshot "graf hidup" di laporan dan PPT.

1. **Perspective** → buat baru dengan *Generate*. Kategori yang terbentuk: Hotspot, NonHotspot, Episode.
2. **Warna berbasis aturan** (Hotspot → *Rule-based styling* → properti `kelas_frp`):
   Rendah `#2ca02c`, Sedang `#ff9800`, Tinggi `#d62728`. NonHotspot: abu-abu `#9e9e9e`. Episode: ungu `#6a3d9a`.
3. **Ukuran simpul** Hotspot berdasarkan `derajat_hh` (range). Hasilnya: hub kebakaran tampak besar.
4. **Caption**: Hotspot → `kelas_frp`, NonHotspot → `cell_id`, Episode → `nama`.
5. **Warna relasi**: SPATIOTEMPORAL_NEAR merah tipis, SPATIAL_NEAR hijau, ADJACENT biru, BAGIAN_DARI ungu putus-putus.
6. Contoh pencarian (ketik di kotak search, pilih "Run Cypher" jika tersedia):
   - episode terbesar: `MATCH (e:Episode) WITH e ORDER BY e.ukuran DESC LIMIT 1 MATCH p=(h:Hotspot)-[:BAGIAN_DARI]->(e) RETURN p LIMIT 200`
   - satu hotspot lengkap: `MATCH p=(h:Hotspot {node_id:11805})-[*1..2]-() RETURN p LIMIT 150`
7. Gunakan **layout Coordinate** (jika tersedia) dengan `longitude` sebagai x dan `latitude` sebagai y. Graf akan tergambar seperti peta Riau.

## C. Dashboard (tool **Dashboards**)
Buat satu dashboard dengan **4 halaman**. Setiap kartu: **Add card** → tempel query dari `02_dashboard.cypher` → pilih tipe visualisasi yang tertulis di komentar.

| Halaman | Kartu | Pesan yang ditunjukkan ke dosen |
|---|---|---|
| 1 Ringkasan graf | 2 angka (H, N), bar relasi, pie kelas FRP, line per bulan, graf contoh ontologi | Graf heterogen sesuai revisi 1–3 |
| 2 FRP rendah (revisi 4) | bar kelas × ukuran klaster, tabel tipe FIRMS, graf hotspot terisolasi "sumber statis" + sel N | Tidak semua hotspot adalah karhutla |
| 3 Episode Juli 2025 (revisi 5) | bar per hari, tabel 10 episode, graf inti klaster, tabel degree centrality | Hotspot membentuk klaster/episode |
| 4 Hasil model | bar ketepatan per kelas, tabel aktual × prediksi, graf salah klasifikasi, tabel skor risiko Opsi B (skor peringkat, bukan peluang) | GNN memanfaatkan relasi; peringatan dini |

Tips agar rapi: kartu angka kecil di baris atas, grafik di tengah, kartu graf dibuat lebar. Atur warna kelas sama di semua kartu (Rendah hijau, Sedang oranye, Tinggi merah). Ekspor dashboard sebagai JSON lalu simpan ke `neo4j/dashboard_kelompok11.json` untuk di-commit.

Kartu bertanda **Map** memakai properti `lokasi` (point). Jika versi Dashboards-mu belum punya tipe Map, buka https://neodash.graphapp.io dan hubungkan ke `neo4j://localhost:7687`. Tipe *Map* di NeoDash membaca properti point secara otomatis.
