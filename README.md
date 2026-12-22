# Klasifikasi Intensitas Titik Panas Kebakaran Hutan dan Lahan di Provinsi Riau Menggunakan Graph Neural Network dan Data NASA FIRMS

Proyek UAS **Graf Sains Data 2026/2027** · S1 Sains Data FMIPA Universitas Negeri Surabaya · Kelas 2023C · **Kelompok 11**

| Anggota | NIM | Kontribusi utama |
|---|---|---|
| Aghasi Yanda Wafa Azizah (ketua) | 23031554039 | Desain graf heterogen, akuisisi & pembentukan dataset, integrasi semua alur dan revisi ( akusisi, EDA, ENA, MODEL), Neo4j, laporan akhir, laporan progress, proposal ide, Commit GitHub |
| Bernicca Olivia Sullivani | 23031554176 | Cleaning check, EDA , PPT, Laporan akhir  |
| Nurma Aulia Azizah | 23031554183 | ENA, PPT, Laporan akhir |
| Siti Muftiah Ummatun | 23031554162 | Model Opsi A (MLP/GCN/heterogen) dan Opsi B, PPT, Laporan akhir |

Jenis permasalahan graf: **Node Classification**
- **Opsi A (utama):** kelas intensitas FRP (rendah / sedang / tinggi) setiap simpul hotspot.
- **Opsi B (pengembangan):** apakah sebuah sel 2 × 2 km menjadi hotspot pada bulan berikutnya (status hotspot vs non-hotspot).

## Dataset dan graf heterogen

| Komponen | Jumlah | Aturan |
|---|---:|---|
| Data mentah NASA FIRMS VIIRS S-NPP (archive + NRT) | 46.388 | 2 Jan 2021 – 27 Okt 2026 |
| **Simpul Hotspot (H)** di dalam poligon Riau | **21.091** | 13 fitur; label tertile FRP train (≤ 1,87 / ≤ 5,12 MW) |
| **Simpul NonHotspot (N)** | **19.206** | sel grid 2 × 2 km yang tidak pernah berisi hotspot 2021–2026 |
| H–H `SPATIOTEMPORAL_NEAR` | 286.433 | ≤ 5 km **dan** ≤ 24 jam, dibentuk per split |
| H–N `SPATIAL_NEAR` | 96.292 | ≤ 5 km, maks 5 sel N terdekat, **tanpa syarat waktu** |
| N–N `ADJACENT` | 34.102 | sel N bersebelahan (4 arah) |
| Panel Opsi B | 1.572.060 | 22.458 sel × 70 bulan (`data/processed/dataset_B.csv.gz`) |

![Ontologi](outputs/figures/01_ontologi_graf_heterogen.png)

## Struktur repositori
```
data/raw/            data mentah FIRMS + poligon Riau + MANIFEST.csv (SHA-256)
data/interim/        simpul dan busur graf (hasil notebook 01) + atribut analisis
data/processed/      dataset_B.csv.gz (Opsi B)
notebooks/           01–05 = alur final (jalankan berurutan)
notebooks/anggota/   notebook asli Bernicca, Nurma, Siti
hasil/               keluaran asli tiap anggota (gambar, tabel)
outputs/figures      semua visualisasi final; outputs/tables = semua tabel hasil
neo4j/               CSV impor, skrip Cypher impor + dashboard, panduan Neo4j
docs/                evaluasi revisi dan langkah commit
archive_progress/    versi notebook lama (arsip, tidak dipakai lagi)
```

| Notebook | Isi | Revisi dosen |
|---|---|---|
| `01_akuisisi_cleaning_graf` | akuisisi terprogram, manifest arsip, merge, filter poligon, audit cleaning, label, H–H, grid → N, H–N, N–N | 1, 2, 3; sumber data non-hotspot |
| `02_eda_ena` | EDA waktu & FRP, tipe FIRMS, FRP vs ukuran klaster, ENA, episode Juli 2025 | 4, 5 |
| `03_model_opsi_A` | evaluasi ulang fitur & label, 5 model × 3 seed, ablasi k, sensitivitas ambang H–H | evaluasi fitur, label, tujuan |
| `04_model_opsi_B` | panel sel × bulan, baseline, MLP / GCN / GCN + skip, ambang dari validasi, peta risiko | prediksi status hotspot vs non-hotspot |
| `05_ekspor_neo4j` | CSV Neo4j dengan properti analisis dan prediksi | visualisasi graf |

## Hasil utama
**Opsi A — data uji (Agu–Okt 2026, seluruhnya NRT), rata-rata ± std 3 seed**

| Model | Macro-F1 | Accuracy |
|---|---:|---:|
| GCN + skip (H–H) | **0,7676 ± 0,0036** | 0,7755 |
| GCN heterogen (H + N) | 0,7665 ± 0,0026 | 0,7761 |
| MLP + agregasi tetangga (19 fitur) | 0,7651 ± 0,0027 | 0,7723 |
| MLP (13 fitur, tanpa graf) | 0,7441 ± 0,0090 | 0,7531 |
| GCN polos (H–H) | 0,6271 ± 0,0078 | 0,6402 |

- Graf menaikkan macro-F1 sekitar **+0,024** dibanding MLP. GCN polos mengalami over-smoothing, dan jalur skip memperbaikinya (+0,14).
- Simpul N **belum menambah skor** (selisih masih di dalam std), karena fiturnya masih struktural. Hasil ablasi k = 3 / 5 / 10: 0,770 / 0,767 / 0,766, tidak berbeda nyata.
- Sensitivitas ambang H–H: **1 km / 6 jam memberi macro-F1 0,7925 ± 0,0011** (34.935 busur), lebih tinggi daripada 5 km / 24 jam (0,7676). Relasi yang lebih ketat lebih informatif.

**Opsi B — sel menjadi hotspot bulan depan (uji Agu–Sep 2026, positif 0,70%), rata-rata 3 seed**

| Model | PR-AUC | ROC-AUC | F1 kelas terbakar |
|---|---:|---:|---:|
| GCN + skip | **0,120 ± 0,042** | 0,853 ± 0,036 | 0,167 ± 0,054 |
| MLP (tanpa graf) | 0,103 ± 0,005 | 0,834 ± 0,008 | 0,165 ± 0,010 |
| GCN polos | 0,084 ± 0,004 | 0,869 ± 0,010 | 0,126 ± 0,003 |
| Baseline persistence (bulan ini ada hotspot) | 0,091 | 0,643 | **0,198** |

Model graf lebih baik dalam **mengurutkan** sel menurut risiko (PR-AUC dan ROC-AUC di atas baseline). Namun pada keputusan ya/tidak, F1-nya belum mengalahkan aturan sederhana "bulan ini terbakar → bulan depan terbakar". Fitur cuaca dan lahan dibutuhkan untuk perbaikan.

## Cara menjalankan
```bash
pip install -r requirements.txt
cd notebooks
jupyter nbconvert --to notebook --execute --inplace 01_akuisisi_cleaning_graf.ipynb   # lalu 02, 03, 04, 05
```
Atau buka di VS Code / Colab dan pilih **Run All** berurutan (01 → 05). Perkiraan waktu di CPU: 01–02 < 1 menit, 03 ± 15 menit, 04 ± 30 menit.
Untuk Neo4j Desktop, lihat [`neo4j/README_NEO4J.md`](neo4j/README_NEO4J.md).

## Sumber data
- NASA FIRMS, VIIRS S-NPP 375 m (SV-C2), https://firms.modaps.eosdis.nasa.gov/ (Archive Download; NRT)
- geoBoundaries IDN ADM1, https://www.geoboundaries.org/
