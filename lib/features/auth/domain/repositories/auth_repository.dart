import 'package:recycler_app_mobile/core/entities/user.dart';

/// Abstract repository interface for authentication operations.
abstract class AuthRepository {
  /// Authenticate a user with email, password, and user type.
  Future<User> login({
    required String email,
    required String password,
    required UserType userType,
  });

  /// Sign out the current user and clear authentication data.
  Future<void> logout();

  /// Retrieve the currently authenticated user from local storage.
  Future<User?> getCurrentUser();

  /// Refresh the user's access token using the refresh token.
  Future<User> refreshToken({
    required String refreshToken,
    required UserType userType,
  });

  /// Check if a user is currently authenticated.
  Future<bool> isAuthenticated();

  /// Register a new customer account and initiate OTP verification.
  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? referralCode,
  });

  /// Register a new agent account for admin approval.
  Future<void> signUpAgent({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required int locationId,
  });

  /// Verify OTP code for account activation.
  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  });

  /// Resend OTP code to user's email address.
  Future<void> resendOtp(String email);

  /// Initiate forgot password flow by sending OTP to user's email.
  Future<void> forgotPassword(String email);

  /// Reset user's password using OTP verification.
  Future<void> resetPassword(String email, String otp, String password, String passwordConfirmation);

  /// Change user's password while authenticated.
  Future<User> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  });

  /// Update the current user's profile (customer or agent).
  Future<User> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    String? avatarBase64,
    String? gender,
    required UserType userType,
  });

  /// Fetch the latest profile data from the server for the current user.
  Future<User> fetchProfile({
    required UserType userType,
  });

  /// Enable biometric authentication for the current user.
  Future<bool> enableBiometric({
    required String email,
    required UserType userType,
    required String refreshToken,
  });

  /// Login using biometric authentication.
  Future<User?> loginWithBiometric();

  /// Validate biometric credentials (email, userType, refreshToken) match current login.
  Future<bool> validateBiometricCredentials({
    required String email,
    required UserType userType,
    required String refreshToken,
  });

  /// Disable biometric authentication.
  Future<void> disableBiometric();

  /// Schedule account for deletion in 30 days.
  /// Revokes local session immediately. Returns the scheduled deletion date.
  Future<DateTime> scheduleAccountDeletion({required String password});

  /// Cancel a previously scheduled account deletion.
  Future<void> cancelAccountDeletion();
}