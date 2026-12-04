import { env, isSupabaseConfigured } from '../config/env';
import { PLANNED_ROLES } from '../types/auth';

/**
 * Initial foundation shell for SAFAR Web.
 * Business features and authenticated workflows will be added in subsequent phases.
 */
export function App() {
  const supabaseReady = isSupabaseConfigured();

  return (
    <main className="foundation-shell">
      <section className="foundation-card">
        <p className="foundation-badge">SAFAR Foundation • {env.appEnv}</p>
        <h1>SAFAR — Direktori &amp; Marketplace Haji Khusus serta Umrah</h1>
        <p className="foundation-subtitle">
          Pondasi aplikasi web React + Vite telah siap. Modul autentikasi (Supabase Auth &amp; Google
          OAuth) serta fitur bisnis akan dibangun pada tahap berikutnya.
        </p>

        <div className="status-box">
          <strong>Status Konfigurasi Supabase Client:</strong>{' '}
          <span>
            {supabaseReady
              ? 'Environment variables terdeteksi (anon key)'
              : 'Belum dikonfigurasi (salin .env.example ke .env.local)'}
          </span>
        </div>

        <h2>Rancangan Role Pengguna</h2>
        <ul className="role-list">
          {PLANNED_ROLES.map((item) => (
            <li key={item.role} className="role-item">
              <strong>{item.label}</strong> <code>({item.role})</code>
              <p>{item.description}</p>
            </li>
          ))}
        </ul>
      </section>
    </main>
  );
}
