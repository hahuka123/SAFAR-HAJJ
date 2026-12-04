# SAFAR — Platform Direktori & Marketplace Haji Khusus serta Umrah

**SAFAR** adalah platform direktori terverifikasi dan marketplace untuk perjalanan **Haji Khusus** serta **Umrah** yang menghubungkan calon jamaah dengan penyelenggara resmi (PPIU/PIHK) secara transparan melalui aplikasi web dan mobile dalam satu ekosistem backend bersama.

## Stack Teknologi

| Komponen | Teknologi |
| --- | --- |
| **Web App** | React + TypeScript + Vite (deploy target: Vercel) |
| **Mobile App** | Flutter (Android & iOS) |
| **Backend & Database** | Supabase (PostgreSQL + Storage + Edge Functions) |
| **Autentikasi** | Supabase Auth (termasuk rencana Google OAuth) |
| **Machine Learning** | Python (`ml/`, dikembangkan pada tahap berikutnya) |
| **Version Control** | GitHub (Monorepo) |

## Struktur Monorepo

```text
SAFAR-HAJJ/
├── apps/
│   ├── web/                # Aplikasi web React + Vite
│   └── mobile/             # Aplikasi mobile Flutter
├── supabase/
│   ├── config.toml         # Konfigurasi Supabase lokal
│   ├── migrations/         # File migrasi PostgreSQL (belum dijalankan ke remote)
│   └── seed.sql            # Template seed data pengembangan
├── ml/                     # Persiapan proyek Machine Learning (Python)
├── docs/                   # Dokumentasi arsitektur, database, autentikasi, & roadmap
├── .gitignore              # Perlindungan environment variables, secret, & build artifacts
└── README.md               # Dokumentasi utama proyek
```

## Role Pengguna (Rancangan)

1. **Jamaah (`jamaah`)** — Mencari, membandingkan, dan memesan paket Haji Khusus/Umrah dari travel terverifikasi.
2. **Travel (`travel`)** — Penyelenggara perjalanan ibadah resmi (PPIU/PIHK) yang mengelola profil legalitas dan katalog paket.
3. **Admin Platform (`platform_admin`)** — Tim pengelola SAFAR untuk verifikasi dokumen travel, moderasi, dan tata kelola platform.

Detail rancangan autentikasi dan hak akses tersedia di [`docs/auth-and-rbac.md`](docs/auth-and-rbac.md).

## Cara Menjalankan Aplikasi

### 1. Web (`apps/web`)

Prasyarat: Node.js (v20+ direkomendasikan) dan npm.

```bash
cd apps/web
cp .env.example .env.local   # Isi VITE_SUPABASE_URL dan VITE_SUPABASE_ANON_KEY
npm install
npm run dev
```

Untuk build produksi:

```bash
cd apps/web
npm run build
```

### 2. Mobile (`apps/mobile`)

Prasyarat: Flutter SDK (channel `stable`, Dart `>=3.5.0`).

Jika direktori native (`android/`, `ios/`) belum di-generate oleh Flutter SDK pada mesin Anda, jalankan terlebih dahulu di dalam `apps/mobile`:

```bash
cd apps/mobile
flutter create . --platforms=android,ios
flutter pub get
flutter analyze
```

Menjalankan aplikasi mobile:

```bash
cd apps/mobile
cp .env.example .env
flutter run --dart-define-from-file=.env
```

### 3. Supabase (`supabase/`)

- Kedua aplikasi (`apps/web` dan `apps/mobile`) akan terhubung ke **satu project Supabase dan database PostgreSQL yang sama**.
- Pada tahap fondasi ini, **jangan** menjalankan migrasi ke database remote dan jangan mengubah project Supabase yang sudah ada.
- Hanya gunakan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` pada aplikasi client (`apps/web` dan `apps/mobile`). **Jangan pernah** memasukkan `SUPABASE_SERVICE_ROLE_KEY` ke kode client.

### 4. Machine Learning (`ml/`)

Prasyarat: Python 3.11+ (untuk pengembangan tahap berikutnya). Lihat [`ml/README.md`](ml/README.md).

## Dokumentasi Teknis

- [`docs/architecture.md`](docs/architecture.md) — Arsitektur sistem menyeluruh dan batas keamanan.
- [`docs/auth-and-rbac.md`](docs/auth-and-rbac.md) — Rancangan autentikasi (Supabase Auth + Google OAuth) dan hak akses 3 role.
- [`docs/database-design.md`](docs/database-design.md) — Rancangan skema PostgreSQL, RLS, dan strategi migrasi.
- [`docs/development-roadmap.md`](docs/development-roadmap.md) — Tahapan pengembangan proyek SAFAR.
