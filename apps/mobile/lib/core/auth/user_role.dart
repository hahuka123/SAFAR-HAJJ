/// Planned user roles in the SAFAR platform.
/// Mirrors `public.user_role` in PostgreSQL / Supabase.
enum UserRole {
  jamaah(
    key: 'jamaah',
    label: 'Jamaah',
    description: 'Calon jamaah yang mencari dan memesan paket Haji Khusus atau Umrah.',
  ),
  travel(
    key: 'travel',
    label: 'Travel (PPIU / PIHK)',
    description: 'Penyelenggara perjalanan ibadah resmi yang mengelola profil dan paket.',
  ),
  platformAdmin(
    key: 'platform_admin',
    label: 'Admin Platform',
    description: 'Tim operasional SAFAR untuk verifikasi travel, moderasi, dan audit.',
  );

  const UserRole({
    required this.key,
    required this.label,
    required this.description,
  });

  final String key;
  final String label;
  final String description;

  /// Resolves a backend role string from `public.profiles.role`.
  /// Defaults to [UserRole.jamaah] if null or unrecognized; never elevates
  /// privileges on the client.
  static UserRole fromKey(String? key) {
    for (final role in UserRole.values) {
      if (role.key == key) {
        return role;
      }
    }
    return UserRole.jamaah;
  }
}
