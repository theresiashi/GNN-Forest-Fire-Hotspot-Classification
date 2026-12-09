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

## Cara menjalankan
Buka notebook di Google Colab, unggah `DL_FIRE_SV-C2_832525.zip` saat diminta, lalu *Runtime → Run all* (±5 menit di CPU). Poligon Riau diunduh otomatis dari geoBoundaries; bila kelompok punya poligon QGIS sendiri, simpan sebagai `data/riau.geojson`.

## Progres
- [x] Akuisisi + penggabungan archive/NRT, filter poligon Riau, pembersihan, EDA
- [x] Pra-proses (split kronologis 70/15/15, label tertile, 13 fitur)
- [x] Pembentukan graf + statistik graf + visualisasi (statis, peta, interaktif)
- [x] Arsitektur GCN + pelatihan awal vs MLP, uji sensitivitas ambang awal
- [ ] Pemilihan ambang final via validasi, ablasi fitur, analisis galat, laporan akhir

Data: NASA FIRMS (https://firms.modaps.eosdis.nasa.gov/). Batas administrasi: geoBoundaries (CC BY 4.0).
