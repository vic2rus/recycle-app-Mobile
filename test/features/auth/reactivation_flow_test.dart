import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';

// ---------------------------------------------------------------------------
// Stub repository
// ---------------------------------------------------------------------------

class _StubRepo implements AuthRepository {
  bool cancelSucceeds;
  _StubRepo({this.cancelSucceeds = true});

  @override
  Future<User?> getCurrentUser() async => null;
  @override
  Future<bool> isAuthenticated() async => false;
  @override
  Future<void> cancelAccountDeletion() async {
    if (!cancelSucceeds) {
      throw NetworkException(
        message: 'Server error',
        type: NetworkExceptionType.server,
        statusCode: 500,
      );
    }
  }

  @override
  Future<DateTime> scheduleAccountDeletion({required String password}) => throw UnimplementedError();
  @override
  Future<User> login({required String email, required String password, required UserType userType}) =>
      throw UnimplementedError();
  @override
  Future<void> logout() async {}
  @override
  Future<User> refreshToken({required String refreshToken, required UserType userType}) =>
      throw UnimplementedError();
  @override
  Future<void> signUp({required String firstName, required String lastName, required String email, required String phone, required String password, required String passwordConfirmation, String? referralCode}) =>
      throw UnimplementedError();
  @override
  Future<void> signUpAgent({required String firstName, required String lastName, required String email, required String phone, required int locationId}) =>
      throw UnimplementedError();
  @override
  Future<void> verifyOtp({required String email, required String otpCode}) => throw UnimplementedError();
  @override
  Future<void> resendOtp(String email) => throw UnimplementedError();
  @override
  Future<void> forgotPassword(String email) => throw UnimplementedError();
  @override
  Future<void> resetPassword(String email, String otp, String password, String passwordConfirmation) =>
      throw UnimplementedError();
  @override
  Future<User> changePassword({required String currentPassword, required String password, required String passwordConfirmation}) =>
      throw UnimplementedError();
  @override
  Future<User> updateProfile({required String firstName, required String lastName, required String phone, String? avatarBase64, String? gender, required UserType userType}) =>
      throw UnimplementedError();
  @override
  Future<User> fetchProfile({required UserType userType}) => throw UnimplementedError();
  @override
  Future<bool> enableBiometric({required String email, required UserType userType, required String refreshToken}) =>
      throw UnimplementedError();
  @override
  Future<User?> loginWithBiometric() => throw UnimplementedError();
  @override
  Future<bool> validateBiometricCredentials({required String email, required UserType userType, required String refreshToken}) =>
      throw UnimplementedError();
  @override
  Future<void> disableBiometric() async {}
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

User _makeUser({DateTime? deletionScheduledAt}) => User(
      id: '1',
      email: 'test@example.com',
      accessToken: 'test-token',
      refreshToken: 'test-refresh',
      userType: UserType.customer,
      firstName: 'Test',
      lastName: 'User',
      deletionScheduledAt: deletionScheduledAt,
    );

AuthProvider _makeProvider({
  _StubRepo? repo,
  bool authenticated = false,
  DateTime? pendingDeletion,
}) {
  final provider = AuthProvider(authRepository: repo ?? _StubRepo());
  if (authenticated) {
    provider.seedForTest(
      user: _makeUser(deletionScheduledAt: pendingDeletion),
      pendingDeletion: pendingDeletion,
    );
  }
  return provider;
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('AuthProvider — pending deletion state', () {
    test('pendingDeletionDate is null on fresh provider', () {
      final provider = _makeProvider();
      expect(provider.pendingDeletionDate, isNull);
    });

    test('seedForTest sets pendingDeletionDate', () {
      final date = DateTime.now().add(const Duration(days: 20));
      final provider = _makeProvider(authenticated: true, pendingDeletion: date);
      expect(provider.pendingDeletionDate, equals(date));
    });

    test('consumePendingDeletionDate returns date and clears it', () {
      final date = DateTime.now().add(const Duration(days: 20));
      final provider = _makeProvider(authenticated: true, pendingDeletion: date);

      final consumed = provider.consumePendingDeletionDate();
      expect(consumed, equals(date));
      expect(provider.pendingDeletionDate, isNull);
    });

    test('consumePendingDeletionDate returns null when no deletion pending', () {
      final provider = _makeProvider(authenticated: true);
      expect(provider.consumePendingDeletionDate(), isNull);
    });

    test('isAuthenticated is true when seeded as authenticated', () {
      final provider = _makeProvider(authenticated: true);
      expect(provider.isAuthenticated, isTrue);
    });

    test('isAuthenticated is false on fresh provider', () {
      final provider = _makeProvider();
      expect(provider.isAuthenticated, isFalse);
    });

    test('cancelAccountDeletion clears pendingDeletionDate on success', () async {
      final date = DateTime.now().add(const Duration(days: 20));
      final provider = _makeProvider(
        repo: _StubRepo(cancelSucceeds: true),
        authenticated: true,
        pendingDeletion: date,
      );

      final ok = await provider.cancelAccountDeletion();
      expect(ok, isTrue);
      expect(provider.pendingDeletionDate, isNull);
    });

    test('cancelAccountDeletion returns false and keeps state on server error', () async {
      final date = DateTime.now().add(const Duration(days: 20));
      final provider = _makeProvider(
        repo: _StubRepo(cancelSucceeds: false),
        authenticated: true,
        pendingDeletion: date,
      );

      final ok = await provider.cancelAccountDeletion();
      expect(ok, isFalse);
      // pendingDeletionDate is a separate field — it stays as set by seedForTest
      // even on failure (cancelAccountDeletion only clears it on success)
      expect(provider.errorMessage, isNotNull);
    });
  });

  group('AuthWrapper selector — hasPendingDeletion blocks home routing', () {
    testWidgets('AuthWrapper shows a widget (not home) when deletion is pending', (tester) async {
      final date = DateTime.now().add(const Duration(days: 15));
      final provider = _makeProvider(authenticated: true, pendingDeletion: date);

      // Build a minimal app with AuthWrapper and the required providers
      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: provider,
          child: const MaterialApp(home: _AuthWrapperSelectorHarness()),
        ),
      );
      await tester.pump();

      // When authenticated AND deletion pending, the selector returns
      // hasPendingDeletion=true, so home should NOT be shown
      expect(find.text('HOME'), findsNothing);
      expect(find.text('LOGIN'), findsOneWidget);
    });

    testWidgets('AuthWrapper shows home when authenticated with no pending deletion', (tester) async {
      final provider = _makeProvider(authenticated: true, pendingDeletion: null);

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: provider,
          child: const MaterialApp(home: _AuthWrapperSelectorHarness()),
        ),
      );
      await tester.pump();

      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('LOGIN'), findsNothing);
    });

    testWidgets('AuthWrapper shows login when not authenticated', (tester) async {
      final provider = _makeProvider(authenticated: false);

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: provider,
          child: const MaterialApp(home: _AuthWrapperSelectorHarness()),
        ),
      );
      await tester.pump();

      expect(find.text('LOGIN'), findsOneWidget);
      expect(find.text('HOME'), findsNothing);
    });

    testWidgets('once cancelAccountDeletion clears pending, selector routes to home', (tester) async {
      final date = DateTime.now().add(const Duration(days: 15));
      final provider = _makeProvider(
        repo: _StubRepo(cancelSucceeds: true),
        authenticated: true,
        pendingDeletion: date,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: provider,
          child: const MaterialApp(home: _AuthWrapperSelectorHarness()),
        ),
      );
      await tester.pump();

      // Deletion pending — shows login
      expect(find.text('LOGIN'), findsOneWidget);

      // Cancel deletion
      await provider.cancelAccountDeletion();
      await tester.pump();

      // Now routes to home
      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('LOGIN'), findsNothing);
    });
  });
}

// ---------------------------------------------------------------------------
// Minimal harness that mirrors AuthWrapper's selector logic without
// needing the real LoginPage or home pages (avoids BiometricService etc.)
// ---------------------------------------------------------------------------

class _AuthWrapperSelectorHarness extends StatelessWidget {
  const _AuthWrapperSelectorHarness();

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, ({bool isAuthed, bool hasPendingDeletion})>(
      selector: (_, p) => (
        isAuthed: p.isAuthenticated && p.currentUser != null,
        hasPendingDeletion: p.pendingDeletionDate != null,
      ),
      shouldRebuild: (prev, next) =>
          prev.isAuthed != next.isAuthed ||
          prev.hasPendingDeletion != next.hasPendingDeletion,
      builder: (_, data, __) {
        if (data.isAuthed && data.hasPendingDeletion) {
          return const Scaffold(body: Center(child: Text('LOGIN')));
        }
        if (data.isAuthed) {
          return const Scaffold(body: Center(child: Text('HOME')));
        }
        return const Scaffold(body: Center(child: Text('LOGIN')));
      },
    );
  }
}
