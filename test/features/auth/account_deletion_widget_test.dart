import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:recycler_app_mobile/features/customer/profile/pages/change_password_page.dart';

// ---------------------------------------------------------------------------
// Stub AuthRepository for widget tests
// ---------------------------------------------------------------------------

class _StubRepo implements AuthRepository {
  /// Set to a DateTime to simulate successful scheduling.
  DateTime? scheduledDate;

  /// Set to a message string to simulate a failure.
  String? failureMessage;

  @override
  Future<DateTime> scheduleAccountDeletion({required String password}) async {
    if (failureMessage != null) {
      throw NetworkException(
        message: failureMessage!,
        type: NetworkExceptionType.server,
        statusCode: 422,
      );
    }
    return scheduledDate ?? DateTime.now().add(const Duration(days: 30));
  }

  @override
  Future<void> cancelAccountDeletion() async {}

  // Minimal stubs for unused interface methods
  @override
  Future<User> login({required String email, required String password, required UserType userType}) =>
      throw UnimplementedError();
  @override
  Future<void> logout() async {}
  @override
  Future<User?> getCurrentUser() async => null;
  @override
  Future<User> refreshToken({required String refreshToken, required UserType userType}) =>
      throw UnimplementedError();
  @override
  Future<bool> isAuthenticated() async => true;
  @override
  Future<void> signUp({required String firstName, required String lastName, required String email, required String phone, required String password, required String passwordConfirmation, String? referralCode}) =>
      throw UnimplementedError();
  @override
  Future<void> signUpAgent({required String firstName, required String lastName, required String email, required String phone, required int locationId}) =>
      throw UnimplementedError();
  @override
  Future<void> verifyOtp({required String email, required String otpCode}) =>
      throw UnimplementedError();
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
// Test helpers
// ---------------------------------------------------------------------------

Widget _buildTestApp(_StubRepo repo) {
  return MaterialApp(
    home: ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(authRepository: repo),
      child: const ChangePasswordPage(),
    ),
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

/// Scrolls the Delete Account tile into view and taps it to open the sheet.
Future<void> _openDeleteSheet(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Delete Account'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Delete Account'), warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  group('ChangePasswordPage — delete account UI', () {
    testWidgets('Delete Account tile is visible on the Security screen', (tester) async {
      await tester.pumpWidget(_buildTestApp(_StubRepo()));
      await tester.pump();

      // Tile may be off-screen; ensure it exists in the tree
      expect(find.text('Delete Account'), findsOneWidget);
    });

    testWidgets('tapping Delete Account opens the bottom sheet', (tester) async {
      await tester.pumpWidget(_buildTestApp(_StubRepo()));
      await tester.pump();

      await _openDeleteSheet(tester);

      // Sheet title
      expect(find.text('Delete Account'), findsWidgets);
      // Informational copy — inside RichText, check via predicate
      expect(
        find.byWidgetPredicate((w) =>
            w is RichText && w.text.toPlainText().contains('30 days')),
        findsOneWidget,
      );
      // Password field
      expect(find.text('Confirm your password'), findsOneWidget);
      // Cancel button
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('tapping Cancel closes the bottom sheet', (tester) async {
      await tester.pumpWidget(_buildTestApp(_StubRepo()));
      await tester.pump();

      await _openDeleteSheet(tester);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Sheet should be gone — password sheet label is no longer visible
      expect(find.text('Confirm your password'), findsNothing);
    });

    testWidgets('submitting with empty password shows inline error', (tester) async {
      await tester.pumpWidget(_buildTestApp(_StubRepo()));
      await tester.pump();

      await _openDeleteSheet(tester);

      // Tap confirm without entering a password
      final deleteButtons = find.widgetWithText(ElevatedButton, 'Delete Account');
      await tester.tap(deleteButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('Please enter your password.'), findsOneWidget);
    });

    testWidgets('wrong password shows error returned by AuthProvider', (tester) async {
      final repo = _StubRepo()..failureMessage = 'Incorrect password.';
      await tester.pumpWidget(_buildTestApp(repo));
      await tester.pump();

      await _openDeleteSheet(tester);

      // Enter a password
      await tester.enterText(
        find.byType(TextField).last,
        'WrongPassword',
      );

      final deleteButtons = find.widgetWithText(ElevatedButton, 'Delete Account');
      await tester.tap(deleteButtons.first);
      await tester.pumpAndSettle();

      expect(find.text('Incorrect password.'), findsOneWidget);
      // Sheet must stay open on error
      expect(find.text('Confirm your password'), findsOneWidget);
    });

    testWidgets('sheet body contains scheduled date copy', (tester) async {
      await tester.pumpWidget(_buildTestApp(_StubRepo()));
      await tester.pump();

      await _openDeleteSheet(tester);

      // The body text is in a RichText widget — search by widget predicate.
      final richTextFinder = find.byWidgetPredicate((widget) {
        if (widget is RichText) {
          final plain = widget.text.toPlainText();
          return plain.contains('permanently deleted') &&
              plain.contains('logged out immediately');
        }
        return false;
      });
      expect(richTextFinder, findsOneWidget);
    });
  });
}
