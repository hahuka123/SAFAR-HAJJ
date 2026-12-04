import 'package:material_ui/material_ui.dart';

import '../core/auth/user_role.dart';
import '../core/config/app_env.dart';

/// Root widget for the SAFAR mobile foundation.
class SafarApp extends StatelessWidget {
  const SafarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAFAR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF145338)),
        useMaterial3: true,
      ),
      home: const _FoundationHomePage(),
    );
  }
}

class _FoundationHomePage extends StatelessWidget {
  const _FoundationHomePage();

  @override
  Widget build(BuildContext context) {
    final supabaseReady = AppEnv.isSupabaseConfigured;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAFAR Mobile Foundation'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'SAFAR — Haji Khusus & Umrah (${AppEnv.appEnv})',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            supabaseReady
                ? 'Supabase client configured (anon key).'
                : 'Supabase client not configured yet. Supply SUPABASE_URL and SUPABASE_ANON_KEY via --dart-define.',
          ),
          const SizedBox(height: 20),
          Text(
            'Rancangan Role Pengguna',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final role in UserRole.values)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text('${role.label} (${role.key})'),
                subtitle: Text(role.description),
              ),
            ),
        ],
      ),
    );
  }
}
