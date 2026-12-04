# Roadmap Pengembangan SAFAR

Dokumen ini membagi pembangunan platform **SAFAR** ke dalam tahapan inkremental agar kualitas arsitektur, keamanan, dan pengalaman pengguna tetap terjaga.

## Fase 0 — Fondasi Proyek (Tahap Saat Ini)
- [x] Pembentukan struktur monorepo (`apps/web`, `apps/mobile`, `supabase/`, `ml/`, `docs/`).
- [x] Perlindungan konfigurasi sensitif melalui `.gitignore` dan `.env.example`.
- [x] Inisialisasi aplikasi web React + TypeScript + Vite beserta konfigurasi Vercel (`vercel.json`).
- [x] Inisialisasi kerangka aplikasi mobile Flutter.
- [x] Persiapan direktori Supabase (`migrations/`, `seed.sql`) dan workspace Python ML (`ml/`).
- [x] Penyusunan dokumentasi awal arsitektur, database, autentikasi/RBAC, dan roadmap.

## Fase 1 — Autentikasi, Profil, & RBAC
- Konfigurasi project Supabase (development & staging) dan aktivasi **Google OAuth**.
- Implementasi trigger pembuatan profil otomatis (`auth.users` -> `public.profiles`).
- Implementasi modul autentikasi & role guard di `apps/web` dan `apps/mobile` untuk 3 role (`jamaah`, `travel`, `platform_admin`).
- Pengujian kebijakan RLS awal pada `public.profiles`.

## Fase 2 — Direktori Travel & Verifikasi Legalitas
- Migrasi tabel `travel_agencies` dan `travel_verification_documents` beserta Supabase Storage bucket privat.
- Portal onboarding & pengajuan legalitas PPIU/PIHK untuk role `travel`.
- Dashboard verifikasi dan moderasi untuk role `platform_admin`.
- Halaman direktori publik travel terverifikasi pada web dan mobile.

## Fase 3 — Marketplace Paket Haji Khusus & Umrah
- Migrasi tabel `packages` dan `package_departures`.
- Manajemen katalog paket dan jadwal keberangkatan oleh `travel`.
- Pencarian, filter (kategori, harga, tanggal, embarkasi, hotel), dan perbandingan paket untuk `jamaah`.

## Fase 4 — Alur Pemesanan, Konsultasi, & Notifikasi
- Implementasi alur inquiry/booking jamaah dan manajemen status oleh travel.
- Sistem ulasan terverifikasi pasca-keberangkatan.
- Notifikasi status melalui email/push notification pada Flutter dan web.

## Fase 5 — Machine Learning (`ml/`) & Analitik
- Pengumpulan fitur anonim/agregat yang patuh privasi.
- Pengembangan sistem rekomendasi paket untuk jamaah dan deteksi anomali penawaran harga.
- Eksposur hasil inferensi melalui layanan API/batch yang aman ke backend.

## Fase 6 — Penguatan Kualitas & Rilis Produksi
- Audit keamanan menyeluruh (RLS, rate limiting, validasi Edge Functions).
- Pengujian end-to-end (web & mobile) dan optimasi performa.
- Rilis produksi Web (Vercel) serta distribusi Mobile (Play Store / App Store).
