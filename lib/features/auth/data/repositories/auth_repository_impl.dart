import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/sign_up_request_model.dart';
import '../models/otp_verification_request_model.dart';
import '../models/forgot_password_request_model.dart';

/// AuthRepositoryImpl
///
/// Intent:
/// - Concrete implementation of AuthRepository interface.
/// - Coordinates between remote API calls and local data storage.
/// - Implements authentication business logic and data flow.
///
/// Inputs:
/// - remoteDataSource: For API communication.
/// - localDataSource: For local data persistence.
///
/// Outputs: Repository implementation for authentication operations.
/// Side effects: None (constructor only).
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource;

  @override
  Future<User> login({
    required String email,
    required String password,
    required UserType userType,
  }) async {
    // Authenticate with remote API
    final userModel = await _remoteDataSource.login(
      email: email,
      password: password,
      userType: userType,
    );

    // Store user data locally
    await _localDataSource.saveUser(userModel);

    // Return domain entity
    return userModel.toDomain();
  }

  @override
  Future<void> logout() async {
    // Clear local user data
    await _localDataSource.clearUser();
  }

  @override
  Future<User?> getCurrentUser() async {
    // Retrieve user from local storage
    final userModel = await _localDataSource.getUser();
    return userModel?.toDomain();
  }

  @override
  Future<User> refreshToken({
    required String refreshToken,
    required UserType userType,
  }) async {
    // Refresh token with remote API
    final userModel = await _remoteDataSource.refreshToken(
      refreshToken: refreshToken,
      userType: userType,
    );

    // Update stored user data
    await _localDataSource.saveUser(userModel);

    // Return updated domain entity
    return userModel.toDomain();
  }

  @override
  Future<bool> isAuthenticated() async {
    // Check if user exists in local storage
    final user = await _localDataSource.getUser();
    return user != null && user.accessToken.isNotEmpty;
  }

  @override
  Future<User> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? referralCode,
  }) async {
    final signUpRequest = SignUpRequestModel(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      password: password,
      passwordConfirmation: passwordConfirmation,
      referralCode: referralCode,
    );

    // Register with remote API
    final userModel = await _remoteDataSource.signUp(signUpRequest);

    // Store user data locally
    await _localDataSource.saveUser(userModel);

    // Return domain entity
    return userModel.toDomain();
  }

  @override
  Future<User> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    final otpRequest = OtpVerificationRequestModel(
      email: email,
      otpCode: otpCode,
    );

    // Verify OTP with remote API
    final userModel = await _remoteDataSource.verifyOtp(otpRequest);

    // Update stored user data
    await _localDataSource.saveUser(userModel);

    // Return updated domain entity
    return userModel.toDomain();
  }

  /// resendOtp
  ///
  /// Intent:
  /// - Resend OTP code to user's email address.
  /// - Allows users to request a new OTP if the previous one expired or was not received.
  ///
  /// Inputs:
  /// - email: User's email address.
  ///
  /// Outputs: Future void indicating OTP was sent successfully.
  /// Side effects: Triggers new OTP email to user.
  @override
  Future<void> resendOtp(String email) async {
    final resendRequest = ResendOtpRequestModel(email: email);
    await _remoteDataSource.resendOtp(resendRequest);
  }

  /// forgotPassword
  ///
  /// Intent:
  /// - Initiate forgot password flow by sending OTP to user's email.
  /// - Allows users to reset their password via email verification.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - userType: Type of user (customer, agent, admin).
  ///
  /// Outputs: Future void indicating OTP was sent successfully.
  /// Side effects: Triggers OTP email for password reset.
  @override
  Future<void> forgotPassword(String email, String userType) async {
    final forgotPasswordRequest = ForgotPasswordRequestModel(
      email: email,
      type: userType,
    );
    await _remoteDataSource.forgotPassword(forgotPasswordRequest);
  }

  /// resetPassword
  ///
  /// Intent:
  /// - Reset user's password using OTP verification.
  /// - Completes the forgot password flow with new password.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - otp: OTP code for verification.
  /// - password: New password.
  /// - passwordConfirmation: Password confirmation.
  ///
  /// Outputs: Future void indicating password was reset successfully.
  /// Side effects: Updates user's password in the system.
  @override
  Future<void> resetPassword(String email, String otp, String password, String passwordConfirmation) async {
    final resetPasswordRequest = ResetPasswordRequestModel(
      email: email,
      otp: otp,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    await _remoteDataSource.resetPassword(resetPasswordRequest);
  }
}