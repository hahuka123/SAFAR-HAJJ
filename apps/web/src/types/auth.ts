/**
 * Core user roles planned for the SAFAR platform.
 * Authentication and authorization enforcement will be wired in the auth phase.
 */
export type UserRole = 'jamaah' | 'travel' | 'platform_admin';

export interface RoleSummary {
  role: UserRole;
  label: string;
  description: string;
}

export const PLANNED_ROLES: readonly RoleSummary[] = [
  {
    role: 'jamaah',
    label: 'Jamaah',
    description: 'Calon jamaah yang mencari, membandingkan, dan memesan paket Haji Khusus atau Umrah.',
  },
  {
    role: 'travel',
    label: 'Travel (PPIU / PIHK)',
    description: 'Penyelenggara perjalanan ibadah resmi yang mengelola profil, legalitas, dan katalog paket.',
  },
  {
    role: 'platform_admin',
    label: 'Admin Platform',
    description: 'Tim operasional SAFAR yang memverifikasi penyelenggara, memoderasi konten, dan mengaudit sistem.',
  },
] as const;
