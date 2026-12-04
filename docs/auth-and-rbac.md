# Rancangan Autentikasi & Hak Akses (RBAC)

Dokumen ini merancang model autentikasi dan pengendalian akses berbasis peran (*Role-Based Access Control*) untuk platform **SAFAR**. Implementasi penuh akan dikerjakan pada **Tahap Autentikasi**.

## 1. Mekanisme Autentikasi

- **Penyedia Identitas**: **Supabase Auth** (`auth.users`).
- **Metode Login yang Direncanakan**:
  1. **Google OAuth** (metode utama untuk kemudahan onboarding Jamaah maupun pengelola Travel pada web dan mobile).
  2. Email & Password (opsional sebagai fallback untuk akun operasional/admin atau travel).
- **Sinkronisasi Profil**:
  - Setiap user baru di `auth.users` akan memiliki tepat satu baris padanan pada `public.profiles` (`id` mereferensi `auth.users.id`).
  - Role default saat registrasi mandiri (termasuk via Google OAuth) adalah **`jamaah`**.
  - Peningkatan atau penetapan role ke `travel` atau `platform_admin` tidak boleh dilakukan secara sepihak oleh client; harus melalui alur verifikasi/persetujuan atau provisioning server-side.

## 2. Alur Google OAuth (Rencana Tahap Autentikasi)

### Web (`apps/web`)
1. User menekan tombol masuk dengan Google (`supabase.auth.signInWithOAuth({ provider: 'google' })`).
2. Supabase Auth mengarahkan user ke Google Consent Screen lalu kembali ke redirect URL web (`/auth/callback`).
3. Session JWT disimpan secara aman oleh SDK Supabase dan dibaca untuk memuat `public.profiles` beserta `role`.

### Mobile (`apps/mobile`)
1. Aplikasi Flutter memicu OAuth flow (Deep Link / Custom URI Scheme atau native Google Sign-In dengan `signInWithIdToken`).
2. Callback mengembalikan session ke aplikasi Flutter dan mengarahkan user sesuai `role` pada `public.profiles`.

## 3. Definisi Tiga Role Pengguna

| Role Key | Nama Peran | Deskripsi | Ruang Lingkup Akses Utama |
| --- | --- | --- | --- |
| `jamaah` | **Jamaah** | Calon jamaah pencari dan pemesan paket Haji Khusus / Umrah | Membaca direktori travel terverifikasi & paket aktif, menyimpan paket favorit, membuat pengajuan/pemesanan milik sendiri, memberi ulasan terverifikasi. |
| `travel` | **Travel** | Penyelenggara resmi (PPIU / PIHK) | Mengelola profil travel milik sendiri, mengunggah dokumen legalitas untuk verifikasi, membuat/mengedit paket & jadwal keberangkatan milik travelnya, melihat pengajuan masuk. |
| `platform_admin` | **Admin Platform** | Tim pengelola internal SAFAR | Meninjau & memverifikasi legalitas travel, moderasi paket/ulasan, mengelola master data platform, mengakses audit log. |

## 4. Matriks Hak Akses (Rancangan Awal)

| Resource / Aksi | Publik (Anon) | `jamaah` | `travel` | `platform_admin` |
| --- | --- | --- | --- | --- |
| Lihat daftar travel terverifikasi & paket aktif | Read | Read | Read | Read |
| Kelola profil pribadi (`profiles`) | - | Read/Update milik sendiri (tanpa ubah `role`) | Read/Update milik sendiri (tanpa ubah `role`) | Read/Manage sesuai kebijakan admin |
| Ajukan / kelola entitas Travel & dokumen legalitas | - | - | Create/Update milik sendiri | Read / Verify / Suspend |
| Kelola paket & jadwal travel | - | - | CRUD paket milik travel sendiri (setelah terverifikasi) | Moderate / Unpublish |
| Buat & pantau inquiry/booking | - | Create/Read milik sendiri | Read/Update status untuk paket miliknya | Read (audit/support) |
| Audit log & verifikasi platform | - | - | - | Read / Write |

## 5. Aturan Keamanan Kunci

- **Anti Privilege Escalation**: Policy `UPDATE` pada `public.profiles` tidak boleh mengizinkan pengguna biasa mengubah kolom `role` mereka sendiri.
- **Verifikasi Travel Wajib**: Akun dengan role `travel` hanya dapat menayangkan paket ke publik setelah status verifikasi legalitasnya disetujui oleh `platform_admin`.
- **Token Verification**: Semua otorisasi data di PostgreSQL bergantung pada JWT Supabase Auth (`auth.uid()`), bukan klaim dari parameter request client.
