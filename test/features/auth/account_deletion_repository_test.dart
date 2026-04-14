import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/models/change_password_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/forgot_password_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/agent_sign_up_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/otp_verification_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/sign_up_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/update_profile_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/user_model.dart';
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// ---------------------------------------------------------------------------
// Fakes
// ---------------------------------------------------------------------------

class _FakeLocal implements AuthLocalDataSource {
  UserModel? _user;

  @override
  Future<void> clearUser() async => _user = null;

  @override
  Future<UserModel?> getUser() async => _user;

  @override
  Future<bool> hasUser() async => _user != null;

  @override
  Future<void> saveUser(UserModel user) async => _user = user;
}

/// Configurable fake remote datasource for account deletion scenarios.
class _FakeRemote implements AuthRemoteDataSource {
  /// Set to a DateTime to simulate successful scheduling.
  DateTime? scheduledDate;

  /// Set to true to simulate a wrong-password error.
  bool wrongPassword = false;

  /// Tracks which userType was passed to scheduleAccountDeletion.
  UserType? capturedUserType;

  /// Set to true to simulate cancelAccountDeletion succeeding.
  bool cancelSuccess = true;

  @override
  Future<DateTime> scheduleAccountDeletion({
    required String password,
    required UserType userType,
  }) async {
    capturedUserType = userType;
    if (wrongPassword) {
      throw NetworkException(
        message: 'Incorrect password.',
        type: NetworkExceptionType.server,
        statusCode: 422,
      );
    }
    return scheduledDate ?? DateTime.now().add(const Duration(days: 30));
  }

  @override
  Future<void> cancelAccountDeletion({required UserType userType}) async {
    if (!cancelSuccess) {
      throw NetworkException(
        message: 'No deletion is scheduled for this account.',
        type: NetworkExceptionType.server,
        statusCode: 422,
      );
    }
  }

  // Unrelated methods — unused in these tests
  @override
  Future<UserModel> login({required String email, required String password, required UserType userType}) =>
      throw UnimplementedError();
  @override
  Future<UserModel> refreshToken({required String refreshToken, required UserType userType}) =>
      throw UnimplementedError();
  @override
  Future<void> signUp(SignUpRequestModel r) => throw UnimplementedError();
  @override
  Future<void> signUpAgent(AgentSignUpRequestModel r) => throw UnimplementedError();
  @override
  Future<void> verifyOtp(OtpVerificationRequestModel r) => throw UnimplementedError();
  @override
  Future<void> resendOtp(ResendOtpRequestModel r) => throw UnimplementedError();
  @override
  Future<void> forgotPassword(ForgotPasswordRequestModel r) => throw UnimplementedError();
  @override
  Future<void> resetPassword(ResetPasswordRequestModel r) => throw UnimplementedError();
  @override
  Future<UserModel> changePassword(ChangePasswordRequestModel r) => throw UnimplementedError();
  @override
  Future<UserModel> updateProfile(UpdateProfileRequestModel r, UserType t) => throw UnimplementedError();
  @override
  Future<UserModel> fetchProfile(UserType t) => throw UnimplementedError();
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

UserModel _seedUser({UserType userType = UserType.customer}) => UserModel(
      id: '42',
      email: 'test@example.com',
      accessToken: 'access123',
      refreshToken: 'refresh123',
      userType: userType,
      firstName: 'Test',
      lastName: 'User',
      phone: '08012345678',
    );

Future<AuthRepositoryImpl> _buildRepo({
  required _FakeLocal local,
  required _FakeRemote remote,
}) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  const storage = FlutterSecureStorage();
  final biometric = BiometricService(LocalAuthentication(), prefs, storage);
  return AuthRepositoryImpl(
    remoteDataSource: remote,
    localDataSource: local,
    biometricService: biometric,
  );
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  // Stub out FlutterSecureStorage platform channel so tests run without a device.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (MethodCall call) async => switch (call.method) {
      'write' => null,
      'read' => null,
      'readAll' => <String, String>{},
      'delete' => null,
      'deleteAll' => null,
      'containsKey' => false,
      _ => null,
    },
  );

  group('AuthRepositoryImpl.scheduleAccountDeletion', () {
    test('returns deletion date from remote on success', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote();
      final repo = await _buildRepo(local: local, remote: remote);

      // Seed a logged-in user
      await local.saveUser(_seedUser());

      final expectedDate = DateTime(2026, 5, 13, 10, 0, 0);
      remote.scheduledDate = expectedDate;

      final result = await repo.scheduleAccountDeletion(password: 'Secret1!');

      expect(result, expectedDate.toLocal());
    });

    test('clears local user after successful scheduling', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote();
      final repo = await _buildRepo(local: local, remote: remote);

      await local.saveUser(_seedUser());
      expect(await local.getUser(), isNotNull);

      await repo.scheduleAccountDeletion(password: 'Secret1!');

      expect(await local.getUser(), isNull);
    });

    test('passes customer userType to remote when current user is customer', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote();
      final repo = await _buildRepo(local: local, remote: remote);

      await local.saveUser(_seedUser(userType: UserType.customer));

      await repo.scheduleAccountDeletion(password: 'Secret1!');

      expect(remote.capturedUserType, UserType.customer);
    });

    test('passes agent userType to remote when current user is agent', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote();
      final repo = await _buildRepo(local: local, remote: remote);

      await local.saveUser(_seedUser(userType: UserType.agent));

      await repo.scheduleAccountDeletion(password: 'Secret1!');

      expect(remote.capturedUserType, UserType.agent);
    });

    test('rethrows NetworkException on wrong password', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote()..wrongPassword = true;
      final repo = await _buildRepo(local: local, remote: remote);

      await local.saveUser(_seedUser());

      expect(
        () => repo.scheduleAccountDeletion(password: 'WrongPass'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('local user is NOT cleared when remote throws', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote()..wrongPassword = true;
      final repo = await _buildRepo(local: local, remote: remote);

      await local.saveUser(_seedUser());

      try {
        await repo.scheduleAccountDeletion(password: 'WrongPass');
      } catch (_) {}

      // Session must still be present — wrong password should not log the user out
      expect(await local.getUser(), isNotNull);
    });

    test('defaults to customer userType when no user is stored locally', () async {
      final local = _FakeLocal(); // no user seeded
      final remote = _FakeRemote();
      final repo = await _buildRepo(local: local, remote: remote);

      await repo.scheduleAccountDeletion(password: 'pass');

      expect(remote.capturedUserType, UserType.customer);
    });
  });

  group('AuthRepositoryImpl.cancelAccountDeletion', () {
    test('completes without error when deletion is scheduled', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote()..cancelSuccess = true;
      final repo = await _buildRepo(local: local, remote: remote);

      await local.saveUser(_seedUser());

      await expectLater(repo.cancelAccountDeletion(), completes);
    });

    test('rethrows NetworkException when no deletion is scheduled', () async {
      final local = _FakeLocal();
      final remote = _FakeRemote()..cancelSuccess = false;
      final repo = await _buildRepo(local: local, remote: remote);

      await local.saveUser(_seedUser());

      expect(
        () => repo.cancelAccountDeletion(),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
