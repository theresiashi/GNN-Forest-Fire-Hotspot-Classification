# GNN untuk Klasifikasi Intensitas Hotspot Kebakaran Hutan dan Lahan di Provinsi Riau (NASA FIRMS)

Proyek UAS Graf Sains Data 2026/2027, Kelas 2023C, Kelompok Aghasi.
Ketua: Aghasi Yanda Wafa Azizah · Anggota: Bernicca Olivia Sullivani, Nurma Aulia Azizah, Siti Muftiah Ummatun

## Masalah dan tujuan
Karhutla di Riau berulang tiap kemarau. NASA FIRMS (VIIRS S-NPP) memberi titik panas beserta Fire Radiative Power (FRP). Deteksi yang berdekatan dalam ruang dan waktu biasanya bagian dari kejadian yang sama, tetapi model tabular memperlakukannya terpisah. Proyek ini memodelkan hotspot sebagai graf dan memakai GCN untuk mengklasifikasikan intensitas FRP (rendah / sedang / tinggi).

## Desain graf
| Komponen | Keputusan |
|---|---|
| Node | 1 jenis: HOTSPOT (deteksi VIIRS di dalam poligon Riau), 13 fitur |
| Edge | 1 jenis: SPATIOTEMPORAL_NEAR, jarak Haversine ≤ 5 km **dan** selisih waktu ≤ 24 jam |
| Arah / bobot | Tidak berarah, tidak berbobot |
| Label | Tertile FRP dari data latih (FRP tidak masuk fitur) |
| Tugas | Node classification, inductive temporal (graf train/val/test dibentuk terpisah) |
| Model | GCN 2 lapis, varian GCN + skip connection, baseline MLP |

## Struktur repositori
```
UAS_GSD_Kelompok_Aghasi_Progress.ipynb   notebook utama (jalankan berurutan)
data/                                    letakkan 2 CSV FIRMS (atau ZIP) di sini
outputs/figures/                         01–10 gambar (filter spasial, EDA, statistik graf, visual graf, arsitektur, hasil)
outputs/graf_interaktif_pyvis.html       graf interaktif (buka di browser)
outputs/graf_peta_folium.html            graf di atas peta (buka di browser)
outputs/dataset_riau_hotspot/            node + edge hasil olahan + DATA_CARD.md
```



Data: NASA FIRMS (https://firms.modaps.eosdis.nasa.gov/). Batas administrasi: geoBoundaries (CC BY 4.0).
