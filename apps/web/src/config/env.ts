/**
 * Typed environment configuration for the SAFAR web client.
 * Only public Vite variables (VITE_*) are exposed to the browser bundle.
 */
export const env = {
  supabaseUrl: import.meta.env.VITE_SUPABASE_URL ?? '',
  supabaseAnonKey: import.meta.env.VITE_SUPABASE_ANON_KEY ?? '',
  appEnv: import.meta.env.VITE_APP_ENV ?? 'development',
} as const;

export function isSupabaseConfigured(): boolean {
  return Boolean(
    env.supabaseUrl &&
      env.supabaseAnonKey &&
      !env.supabaseUrl.includes('your-project-ref') &&
      !env.supabaseAnonKey.includes('your-public-anon-key'),
  );
}
