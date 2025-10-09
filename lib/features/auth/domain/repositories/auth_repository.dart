import '../entities/user.dart';

/// AuthRepository
///
/// Intent:
/// - Abstract repository interface defining authentication operations.
/// - Follows Clean Architecture principles by separating domain contracts from implementation.
///
/// Inputs: Various authentication parameters (email, password, user type).
/// Outputs: Future results containing User entities or exceptions.
/// Side effects: None (interface definition only).
abstract class AuthRepository {
  /// login
  ///
  /// Intent:
  /// - Authenticate a user with email, password, and user type.
  /// - Returns authenticated User entity on success.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - password: User's password.
  /// - userType: Type of user attempting to login (customer or agent).
  ///
  /// Outputs:
  /// - Future User: Authenticated user entity with tokens.
  ///
  /// Side effects: May store authentication tokens locally.
  Future<User> login({
    required String email,
    required String password,
    required UserType userType,
  });

  /// logout
  ///
  /// Intent:
  /// - Sign out the current user and clear authentication data.
  ///
  /// Inputs: None.
  /// Outputs: Future void indicating completion.
  /// Side effects: Clears stored authentication tokens and user data.
  Future<void> logout();

  /// getCurrentUser
  ///
  /// Intent:
  /// - Retrieve the currently authenticated user from local storage.
  /// - Returns null if no user is authenticated.
  ///
  /// Inputs: None.
  /// Outputs: Future User? - Current user or null if not authenticated.
  /// Side effects: None.
  Future<User?> getCurrentUser();

  /// refreshToken
  ///
  /// Intent:
  /// - Refresh the user's access token using the refresh token.
  /// - Updates stored tokens with new values.
  ///
  /// Inputs:
  /// - refreshToken: Current refresh token.
  /// - userType: Type of user for appropriate endpoint selection.
  ///
  /// Outputs:
  /// - Future User: Updated user entity with new tokens.
  ///
  /// Side effects: Updates stored authentication tokens.
  Future<User> refreshToken({
    required String refreshToken,
    required UserType userType,
  });

  /// isAuthenticated
  ///
  /// Intent:
  /// - Check if a user is currently authenticated.
  /// - Validates stored authentication tokens.
  ///
  /// Inputs: None.
  /// Outputs: Future bool indicating authentication status.
  /// Side effects: May validate tokens with remote server.
  Future<bool> isAuthenticated();

  /// signUp
  ///
  /// Intent:
  /// - Register a new customer account with provided details.
  /// - Initiates the sign-up process and sends OTP for verification.
  ///
  /// Inputs:
  /// - firstName: User's first name.
  /// - lastName: User's last name.
  /// - email: User's email address.
  /// - phone: User's phone number.
  /// - password: User's password.
  /// - passwordConfirmation: Password confirmation for validation.
  /// - referralCode: Optional referral code.
  ///
  /// Outputs: Future User with initial registration data.
  /// Side effects: Stores user data locally and triggers OTP email.
  Future<User> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? referralCode,
  });

  /// verifyOtp
  ///
  /// Intent:
  /// - Verify OTP code for account activation.
  /// - Completes the registration process.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - otpCode: The OTP code entered by the user.
  ///
  /// Outputs: Future User with complete authentication data.
  /// Side effects: Updates stored user data with verified status.
  Future<User> verifyOtp({
    required String email,
    required String otpCode,
  });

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
  Future<void> resendOtp(String email);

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
  Future<void> forgotPassword(String email, String userType);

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
  Future<void> resetPassword(String email, String otp, String password, String passwordConfirmation);
}