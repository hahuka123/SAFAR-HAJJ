import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/auth_service.dart';

/// Responsive, modern Login page for SAFAR Mobile.
///
/// Supports Google OAuth (primary) and Email/Password (fallback) via
/// [AuthService] when Supabase is configured. Never fabricates sessions and
/// never allows client-side role selection or privilege escalation.
class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.authService = const AuthService(),
    this.onOpenFoundationInfo,
  });

  final AuthService authService;
  final VoidCallback? onOpenFoundationInfo;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmittingEmail = false;
  bool _isSubmittingGoogle = false;
  String? _errorMessage;

  bool get _isBusy => _isSubmittingEmail || _isSubmittingGoogle;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleEmailLogin() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSubmittingEmail = true);
    try {
      await widget.authService.signInWithEmailPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
    } on AuthNotConfiguredException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = _mapAuthError(e.message));
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Terjadi kesalahan saat masuk. Silakan coba beberapa saat lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmittingEmail = false);
      }
    }
  }

  Future<void> _handleGoogleLogin() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
      _isSubmittingGoogle = true;
    });

    try {
      final launched = await widget.authService.signInWithGoogle();
      if (!launched && mounted) {
        setState(
          () => _errorMessage =
              'Gagal membuka halaman login Google. Periksa konfigurasi OAuth dan deep link.',
        );
      }
    } on AuthNotConfiguredException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = _mapAuthError(e.message));
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorMessage =
              'Gagal memulai autentikasi Google. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmittingGoogle = false);
      }
    }
  }

  String _mapAuthError(String rawMessage) {
    final normalized = rawMessage.toLowerCase();
    if (normalized.contains('invalid login credentials')) {
      return 'Email atau kata sandi tidak sesuai.';
    }
    if (normalized.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Periksa kotak masuk Anda.';
    }
    if (normalized.contains('network')) {
      return 'Koneksi jaringan bermasalah. Periksa internet Anda.';
    }
    return rawMessage;
  }

  String? _validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Masukkan format email yang valid.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    if (password.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isConfigured = widget.authService.isConfigured;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 600;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BrandHeader(colorScheme: colorScheme, theme: theme),
                      const SizedBox(height: 24),
                      if (!isConfigured) ...[
                        _StatusBanner(
                          icon: Icons.info_outline_rounded,
                          backgroundColor: colorScheme.secondaryContainer,
                          foregroundColor: colorScheme.onSecondaryContainer,
                          message:
                              'Mode Fondasi: Supabase belum dikonfigurasi. '
                              'Sertakan SUPABASE_URL dan SUPABASE_ANON_KEY '
                              'melalui --dart-define untuk mengaktifkan autentikasi.',
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (_errorMessage != null) ...[
                        _StatusBanner(
                          icon: Icons.error_outline_rounded,
                          backgroundColor: colorScheme.errorContainer,
                          foregroundColor: colorScheme.onErrorContainer,
                          message: _errorMessage!,
                          onDismiss: () => setState(() => _errorMessage = null),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Card(
                        elevation: isWide ? 2 : 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: colorScheme.outlineVariant.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Masuk ke Akun Anda',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Akses direktori travel PPIU/PIHK terverifikasi '
                                'dan kelola perjalanan ibadah Anda.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _GoogleSignInButton(
                                isLoading: _isSubmittingGoogle,
                                onPressed: _isBusy ? null : _handleGoogleLogin,
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  const Expanded(child: Divider()),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'atau masuk dengan email',
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  const Expanded(child: Divider()),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    TextFormField(
                                      controller: _emailController,
                                      enabled: !_isBusy,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                      ],
                                      validator: _validateEmail,
                                      decoration: const InputDecoration(
                                        labelText: 'Email',
                                        hintText: 'nama@contoh.com',
                                        prefixIcon: Icon(Icons.email_outlined),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      controller: _passwordController,
                                      enabled: !_isBusy,
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      validator: _validatePassword,
                                      onFieldSubmitted: (_) =>
                                          _handleEmailLogin(),
                                      decoration: InputDecoration(
                                        labelText: 'Kata Sandi',
                                        prefixIcon: const Icon(
                                          Icons.lock_outline_rounded,
                                        ),
                                        suffixIcon: IconButton(
                                          tooltip: _obscurePassword
                                              ? 'Tampilkan kata sandi'
                                              : 'Sembunyikan kata sandi',
                                          onPressed: () {
                                            setState(() {
                                              _obscurePassword =
                                                  !_obscurePassword;
                                            });
                                          },
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_outlined
                                                : Icons.visibility_off_outlined,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    FilledButton(
                                      onPressed: _isBusy
                                          ? null
                                          : _handleEmailLogin,
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size.fromHeight(50),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                      child: _isSubmittingEmail
                                          ? SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.2,
                                                color: colorScheme.onPrimary,
                                              ),
                                            )
                                          : const Text(
                                              'Masuk',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SecurityRoleNotice(colorScheme: colorScheme, theme: theme),
                      if (widget.onOpenFoundationInfo != null) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: widget.onOpenFoundationInfo,
                          icon: const Icon(Icons.layers_outlined, size: 18),
                          label: const Text('Lihat Status Fondasi & Role'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.colorScheme, required this.theme});

  final ColorScheme colorScheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                colorScheme.primary,
                colorScheme.primary.withValues(alpha: 0.82),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            Icons.mosque_rounded,
            size: 34,
            color: colorScheme.onPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'SAFAR',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Haji Khusus & Umrah Terpercaya',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
        backgroundColor: colorScheme.surface,
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    'G',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Masuk dengan Google',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.message,
    this.onDismiss,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final String message;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: foregroundColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: foregroundColor,
                height: 1.4,
              ),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              onPressed: onDismiss,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              icon: Icon(Icons.close, size: 18, color: foregroundColor),
            ),
        ],
      ),
    );
  }
}

class _SecurityRoleNotice extends StatelessWidget {
  const _SecurityRoleNotice({
    required this.colorScheme,
    required this.theme,
  });

  final ColorScheme colorScheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Hak akses akun (Jamaah, Travel, atau Admin Platform) '
              'ditetapkan dan diverifikasi oleh backend setelah autentikasi berhasil.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
