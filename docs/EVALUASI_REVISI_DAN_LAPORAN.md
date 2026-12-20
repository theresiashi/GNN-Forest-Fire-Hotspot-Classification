# Evaluasi akhir: revisi dosen, panduan UAS, kode, dan laporan

## 1. Apakah ini "scraping"?
**Bukan, dan jangan ditulis "scraping" di laporan.**
- *Web scraping* artinya mengambil data dengan membaca halaman HTML sebuah situs. Kita tidak melakukannya.
- Yang kita lakukan: **akuisisi data resmi** (FIRMS Archive Download dan geoBoundaries, keduanya diunduh terprogram oleh notebook 01; tersedia juga fungsi pengunduhan ulang lewat FIRMS API), lalu **cleaning** dan **archiving** (manifest SHA-256, folder `raw/interim/processed`), dan terakhir **menyusun dataset baru** (grid 2 km, simpul N, tiga jenis busur, panel Opsi B).
- Panduan UAS memberi nilai tambah untuk tim yang **menyusun dataset sendiri** melalui *scraping, cleaning, archiving*. Kita memenuhi semangat poin itu lewat penyusunan dataset sendiri. Tulis di laporan: **"akuisisi terprogram, cleaning, archiving, dan penyusunan dataset graf baru"**.
- Kalau dosen bertanya, jawab: *"Datanya dari API dan arsip resmi NASA, jadi tidak perlu di-scrape. Kontribusi kami ada di penyusunan dataset graf: grid 2 km, simpul non-hotspot, relasi H–N dan N–N, serta panel sel per bulan. Semuanya bisa direproduksi dari data mentah, dan sudah diverifikasi identik."*

## 2. Revisi dosen: status
| No | Revisi | Status | Bukti |
|---|---|---|---|
| 1 | Tambah simpul non-hotspot (N) | ✅ 19.206 sel 2 × 2 km | NB01 §7, `01_ontologi_graf_heterogen.png` |
| 2 | Relasi H–H dan H–N | ✅ 286.433 dan 96.292 | NB01 §6–7 |
| 3 | Kriteria H–N berbeda (N tanpa waktu) | ✅ ≤ 5 km, maks 5 sel, tanpa syarat waktu; ditambah ablasi k dan sensitivitas H–H | NB01, NB03 §4–5 |
| 4 | Karakteristik FIRMS, FRP rendah ≠ selalu karhutla | ✅ **Diperkuat**: kolom `type` FIRMS menunjukkan 1.702 deteksi (9,5% archive) adalah *sumber panas statis darat*, median FRP 1,52 MW (vegetasi 3,67 MW), 60% berkelas rendah. Proporsinya 16–18% pada hotspot terisolasi atau klaster kecil, tetapi hanya 0,3–1% pada klaster besar | NB02 §2, `02_firms_type_frp.png`, `02_frp_menurut_klaster.png` |
| 5 | Pola klaster (contoh Riau 2025) | ✅ 6.465 komponen; episode terbesar 433 hotspot (16–20 Juli 2025, 65,6% tinggi); 10 episode terbesar | NB02 §4, `02_episode_juli_2025.png` |
| – | Sumber data non-hotspot | ✅ dari grid wilayah Riau + ketiadaan deteksi FIRMS 2021–2026 | NB01 §7 |
| – | Evaluasi ulang fitur dan label | ✅ tabel keputusan fitur/label (FRP, lat/lon, `type` tidak dipakai, beserta alasannya) | NB03 §1 |
| – | Tujuan: intensitas FRP atau status hotspot | ✅ keduanya: Opsi A (utama) dan Opsi B (status sel bulan depan) | NB03, NB04 |

## 3. Panduan UAS: status
| Ketentuan | Status | Tindakan |
|---|---|---|
| Laman GitHub, semua anggota tergabung | ⚠️ baru 1 kontributor | Undang Bernicca, Nurma, Siti sebagai collaborator dan minta mereka commit sendiri (lihat `LANGKAH_COMMIT_VSCODE.md`) |
| Seluruh source code dalam Jupyter Notebook | ✅ notebook 01–05 + notebook asli anggota | — |
| README.md | ✅ diperbarui dengan angka final | — |
| Visualisasi mentah (notebook/output folder) | ✅ semua notebook **sudah berisi output**; 15+ gambar di `outputs/figures/`, keluaran anggota di `hasil/` | Paket Gemini sebelumnya **tidak berisi output sama sekali** |
| Ketepatan waktu commit | ⚠️ | Commit dan push sebelum tenggat |
| Nilai tambah dataset sendiri | ✅ | Lihat bagian 1 |
| Laporan akhir (hardcopy) dan seminar | ⚠️ | Perbaiki laporan sesuai bagian 5 |

