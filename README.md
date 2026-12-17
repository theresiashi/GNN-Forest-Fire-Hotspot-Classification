# Klasifikasi Intensitas Titik Panas Karhutla di Provinsi Riau Menggunakan GNN

Proyek UAS Mata Kuliah **Graf Sains Data** (S1 Sains Data, FMIPA, Universitas Negeri Surabaya — Kelas 2023C).

## Anggota Kelompok 11
- **Aghasi Yanda Wafa Azizah** (23031554039) — Ketua
- **Bernicca Olivia Sullivani** (23031554176)
- **Nurma Aulia Azizah** (23031554183)
- **Siti Muftiah Ummatun** (23031554162)

## Ringkasan Dataset & Graf Heterogen
- **Sumber:** NASA FIRMS VIIRS S-NPP (SV-C2), 2 Jan 2021–27 Okt 2026 (46.388 baris mentah → **21.091** deteksi di Provinsi Riau).
- **Simpul (40.297 total):** `Hotspot` (21.091) dan `NonHotspot` (19.206 sel grid 2×2 km tanpa hotspot).
- **Busur (416.827 total):** `SPATIOTEMPORAL_NEAR` H–H (286.433; ≤ 5 km & ≤ 24 jam, terpisah per *split*), `SPATIAL_NEAR` H–N (96.292; ≤ 5 km tanpa syarat waktu, maks 5 sel), dan `ADJACENT` N–N (34.102).

## Hasil Utama Opsi A (Test Set, 3 Seed)
| Model | Macro-F1 | Accuracy |
| :--- | :---: | :---: |
| GCN + skip (H–H) | **0,7675 ± 0,0011** | **0,7759 ± 0,0009** |
| GCN heterogen (H+N, k=5) | 0,7630 ± 0,0052 | 0,7709 ± 0,0044 |
| MLP + agregasi (19 fitur) | 0,7623 ± 0,0011 | 0,7695 ± 0,0016 |
| MLP (13 fitur) | 0,7421 ± 0,0094 | 0,7522 ± 0,0053 |
| GCN polos (H–H) | 0,6180 ± 0,0059 | 0,6341 ± 0,0029 |

## Cara Menjalankan
1. Instal dependensi: `pip install -r requirements.txt`
2. Buka `notebooks/pipeline_lengkap_kel11.ipynb` di VS Code atau Google Colab.
3. Atur sakelar `RUN_TRAINING_A`, `RUN_ABLATION_A`, `RUN_SENSITIVITY_HH`, dan `RUN_TRAINING_B` di sel pertama, lalu jalankan sel secara berurutan.
4. Untuk Neo4j Desktop, salin CSV dari `neo4j/import/` ke folder *Import* database dan jalankan `neo4j/01_import_neo4j.cypher`.
