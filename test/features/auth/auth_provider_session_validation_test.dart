import 'package:flutter_test/flutter_test.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SessionValidationRepo implements AuthRepository {
  _SessionValidationRepo({
    required this.isAuthenticatedValue,
    required this.cachedUser,
    this.fetchProfileResult,
    this.fetchProfileError,
  });

  final bool isAuthenticatedValue;
  final User? cachedUser;
  final User? fetchProfileResult;
  final Object? fetchProfileError;
  int logoutCalls = 0;

  @override
  Future<User?> getCurrentUser() async => cachedUser;

  @override
  Future<bool> isAuthenticated() async => isAuthenticatedValue;

  @override
  Future<void> logout() async {
    logoutCalls += 1;
  }

  @override
  Future<User> fetchProfile({required UserType userType}) async {
    if (fetchProfileError != null) {
      throw fetchProfileError!;
    }

    final user = fetchProfileResult;
    if (user == null) {
      throw StateError(
          'fetchProfileResult must be provided when no error is configured.');
    }

    return user;
  }

  @override
  Future<DateTime> scheduleAccountDeletion({required String password}) =>
      throw UnimplementedError();
  @override
  Future<void> cancelAccountDeletion() => throw UnimplementedError();
  @override
  Future<User> login({
    required String email,
    required String password,
    required UserType userType,
  }) =>
      throw UnimplementedError();
  @override
  Future<User> refreshToken({
    required String refreshToken,
    required UserType userType,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? referralCode,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> signUpAgent({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required int locationId,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> resendOtp(String email) => throw UnimplementedError();
  @override
  Future<void> forgotPassword(String email) => throw UnimplementedError();
  @override
  Future<void> resetPassword(
    String email,
    String otp,
    String password,
    String passwordConfirmation,
  ) =>
      throw UnimplementedError();
  @override
  Future<User> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) =>
      throw UnimplementedError();
  @override
  Future<User> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    String? avatarBase64,
    String? gender,
    required UserType userType,
  }) =>
      throw UnimplementedError();
  @override
  Future<bool> enableBiometric({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) =>
      throw UnimplementedError();
  @override
  Future<User?> loginWithBiometric() => throw UnimplementedError();
  @override
  Future<bool> validateBiometricCredentials({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) =>
      throw UnimplementedError();
  @override
  Future<void> disableBiometric() async {}
}

User _makeUser() => const User(
      id: '1',
      email: 'customer@example.com',
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      userType: UserType.customer,
      firstName: 'Recycler',
      lastName: 'User',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
      'checkAuthenticationStatus logs out when auth verification fails ambiguously',
      () async {
    final repo = _SessionValidationRepo(
      isAuthenticatedValue: true,
      cachedUser: _makeUser(),
      fetchProfileError: const NetworkException(
        message: 'Unexpected auth check failure',
        type: NetworkExceptionType.unknown,
      ),
    );
    final provider = AuthProvider(authRepository: repo);

    await provider.checkAuthenticationStatus();

    expect(repo.logoutCalls, 1);
    expect(provider.isAuthenticated, isFalse);
    expect(provider.currentUser, isNull);
    expect(provider.state, AuthState.unauthenticated);
  });

  test('checkAuthenticationStatus keeps cached session when device is offline',
      () async {
    final cachedUser = _makeUser();
    final repo = _SessionValidationRepo(
      isAuthenticatedValue: true,
      cachedUser: cachedUser,
      fetchProfileError: const NetworkException(
        message: 'No internet',
        type: NetworkExceptionType.noInternet,
      ),
    );
    final provider = AuthProvider(authRepository: repo);

    await provider.checkAuthenticationStatus();

    expect(repo.logoutCalls, 0);
    expect(provider.isAuthenticated, isTrue);
    expect(provider.currentUser?.id, cachedUser.id);
    expect(provider.state, AuthState.authenticated);
  });

  test(
      'checkAuthenticationStatus updates the session when profile validation succeeds',
      () async {
    final cachedUser = _makeUser();
    final refreshedUser = const User(
      id: '1',
      email: 'customer@example.com',
      accessToken: 'new-access-token',
      refreshToken: 'refresh-token',
      userType: UserType.customer,
      firstName: 'Updated',
      lastName: 'User',
    );
    final repo = _SessionValidationRepo(
      isAuthenticatedValue: true,
      cachedUser: cachedUser,
      fetchProfileResult: refreshedUser,
    );
    final provider = AuthProvider(authRepository: repo);

    await provider.checkAuthenticationStatus();

    expect(repo.logoutCalls, 0);
    expect(provider.isAuthenticated, isTrue);
    expect(provider.currentUser?.accessToken, refreshedUser.accessToken);
    expect(provider.currentUser?.firstName, refreshedUser.firstName);
    expect(provider.state, AuthState.authenticated);
  });
}
