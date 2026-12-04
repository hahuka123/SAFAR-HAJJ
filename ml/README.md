# SAFAR Machine Learning (`ml/`)

Direktori ini disiapkan untuk pengembangan kapabilitas Machine Learning SAFAR pada tahap berikutnya menggunakan Python.

## Rencana Penggunaan (Tahap Berikutnya)

- Rekomendasi paket Umrah dan Haji Khusus berbasis preferensi jamaah.
- Deteksi anomali harga atau indikasi penawaran tidak wajar.
- Analitik dan skor kepercayaan penyelenggara travel berbasis data historis.

## Struktur Direktori

- `src/`: Kode sumber modul dan pipeline ML.
- `data/`: Dataset lokal (`raw/` dan `processed/`, diabaikan oleh `.gitignore`).
- `notebooks/`: Eksplorasi data (Jupyter notebooks).
- `models/`: Artefak model terlatih (diabaikan oleh `.gitignore`).

## Setup Awal (Saat Python Tersedia)

```bash
cd ml
python -m venv .venv
# Windows PowerShell:
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```
