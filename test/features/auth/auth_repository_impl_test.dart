import 'package:flutter_test/flutter_test.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/models/update_profile_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/user_model.dart';
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/features/auth/data/models/forgot_password_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/otp_verification_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/sign_up_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/agent_sign_up_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/change_password_request_model.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FakeLocal implements AuthLocalDataSource {
  UserModel? _user;

  @override
  Future<void> clearUser() async {
    _user = null;
  }

  @override
  Future<UserModel?> getUser() async {
    return _user;
  }

  @override
  Future<bool> hasUser() async {
    return _user != null;
  }

  @override
  Future<void> saveUser(UserModel user) async {
    _user = user;
  }
}

class FakeRemote implements AuthRemoteDataSource {
  // Only updateProfile is used in this test
  @override
  Future<UserModel> updateProfile(UpdateProfileRequestModel request, UserType userType) async {
    // Simulate backend response for profile update without tokens
    return UserModel(
      id: '1',
      email: 'updated@example.com',
      accessToken: '',
      refreshToken: '',
      userType: userType,
      firstName: request.firstName,
      lastName: request.lastName,
      phone: request.phone,
    );
  }

  @override
  Future<UserModel> fetchProfile(UserType userType) async {
    // Simulate backend response for profile fetch
    return UserModel(
      id: '1',
      email: 'user@example.com',
      accessToken: '',
      refreshToken: '',
      userType: userType,
      firstName: 'Test',
      lastName: 'User',
      phone: '123456789',
    );
  }

  // Unused members for this test
  @override
  Future<void> forgotPassword(ForgotPasswordRequestModel forgotPasswordRequest) async =>
      throw UnimplementedError();
  @override
  Future<UserModel> login({required String email, required String password, required UserType userType}) async =>
      throw UnimplementedError();
  @override
  Future<void> resetPassword(ResetPasswordRequestModel resetPasswordRequest) async =>
      throw UnimplementedError();
  @override
  Future<void> resendOtp(ResendOtpRequestModel resendRequest) async =>
      throw UnimplementedError();
  @override
  Future<UserModel> signUp(SignUpRequestModel signUpRequest) async =>
      throw UnimplementedError();
  @override
  Future<void> signUpAgent(AgentSignUpRequestModel agentSignUpRequest) async =>
      throw UnimplementedError();
  @override
  Future<UserModel> verifyOtp(OtpVerificationRequestModel otpRequest) async =>
      throw UnimplementedError();
  @override
  Future<UserModel> refreshToken({required String refreshToken, required UserType userType}) async =>
      throw UnimplementedError();

  @override
  Future<UserModel> changePassword(ChangePasswordRequestModel request) async =>
      throw UnimplementedError();

  @override
  Future<DateTime> scheduleAccountDeletion({required String password, required UserType userType}) async =>
      throw UnimplementedError();

  @override
  Future<void> cancelAccountDeletion({required UserType userType}) async =>
      throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('updateProfile preserves tokens when remote response lacks tokens', () async {
    final local = FakeLocal();
    final remote = FakeRemote();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    const secureStorage = FlutterSecureStorage();
    final biometricService = BiometricService(LocalAuthentication(), prefs, secureStorage);
    final repo = AuthRepositoryImpl(
      remoteDataSource: remote,
      localDataSource: local,
      biometricService: biometricService,
    );

    // Seed local user with valid tokens
    final existing = UserModel(
      id: '1',
      email: 'old@example.com',
      accessToken: 'token123',
      refreshToken: 'refresh123',
      userType: UserType.customer,
      firstName: 'Old',
      lastName: 'Name',
      phone: '123',
    );
    await local.saveUser(existing);

    // Perform profile update (remote returns empty tokens)
    final user = await repo.updateProfile(
      firstName: 'New',
      lastName: 'Name',
      phone: '456',
      userType: UserType.customer,
    );

    // Returned domain user keeps updated profile fields and preserves tokens
    expect(user.firstName, 'New');
    expect(user.accessToken, 'token123');

    // Local storage contains merged user with preserved tokens
    final stored = await local.getUser();
    expect(stored!.accessToken, 'token123');
    expect(stored.refreshToken, 'refresh123');
    expect(stored.firstName, 'New');
    expect(stored.lastName, 'Name');
    expect(stored.phone, '456');
  });
}