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
import 'package:flutter/foundation.dart';
import '../models/change_password_request_model.dart';

/// Concrete implementation of AuthRepository interface coordinating remote API and local storage.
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

  /// Update the current customer's profile and persist changes locally.
  @override
  Future<User> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    String? avatarBase64,
    String? gender,
  }) async {
    final request = UpdateProfileRequestModel(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      avatarBase64: avatarBase64,
      gender: gender,
    );

    final remoteUser = await _remoteDataSource.updateProfile(request);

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

    debugPrint('mergedUser: $mergedUser');

    // Save updated user locally
    await _localDataSource.saveUser(mergedUser);

    return mergedUser.toDomain();
  }
}