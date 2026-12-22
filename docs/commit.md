# Langkah commit di VS Code (repo `GNN-Forest-Fire-Hotspot-Classification`)

Panduan UAS menilai **waktu commit terakhir** dan mewajibkan **setiap anggota tergabung** di repositori. Commit dibuat bertahap, supaya riwayatnya memperlihatkan alur kerja.

## 1. Siapkan folder
1. Buka folder repo lokalmu di VS Code (folder yang ada `.git` di dalamnya).
2. **Hapus isi lama kecuali folder `.git`**, lalu salin seluruh isi zip `repo_final_kelompok11` ke folder itu.
3. Terminal VS Code: `pip install -r requirements.txt`

## 2. (Opsional) Jalankan ulang notebook
Semua notebook di zip **sudah dijalankan dan sudah berisi output**, jadi langkah ini boleh dilewati. Jika ingin menjalankan ulang, buka `notebooks/01…` sampai `05…` dan pilih **Run All** berurutan.

## 3. Commit bertahap (panel Source Control, atau terminal)
```bash
git add data/raw .gitignore requirements.txt
git commit -m "data: arsip data mentah FIRMS + poligon Riau + manifest SHA-256"

git add notebooks/01_akuisisi_cleaning_graf.ipynb data/interim outputs/tables/01_* outputs/figures/01_*
git commit -m "01: akuisisi, cleaning, simpul N (grid 2 km), busur H-H, H-N, N-N"

git add notebooks/02_eda_ena.ipynb outputs/tables/02_* outputs/figures/02_*
git commit -m "02: EDA dan ENA (tipe FIRMS, FRP rendah vs klaster, episode Juli 2025)"

git add notebooks/03_model_opsi_A.ipynb outputs/tables/03_* outputs/figures/03_*
git commit -m "03: Opsi A 5 model x 3 seed, ablasi k, sensitivitas ambang H-H (perbaikan satuan waktu)"

git add notebooks/04_model_opsi_B.ipynb data/processed outputs/tables/04_* outputs/figures/04_*
git commit -m "04: Opsi B panel sel x bulan, baseline, ambang dari validasi, peta risiko"

git add notebooks/05_ekspor_neo4j.ipynb neo4j
git commit -m "05: ekspor Neo4j + skrip impor dan dashboard"

git add README.md docs archive_progress
git add -A
git commit -m "docs: README final, evaluasi revisi, arsip versi lama"
git push
```

## 4. Anggota tergabung di repositori
1. GitHub → repo → **Settings → Collaborators → Add people**. Undang akun GitHub Bernicca, Nurma, dan Siti.
2. Setelah undangan diterima, minta **setiap anggota meng-commit sendiri** notebook dan hasilnya (lewat GitHub web: **Add file → Upload files**):
   - Bernicca → `notebooks/anggota/01_bernicca_dataset_B_eda.ipynb` + `hasil/bernicca/`
   - Nurma → `notebooks/anggota/02_nurma_ena_variasi.ipynb` + `hasil/nurma/`
   - Siti → `notebooks/anggota/03_siti_model_A.ipynb`, `04_siti_model_B.ipynb` + `hasil/siti/`

   Dengan cara ini, nama setiap anggota muncul di daftar *contributors*. Jika waktunya mepet, kamu boleh meng-commit folder itu sendiri, tetapi keanggotaan collaborator tetap wajib.
3. Pastikan **commit terakhir sebelum batas waktu**. Jangan commit perubahan kecil sesudah tenggat, karena waktu commit terakhir itulah yang dinilai.

## 5. Neo4j
Lihat `neo4j/README_NEO4J.md`. Simpan screenshot hasil Explore dan Dashboard ke `outputs/figures/neo4j_*.png`, ekspor JSON dashboard ke `neo4j/dashboard_kelompok11.json`, lalu commit:
```bash
git add outputs/figures/neo4j_* neo4j/dashboard_kelompok11.json
git commit -m "neo4j: screenshot explore dan dashboard"
git push
```
