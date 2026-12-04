import 'package:material_ui/material_ui.dart';

import '../core/auth/user_role.dart';
import '../core/config/app_env.dart';
import '../features/auth/presentation/auth_gate.dart';

/// Root widget for the SAFAR mobile application.
class SafarApp extends StatelessWidget {
  const SafarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(seedColor: const Color(0xFF145338));

    return MaterialApp(
      title: 'SAFAR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colorScheme.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colorScheme.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
          ),
        ),
      ),
      home: Builder(
        builder: (navigatorContext) {
          return AuthGate(
            onOpenFoundationInfo: () {
              Navigator.of(navigatorContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FoundationHomePage(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Foundation status and planned role reference screen.
class FoundationHomePage extends StatelessWidget {
  const FoundationHomePage({super.key});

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
