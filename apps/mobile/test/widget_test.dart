import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safar_mobile/app/safar_app.dart';
import 'package:safar_mobile/core/auth/user_role.dart';
import 'package:safar_mobile/features/auth/data/auth_service.dart';
import 'package:safar_mobile/features/auth/presentation/auth_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _StubAuthService extends AuthService {
  _StubAuthService(this._handler);

  final Future<UserProfile?> Function() _handler;
  int fetchCalls = 0;

  @override
  bool get isConfigured => true;

  @override
  Future<UserProfile?> fetchCurrentProfile() {
    fetchCalls += 1;
    return _handler();
  }

  @override
  Future<void> signOut() async {}
}

Session _fakeSession(String userId, String email) {
  return Session(
    accessToken: 'test-token',
    tokenType: 'bearer',
    user: User(
      id: userId,
      appMetadata: const <String, dynamic>{},
      userMetadata: const <String, dynamic>{},
      aud: 'authenticated',
      createdAt: '2026-12-04T00:00:00Z',
      email: email,
    ),
  );
}

void main() {
  testWidgets('Login page renders primary Google and Email login controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SafarApp());

    expect(find.text('SAFAR'), findsOneWidget);
    expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Lihat Status Fondasi & Role'), findsOneWidget);
  });

  testWidgets('Foundation screen remains accessible from login page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SafarApp());

    final infoButton = find.text('Lihat Status Fondasi & Role');
    await tester.ensureVisible(infoButton);
    await tester.tap(infoButton);
    await tester.pumpAndSettle();

    expect(find.text('SAFAR Mobile Foundation'), findsOneWidget);
    expect(find.text('Rancangan Role Pengguna'), findsOneWidget);
  });

  testWidgets('Email form validates empty input without faking login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SafarApp());

    final submitButton = find.widgetWithText(FilledButton, 'Masuk');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets(
    'AuthenticatedSessionView shows error state and retries without faking Jamaah role',
    (WidgetTester tester) async {
      var shouldFail = true;
      final stubAuth = _StubAuthService(() async {
        if (shouldFail) {
          throw Exception('Network error');
        }
        return const UserProfile(
          id: 'user-1',
          role: UserRole.travel,
          fullName: 'Biro Amanah',
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: AuthenticatedSessionView(
            session: _fakeSession('user-1', 'travel@example.com'),
            authService: stubAuth,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gagal Memuat Profil'), findsOneWidget);
      expect(find.textContaining('Role Backend:'), findsNothing);
      expect(stubAuth.fetchCalls, 1);

      shouldFail = false;
      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(stubAuth.fetchCalls, 2);
      expect(find.text('Role Backend: Travel (PPIU / PIHK)'), findsOneWidget);
    },
  );

  testWidgets(
    'AuthenticatedSessionView shows missing profile state when profile is null',
    (WidgetTester tester) async {
      final stubAuth = _StubAuthService(() async => null);

      await tester.pumpWidget(
        MaterialApp(
          home: AuthenticatedSessionView(
            session: _fakeSession('user-2', 'new@example.com'),
            authService: stubAuth,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Profil Belum Tersedia'), findsOneWidget);
      expect(find.textContaining('Role Backend:'), findsNothing);
      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
    },
  );
}
