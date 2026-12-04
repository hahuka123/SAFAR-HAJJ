# SAFAR Supabase Workspace (`supabase/`)

Direktori ini menyimpan konfigurasi lokal, file migrasi PostgreSQL, dan data seed pengembangan untuk backend SAFAR.

## Aturan Keamanan & Operasional

1. **Satu Project Bersama**: `apps/web` dan `apps/mobile` terhubung ke project Supabase dan database PostgreSQL yang sama.
2. **Jangan Jalankan Migrasi ke Remote pada Tahap Fondasi**: Semua SQL di `migrations/` hanya merupakan fondasi lokal dan belum diterapkan ke database remote.
3. **Kunci Rahasia**: Jangan pernah meletakkan `SUPABASE_SERVICE_ROLE_KEY` di `apps/web` atau `apps/mobile`. Client hanya boleh menggunakan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dengan proteksi Row Level Security (RLS).
