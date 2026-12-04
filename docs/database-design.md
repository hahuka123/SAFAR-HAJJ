# Rancangan Database PostgreSQL (Supabase)

Dokumen ini menjadi cetak biru awal struktur database **SAFAR** di PostgreSQL (Supabase). Pada tahap fondasi, hanya enum `public.user_role` dan kerangka tabel `public.profiles` yang disiapkan sebagai draft migrasi lokal di `supabase/migrations/20261204000001_init_foundation.sql`.

## 1. Prinsip Desain Database

1. **Single Shared Database**: Web dan Mobile mengakses skema PostgreSQL yang sama melalui API Supabase.
2. **Row Level Security (RLS) by Default**: Setiap tabel pada skema `public` wajib mengaktifkan RLS.
3. **Referential Integrity**: Identitas pengguna terikat langsung ke `auth.users(id)` dengan `ON DELETE CASCADE` atau strategi soft-delete pada entitas bisnis yang membutuhkan jejak audit.
4. **Auditability**: Setiap entitas utama memiliki `created_at` dan `updated_at` (`timestamptz`).

## 2. Fondasi Saat Ini (Draft Migrasi Awal)

- **`public.user_role`** (enum): `'jamaah'`, `'travel'`, `'platform_admin'`.
- **`public.profiles`**:
  - `id` (`uuid`, PK, FK -> `auth.users.id`)
  - `role` (`public.user_role`, default `'jamaah'`)
  - `full_name` (`text`)
  - `phone` (`text`)
  - `avatar_url` (`text`)
  - `created_at`, `updated_at` (`timestamptz`)

## 3. Rancangan Tabel Domain (Tahap Berikutnya)

Tabel-tabel berikut akan ditambahkan secara bertahap setelah fase autentikasi selesai:

1. **`public.travel_agencies`**
   - Menyimpan profil penyelenggara travel (nama brand, badan hukum PT, nomor izin PPIU/PIHK Kemenag, status verifikasi, kota asal, kontak resmi).
   - Terkait dengan pemilik akun (`owner_id` -> `public.profiles.id`).
2. **`public.travel_verification_documents`**
   - Menyimpan referensi path Supabase Storage untuk dokumen legalitas (SK PPIU, SK PIHK, akta/NIB) beserta status review dan catatan `platform_admin`.
3. **`public.packages`**
   - Katalog paket perjalanan (`umrah`, `haji_khusus`) milik `travel_agencies`: judul, deskripsi, durasi hari, maskapai, tier hotel Makkah/Madinah, harga dasar, mata uang, status publikasi.
4. **`public.package_departures`**
   - Jadwal keberangkatan spesifik dari sebuah paket: tanggal berangkat, kota embarkasi, kuota total, sisa kuota, harga per tipe kamar (`quad`, `triple`, `double`).
5. **`public.bookings` / `public.inquiries`**
   - Pencatatan minat atau pemesanan oleh `jamaah` terhadap jadwal paket tertentu, beserta status alur transaksi.
6. **`public.reviews`**
   - Ulasan jamaah terhadap travel atau paket setelah keberangkatan terverifikasi.
7. **`public.audit_logs`**
   - Jejak aktivitas administratif (persetujuan/penolakan travel, moderasi paket, perubahan status sensitif).

## 4. Strategi Migrasi

- Seluruh perubahan skema wajib ditulis sebagai file migrasi SQL berurutan di `supabase/migrations/`.
- **Dilarang** mengubah skema database remote secara langsung tanpa melalui review migrasi.
- Data contoh untuk pengujian lokal disiapkan pada `supabase/seed.sql` tanpa menggunakan data produksi atau data pribadi asli.
