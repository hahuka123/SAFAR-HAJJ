import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/auth/user_role.dart';
import '../../../core/config/app_env.dart';

/// Exception thrown when an authentication action is attempted before
/// Supabase client credentials (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) are
/// configured via `--dart-define` or `--dart-define-from-file`.
class AuthNotConfiguredException implements Exception {
  const AuthNotConfiguredException();

  @override
  String toString() =>
      'Konfigurasi Supabase belum tersedia. Jalankan aplikasi dengan '
      'SUPABASE_URL dan SUPABASE_ANON_KEY melalui --dart-define.';
}

/// Minimal user profile representation mirrored from `public.profiles`.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.role,
    this.fullName,
    this.phone,
    this.avatarUrl,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      role: UserRole.fromKey(map['role'] as String?),
      fullName: map['full_name'] as String?,
      phone: map['phone'] as String?,
      avatarUrl: map['avatar_url'] as String?,
    );
  }

  final String id;
  final UserRole role;
  final String? fullName;
  final String? phone;
  final String? avatarUrl;
}

/// Service handling Supabase authentication and verified profile lookup.
///
/// Security:
/// - Never embeds credentials or service-role keys.
/// - Never fabricates sessions when Supabase is unconfigured.
/// - Role authorization is always read from backend (`public.profiles`)
///   and enforced by PostgreSQL RLS (`auth.uid()`).
class AuthService {
  const AuthService();

  static const String defaultOAuthRedirectUrl =
      'io.safar.mobile://login-callback/';

  bool get isConfigured => AppEnv.isSupabaseConfigured;

  Session? get currentSession =>
      isConfigured ? Supabase.instance.client.auth.currentSession : null;

  Stream<AuthState> get onAuthStateChange => isConfigured
      ? Supabase.instance.client.auth.onAuthStateChange
      : const Stream<AuthState>.empty();

  /// Signs in using email and password via Supabase Auth.
  Future<AuthResponse> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    _ensureConfigured();
    return Supabase.instance.client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Initiates Google OAuth sign-in via Supabase Auth.
  ///
  /// Requires Google provider & deep-link redirect URL (`defaultOAuthRedirectUrl`)
  /// to be configured in Supabase Dashboard as well as Android/iOS manifests.
  Future<bool> signInWithGoogle({String? redirectTo}) async {
    _ensureConfigured();
    return Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo ?? defaultOAuthRedirectUrl,
    );
  }

  /// Fetches the authenticated user's profile from `public.profiles`.
  /// Returns `null` if no active session or profile row is found yet.
  Future<UserProfile?> fetchCurrentProfile() async {
    _ensureConfigured();
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      return null;
    }

    final response = await Supabase.instance.client
        .from('profiles')
        .select('id, role, full_name, phone, avatar_url')
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) {
      return null;
    }
    return UserProfile.fromMap(response);
  }

  /// Signs out the current user from Supabase Auth.
  Future<void> signOut() async {
    _ensureConfigured();
    await Supabase.instance.client.auth.signOut();
  }

  void _ensureConfigured() {
    if (!isConfigured) {
      throw const AuthNotConfiguredException();
    }
  }
}
