import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_service.dart';
import 'login_page.dart';

/// Auth-aware entry gate for SAFAR Mobile.
///
/// - When Supabase is not configured, renders [LoginPage] directly without
///   attempting to read [Supabase.instance].
/// - When Supabase is configured, listens to auth state changes and loads the
///   user's verified role from `public.profiles`.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    this.authService = const AuthService(),
    this.onOpenFoundationInfo,
  });

  final AuthService authService;
  final VoidCallback? onOpenFoundationInfo;

  @override
  Widget build(BuildContext context) {
    if (!authService.isConfigured) {
      return LoginPage(
        authService: authService,
        onOpenFoundationInfo: onOpenFoundationInfo,
      );
    }

    return StreamBuilder<AuthState>(
      stream: authService.onAuthStateChange,
      initialData: AuthState(
        AuthChangeEvent.initialSession,
        authService.currentSession,
      ),
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? authService.currentSession;
        if (session == null) {
          return LoginPage(
            authService: authService,
            onOpenFoundationInfo: onOpenFoundationInfo,
          );
        }

        return AuthenticatedSessionView(
          key: ValueKey<String>(session.user.id),
          session: session,
          authService: authService,
        );
      },
    );
  }
}

/// Displays the authenticated session state after verifying the user's backend
/// profile from `public.profiles`.
class AuthenticatedSessionView extends StatefulWidget {
  const AuthenticatedSessionView({
    super.key,
    required this.session,
    required this.authService,
  });

  final Session session;
  final AuthService authService;

  @override
  State<AuthenticatedSessionView> createState() =>
      _AuthenticatedSessionViewState();
}

class _AuthenticatedSessionViewState extends State<AuthenticatedSessionView> {
  late Future<UserProfile?> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = widget.authService.fetchCurrentProfile();
  }

  @override
  void didUpdateWidget(covariant AuthenticatedSessionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.user.id != widget.session.user.id) {
      _profileFuture = widget.authService.fetchCurrentProfile();
    }
  }

  void _retryFetchProfile() {
    setState(() {
      _profileFuture = widget.authService.fetchCurrentProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final userIdentity = widget.session.user.email ?? widget.session.user.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAFAR'),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: () => widget.authService.signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: FutureBuilder<UserProfile?>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _SessionMessageCard(
              icon: Icons.error_outline_rounded,
              iconColor: colorScheme.error,
              title: 'Gagal Memuat Profil',
              identity: userIdentity,
              message:
                  'Akun Anda terautentikasi, namun profil dan hak akses dari '
                  'backend gagal dimuat. Periksa koneksi atau kebijakan akses '
                  'lalu coba lagi.',
              onRetry: _retryFetchProfile,
              onSignOut: () => widget.authService.signOut(),
            );
          }

          final profile = snapshot.data;
          if (profile == null) {
            return _SessionMessageCard(
              icon: Icons.hourglass_empty_rounded,
              iconColor: colorScheme.secondary,
              title: 'Profil Belum Tersedia',
              identity: userIdentity,
              message:
                  'Akun Anda sudah masuk, tetapi data profil backend belum '
                  'ditemukan. Hak akses belum dapat diverifikasi sampai profil '
                  'selesai dibuat.',
              onRetry: _retryFetchProfile,
              onSignOut: () => widget.authService.signOut(),
            );
          }

          final role = profile.role;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Sesi Aktif',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (profile.fullName != null &&
                            profile.fullName!.trim().isNotEmpty) ...[
                          Text(
                            profile.fullName!,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          userIdentity,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Chip(
                          avatar: Icon(
                            Icons.verified_user_outlined,
                            size: 18,
                            color: colorScheme.primary,
                          ),
                          label: Text('Role Backend: ${role.label}'),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          role.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed: () => widget.authService.signOut(),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Keluar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SessionMessageCard extends StatelessWidget {
  const _SessionMessageCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.identity,
    required this.message,
    required this.onRetry,
    required this.onSignOut,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String identity;
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: iconColor, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    identity,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Coba Lagi'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: onSignOut,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Keluar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