## 4. Kesalahan yang ditemukan di paket "siap jalan" (Gemini) dan sudah diperbaiki
1. **Bug fatal sensitivitas H–H.** `astype("int64") // 10**9` mengasumsikan nanodetik, padahal pandas 3 menyimpan mikrodetik. Akibatnya jendela "6 jam" menjadi 6.000 jam, dan 5 km / 24 jam menghasilkan **1.434.541 busur** (seharusnya 286.433). **Semua angka sensitivitas di draf laporan tidak valid.** Diperbaiki dengan `pd.Timedelta`, dan ada `assert` bahwa 5 km / 24 jam = 286.433.
2. **Notebook tanpa output.** Tidak ada satu pun grafik atau tabel yang tersimpan, padahal panduan mewajibkan visualisasi mentah.
3. **Tidak ada kode raw → simpul N dan busur.** File `data/interim` muncul begitu saja. Pembentukan grid, N, H–N, dan N–N (inti revisi) tidak terlihat di repo. Sekarang ada di NB01 dan terbukti **identik 100%** dengan dataset yang dipakai.
4. **Poligon Riau (`geojson`) tidak ada di `data/raw`**, sehingga filter wilayah tidak bisa direproduksi.
5. **Cypher dashboard [6]** memanggil `h.ts_iso`, padahal properti yang tersimpan adalah `timestamp`. Hasilnya kolom kosong.
6. **Angka README berbeda dengan angka draf laporan** (misalnya heterogen 0,7630 di README vs 0,7707 di laporan). Sekarang semua angka diambil dari satu kali run yang tersimpan di `outputs/tables/`.
7. Klaim "GCN heterogen terbaik" dan "k = 5 optimal" tidak didukung data: selisihnya lebih kecil daripada simpangan baku antar-seed.

## 5. Perbaikan laporan akhir (Draft_Laporan_Akhir_Kelompok_11.docx)
**Kop:** "Fakultas Matematika Ilmu Pengetahuan dan IPA" → **"Fakultas Matematika dan Ilmu Pengetahuan Alam"**.

**Proses wrangling:** hapus "verifikasi QGIS" (kita tidak memakai QGIS; filter memakai GeoPandas). Tambahkan bahwa kolom `type` **dipertahankan sebagai `firms_type` untuk analisis** (bukan dibuang), dan tambahkan tabel audit cleaning (`01_audit_cleaning.csv`). Ganti potongan kode di laporan dengan kode asli dari NB01 (yang ada sekarang memakai `scaler.fit`, padahal di kode tidak ada).

**Hasil ENA:** tambahkan temuan tipe FIRMS (bagian 2, baris 4) dan tabel 10 episode terbesar. Koreksi: "99,5% titik panas terhubung ke sel N" sudah benar; "Gambar 11: 1.625 busur H–N" sudah benar.

**Hasil eksperimen Opsi A (ganti tabel):**
| Model | Macro-F1 | Accuracy |
|---|---|---|
| GCN + skip (H–H) | 0,7676 ± 0,0036 | 0,7755 ± 0,0013 |
| GCN heterogen (H+N) | 0,7665 ± 0,0026 | 0,7761 ± 0,0010 |
| MLP + agregasi (19 fitur) | 0,7651 ± 0,0027 | 0,7723 ± 0,0030 |
| MLP (13 fitur) | 0,7441 ± 0,0090 | 0,7531 ± 0,0051 |
| GCN polos | 0,6271 ± 0,0078 | 0,6402 ± 0,0043 |

F1 per kelas (rata-rata 3 seed, GCN heterogen): rendah 0,842 · sedang 0,622 · tinggi 0,835.

**Ablasi k (ganti tabel dan narasi):** k = 3: 0,7698 ± 0,0053 (60.817 busur); k = 5: 0,7665 ± 0,0026 (96.292); k = 10: 0,7656 ± 0,0041 (164.254). Narasi yang jujur: *"jumlah tetangga N tidak berpengaruh nyata; k = 5 dipertahankan sebagai kompromi cakupan konteks. Simpul N baru akan bermakna bila diberi fitur lingkungan."*

