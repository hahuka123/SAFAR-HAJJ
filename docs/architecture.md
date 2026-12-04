# Arsitektur Sistem SAFAR

Dokumen ini menjelaskan arsitektur fondasi platform **SAFAR** (direktori dan marketplace Haji Khusus serta Umrah).

## 1. Gambaran Umum Arsitektur

SAFAR dirancang sebagai **monorepo** yang memisahkan aplikasi client (Web dan Mobile) dari definisi backend database (`supabase/`) dan pipeline analitik (`ml/`), namun tetap berbagi satu sumber kebenaran (*single source of truth*) pada satu project **Supabase**.

```text
+-----------------------+        +-----------------------+
|   SAFAR Web Client    |        |  SAFAR Mobile Client  |
|  React + TypeScript   |        |        Flutter        |
|    Vite -> Vercel     |        |    Android & iOS      |
+-----------+-----------+        +-----------+-----------+
            |                                |
            |   HTTPS / Anon Key + User JWT  |
            +---------------+----------------+
                            |
                            v
            +-------------------------------+
            |       Supabase Platform       |
            | - Supabase Auth (Google OAuth)|
            | - PostgreSQL + RLS            |
            | - Storage (Dokumen & Media)   |
            | - Edge Functions (Server-side)|
            +---------------+---------------+
                            ^
                            | (Tahap Berikutnya: Batch / API Service)
                            |
            +---------------+---------------+
            |     SAFAR ML Service (ml/)    |
            |            Python             |
            +-------------------------------+
```

## 2. Pemisahan Tanggung Jawab per Direktori

### `apps/web` (React + Vite)
- Melayani pengguna web untuk seluruh peran: Jamaah (eksplorasi direktori/marketplace), Travel (portal pengelolaan paket & profil), serta Admin Platform (dashboard verifikasi & moderasi).
- Di-deploy ke **Vercel** sebagai Static/SPA bundle (`vercel.json` menangani rewrite ke `index.html`).
- Hanya mengakses Supabase menggunakan `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY`.

### `apps/mobile` (Flutter)
- Melayani pengalaman mobile native (Android & iOS) terutama bagi Jamaah serta notifikasi/operasional cepat untuk Travel pada tahap lanjutan.
- Mengonsumsi project Supabase dan skema PostgreSQL yang sama persis dengan `apps/web`.
- Konfigurasi disuntikkan melalui `--dart-define` / `--dart-define-from-file` agar tidak ada kredensial tertanam di source code.

### `supabase/` (Backend & PostgreSQL)
- Menyimpan definisi migrasi SQL (`supabase/migrations/`), template data pengembangan (`supabase/seed.sql`), dan konfigurasi lokal (`supabase/config.toml`).
- Semua akses data dari client dijaga oleh **Row Level Security (RLS)** berbasis `auth.uid()` dan role pengguna.
- Operasi yang membutuhkan hak istimewa (*privileged operations*), seperti persetujuan verifikasi travel atau webhook pembayaran, nantinya dijalankan melalui Supabase Edge Functions / server-side terproteksi — **bukan** dari client.

### `ml/` (Python Machine Learning — Tahap Berikutnya)
- Terisolasi dari runtime web dan mobile.
- Akan dikembangkan pada fase lanjutan untuk rekomendasi paket, deteksi anomali harga, dan skor kepercayaan penyelenggara travel.

## 3. Prinsip Keamanan & Konfigurasi

1. **Zero Secret in Client**: `SUPABASE_SERVICE_ROLE_KEY`, secret OAuth, dan credential privat **dilarang keras** masuk ke `apps/web` atau `apps/mobile`.
2. **Environment Separation**: Variabel sensitif berada di file `.env*` lokal (dikecualikan oleh `.gitignore`), Vercel Environment Variables (untuk web), dan secret store CI/CD (untuk mobile/ML).
3. **Database Protection**: Selama fase fondasi, migrasi hanya disiapkan secara lokal dan tidak dijalankan terhadap database remote yang sudah ada.
4. **Defense in Depth**: Validasi input dilakukan di UI, tipe data client, constraint PostgreSQL, dan kebijakan RLS.
