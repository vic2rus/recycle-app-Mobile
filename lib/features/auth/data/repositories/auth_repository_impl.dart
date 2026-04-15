import 'package:recycler_app_mobile/features/auth/data/models/otp_verification_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/sign_up_request_model.dart';
import 'package:recycler_app_mobile/features/auth/data/models/agent_sign_up_request_model.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/forgot_password_request_model.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/update_profile_request_model.dart';
import '../models/user_model.dart';
import '../models/change_password_request_model.dart';
import '../../../../core/services/biometric_service.dart';

/// Concrete implementation of AuthRepository interface coordinating remote API and local storage.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final BiometricService _biometricService;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required BiometricService biometricService,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _biometricService = biometricService;

  @override
  Future<User> login({
    required String email,
    required String password,
    required UserType userType,
  }) async {
    try {
      // Authenticate with remote API
      final userModel = await _remoteDataSource.login(
        email: email,
        password: password,
        userType: userType,
      );

      // Store user data locally
      await _localDataSource.saveUser(userModel);

      // Return domain entity
      final domainUser = userModel.toDomain();
      return domainUser;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    // Clear user data from local storage
    await _localDataSource.clearUser();
  }

  @override
  Future<User?> getCurrentUser() async {
    // Get user from local storage
    final userModel = await _localDataSource.getUser();
    if (userModel != null) {
      return userModel.toDomain();
    }
    return null;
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

    return userModel.toDomain();
  }

  @override
  Future<bool> isAuthenticated() async {
    // Check if user exists in local storage
    final user = await _localDataSource.getUser();
    final authenticated = user != null && user.accessToken.isNotEmpty;
    return authenticated;
  }

  @override
  Future<void> signUp({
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

    // Register with remote API - no user data returned
    await _remoteDataSource.signUp(signUpRequest);
    // User must verify OTP and then login to get authenticated
  }

  @override
  Future<void> signUpAgent({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required int locationId,
  }) async {
    final agentSignUpRequest = AgentSignUpRequestModel(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      locationId: locationId,
    );

    // Register agent with remote API - no user data returned (pending approval)
    await _remoteDataSource.signUpAgent(agentSignUpRequest);
  }

  @override
  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    final otpRequest = OtpVerificationRequestModel(
      email: email,
      otpCode: otpCode,
    );

    // Verify OTP with remote API - no user data returned
    await _remoteDataSource.verifyOtp(otpRequest);
    // User must login to get authenticated
  }

  /// Resend OTP code to user's email address.
  @override
  Future<void> resendOtp(String email) async {
    final resendRequest = ResendOtpRequestModel(email: email);
    await _remoteDataSource.resendOtp(resendRequest);
  }

  /// Initiate forgot password flow by sending OTP to user's email.
  @override
  Future<void> forgotPassword(String email) async {
    final forgotPasswordRequest = ForgotPasswordRequestModel(
      email: email,
    );
    await _remoteDataSource.forgotPassword(forgotPasswordRequest);
  }

  /// Reset user's password using OTP verification.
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

  @override
  Future<User> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final request = ChangePasswordRequestModel(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    // Backend typically returns only tokens for change-password.
    // Merge new tokens into existing locally stored user to preserve profile fields.
    final remoteUser = await _remoteDataSource.changePassword(request);
    final existingUser = await _localDataSource.getUser();

    final mergedUser = existingUser == null
        ? remoteUser
        : UserModel(
            id: existingUser.id.isNotEmpty ? existingUser.id : remoteUser.id,
            email: existingUser.email.isNotEmpty ? existingUser.email : remoteUser.email,
            accessToken: remoteUser.accessToken.isNotEmpty ? remoteUser.accessToken : existingUser.accessToken,
            refreshToken: remoteUser.refreshToken.isNotEmpty ? remoteUser.refreshToken : existingUser.refreshToken,
            userType: existingUser.userType,
            firstName: existingUser.firstName,
            lastName: existingUser.lastName,
            phone: existingUser.phone,
            avatarUrl: existingUser.avatarUrl,
            gender: existingUser.gender,
          );

    await _localDataSource.saveUser(mergedUser);
    return mergedUser.toDomain();
  }

  /// Update the current user's profile (customer or agent) and persist changes locally.
  @override
  Future<User> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    String? avatarBase64,
    String? gender,
    required UserType userType,
  }) async {
    final request = UpdateProfileRequestModel(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      avatarBase64: avatarBase64,
      gender: gender,
    );

    final remoteUser = await _remoteDataSource.updateProfile(request, userType);

    // Preserve existing tokens if backend omits them in profile update response
    final existingUser = await _localDataSource.getUser();

    final mergedUser = existingUser == null
        ? remoteUser
        : UserModel(
            id: remoteUser.id.isNotEmpty ? remoteUser.id : existingUser.id,
            email: remoteUser.email.isNotEmpty ? remoteUser.email : existingUser.email,
            accessToken: remoteUser.accessToken.isNotEmpty ? remoteUser.accessToken : existingUser.accessToken,
            refreshToken: remoteUser.refreshToken.isNotEmpty ? remoteUser.refreshToken : existingUser.refreshToken,
            userType: remoteUser.userType,
            firstName: remoteUser.firstName ?? existingUser.firstName,
            lastName: remoteUser.lastName ?? existingUser.lastName,
            phone: remoteUser.phone ?? existingUser.phone,
            avatarUrl: remoteUser.avatarUrl ?? existingUser.avatarUrl,
            gender: remoteUser.gender ?? existingUser.gender,
          );

    // Save updated user locally
    await _localDataSource.saveUser(mergedUser);

    return mergedUser.toDomain();
  }

  /// Fetch the latest profile data from the server for the current user and persist changes locally.
  @override
  Future<User> fetchProfile({
    required UserType userType,
  }) async {
    final remoteUser = await _remoteDataSource.fetchProfile(userType);

    // Preserve existing tokens if backend omits them in profile fetch response
    final existingUser = await _localDataSource.getUser();

    final mergedUser = existingUser == null
        ? remoteUser
        : UserModel(
            id: remoteUser.id.isNotEmpty ? remoteUser.id : existingUser.id,
            email: remoteUser.email.isNotEmpty ? remoteUser.email : existingUser.email,
            accessToken: remoteUser.accessToken.isNotEmpty ? remoteUser.accessToken : existingUser.accessToken,
            refreshToken: remoteUser.refreshToken.isNotEmpty ? remoteUser.refreshToken : existingUser.refreshToken,
            userType: remoteUser.userType,
            firstName: remoteUser.firstName ?? existingUser.firstName,
            lastName: remoteUser.lastName ?? existingUser.lastName,
            phone: remoteUser.phone ?? existingUser.phone,
            avatarUrl: remoteUser.avatarUrl ?? existingUser.avatarUrl,
            gender: remoteUser.gender ?? existingUser.gender,
          );

    // Save updated user locally
    await _localDataSource.saveUser(mergedUser);

    return mergedUser.toDomain();
  }

  /// Enable biometric authentication for the current user.
  @override
  Future<bool> enableBiometric({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) async {
    try {
      final success = await _biometricService.enableBiometric(
        email: email,
        userType: userType,
        refreshToken: refreshToken,
      );
      return success;
    } catch (e) {
      return false;
    }
  }

  /// Login using stored biometric credentials with refresh token.
  /// Refresh token is stored encrypted and used to get a new access token.
  @override
  Future<User?> loginWithBiometric() async {
    try {
      // Get stored credentials including refresh token
      final credentials = await _biometricService.getStoredCredentials();
      if (credentials == null) {
        return null;
      }

      // Check if needs revalidation (30 days)
      final needsRevalidation = await _biometricService.needsRevalidation();
      if (needsRevalidation) {
        await _biometricService.clearCredentials();
        return null;
      }

      // Authenticate with biometric
      final authenticated = await _biometricService.authenticate(
        reason: 'Authenticate to login to your account',
      );

      if (!authenticated) {
        return null;
      }

      // Use refresh token to get new access token
      try {
        final refreshedUser = await _remoteDataSource.refreshToken(
          refreshToken: credentials.refreshToken!,
          userType: credentials.userType!,
        );

        // Persist refreshed user data locally
        await _localDataSource.saveUser(refreshedUser);

        // Update last validated timestamp
        await _biometricService.updateLastValidated();

        return refreshedUser.toDomain();
      } catch (e) {
        // Keep credentials but return null - user can try again
        // Only clear if refresh token is truly invalid
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Validate that stored biometric credentials match current login credentials.
  @override
  Future<bool> validateBiometricCredentials({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) async {
    try {
      return await _biometricService.validateSavedCredentials(
        email: email,
        userType: userType,
        refreshToken: refreshToken,
      );
    } catch (e) {
      return false;
    }
  }

  /// Disable biometric authentication.
  @override
  Future<void> disableBiometric() async {
    try {
      await _biometricService.disableBiometric();
    } catch (e) {
      // Silently fail
    }
  }

  /// Schedule account for deletion in 30 days.
  /// Clears local session immediately after the API confirms scheduling.
  @override
  Future<DateTime> scheduleAccountDeletion({required String password}) async {
    final userModel = await _localDataSource.getUser();
    final userType = userModel?.userType ?? UserType.customer;

    final deletionDate = await _remoteDataSource.scheduleAccountDeletion(
      password: password,
      userType: userType,
    );

    // Clear local session — user is logged out immediately
    await _localDataSource.clearUser();
    await _biometricService.clearCredentials();

    return deletionDate;
  }

  /// Cancel a previously scheduled account deletion.
  @override
  Future<void> cancelAccountDeletion() async {
    final userModel = await _localDataSource.getUser();
    final userType = userModel?.userType ?? UserType.customer;

    await _remoteDataSource.cancelAccountDeletion(userType: userType);
  }
}