**Sensitivitas H–H (ganti seluruh tabel; angka lama salah):**
| Ambang | Busur H–H | Macro-F1 |
|---|---|---|
| 1 km / 6 jam | 34.935 | **0,7925 ± 0,0011** |
| 1 km / 24 jam | 90.792 | 0,7792 ± 0,0035 |
| 2 km / 24 jam | 175.309 | 0,7729 ± 0,0025 |
| 5 km / 6 jam | 102.862 | 0,7703 ± 0,0041 |
| 5 km / 24 jam (utama, sesuai arahan dosen) | 286.433 | 0,7676 ± 0,0036 |

Narasi: *"relasi yang lebih ketat, baik dari sisi jarak maupun waktu, menghasilkan tetangga yang lebih mirip, sehingga skor naik sampai +0,025. Ambang utama tetap 5 km / 24 jam sesuai rancangan dan arahan dosen, sedangkan 1 km / 6 jam dicatat sebagai temuan dan saran."*

**Opsi B (ganti tabel dan narasi; hidden 32, 3 seed):** GCN + skip PR-AUC 0,120 ± 0,042, ROC-AUC 0,853, F1 0,167; MLP PR-AUC 0,103, ROC-AUC 0,834, F1 0,165; GCN polos PR-AUC 0,084, ROC-AUC 0,869, F1 0,126; baseline persistence F1 **0,198** (PR-AUC 0,091, ROC-AUC 0,643). Narasi yang jujur: *"graf membantu pemeringkatan risiko (PR-AUC tertinggi), tetapi untuk keputusan biner belum mengalahkan baseline persistence; variansi GCN + skip antar-seed besar."* Skor risiko (`risiko_okt2026`) adalah **skor peringkat, bukan peluang terkalibrasi** (pos_weight 257 menggeser skor ke sekitar 0,5; ambang keputusan sekitar 0,86).

**Temuan dan kesimpulan:** ganti "GCN heterogen meraih kinerja tertinggi" menjadi *"graf meningkatkan macro-F1 sekitar 0,024 dibanding MLP; GCN + skip dan GCN heterogen setara; simpul N belum menambah skor karena fiturnya masih struktural."* Insight 3 diganti dengan hasil sensitivitas baru. Tambahkan insight tipe FIRMS (revisi 4).

**Saran:** tambahkan (a) fitur lingkungan untuk simpul N, (b) ambang H–H yang lebih ketat, (c) filter `type` = 2 bila produk NRT kelak menyediakan kolom ini, (d) definisi N yang hanya memakai periode latih (keterbatasan: saat ini status "tidak pernah hotspot" dihitung dari 2021–2026, termasuk periode uji).

**Gambar:** ganti gambar lama dengan berkas dari `outputs/figures/` (nama berkas sama dengan bagian notebook). Tambahkan screenshot Explore dan Dashboard Neo4j yang baru.

## 6. Persiapan presentasi Senin: pertanyaan yang mungkin muncul
1. *Kenapa N didefinisikan "tidak pernah hotspot 2021–2026"?* Karena FIRMS hanya mencatat deteksi; ketiadaan deteksi di seluruh periode adalah bukti terkuat bahwa lokasi itu non-hotspot. Keterbatasannya: definisi ini ikut memakai periode uji, sehingga perlu disebut di bagian keterbatasan.
2. *Kenapa H–N tanpa waktu?* Simpul N bersifat statis (wilayah), tidak punya waktu deteksi. Sesuai revisi nomor 3.
3. *Kenapa N tidak menaikkan skor?* Fitur N hanya struktural. Ablasi k menunjukkan jumlah tetangga N tidak berpengaruh. Ini temuan yang jujur, dan sarannya adalah fitur lingkungan.
4. *Apa bukti FRP rendah bukan kebakaran hutan?* Kolom `type` FIRMS dan tabel ukuran klaster (bagian 2, baris 4).
5. *Apakah ada kebocoran data?* Split kronologis; busur H–H dibentuk per split; tertile, z-score, dan fitur N dihitung dari train; FRP tidak dipakai sebagai fitur; `pernah_hotspot` tidak dipakai di Opsi B.
6. *Kenapa GCN polos jelek?* Over-smoothing: derajat sampai 391 dan homophily hanya 0,48, sehingga fitur diri tercampur dengan tetangga berbeda kelas. Jalur skip memisahkan bobot diri dan tetangga.
