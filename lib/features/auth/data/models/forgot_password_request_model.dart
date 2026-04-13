/// Data model for forgot password API request payload.
/// Inputs: email: User's email address for password reset.
/// Outputs: Model with JSON serialization capabilities.
/// Side effects: None.
class ForgotPasswordRequestModel {
  final String email;

  const ForgotPasswordRequestModel({
    required this.email,
  });

  /// toJson
  /// Intent: Convert the model to JSON format for API requests. Ensures consistent data structure for forgot password requests.
  /// Inputs: None (uses instance properties).
  /// Outputs: Map String dynamic representing JSON payload.
  /// Side effects: None.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ForgotPasswordRequestModel &&
        other.email == email;
  }

  @override
  int get hashCode => email.hashCode;

  @override
  String toString() {
    return 'ForgotPasswordRequestModel(email: $email)';
  }
}

/// ResetPasswordRequestModel
///
/// Intent:
/// - Data model for reset password API request payload.
/// - Handles serialization to JSON for API communication.
///
/// Inputs:
/// - email: User's email address.
/// - otp: OTP code for verification.
/// - password: New password.
/// - passwordConfirmation: Password confirmation.
///
/// Outputs: Model with JSON serialization capabilities.
/// Side effects: None.
class ResetPasswordRequestModel {
  final String email;
  final String otp;
  final String password;
  final String passwordConfirmation;

  const ResetPasswordRequestModel({
    required this.email,
    required this.otp,
    required this.password,
    required this.passwordConfirmation,
  });

  /// toJson
  ///
  /// Intent:
  /// - Convert the model to JSON format for API requests.
  /// - Ensures consistent data structure for password reset requests.
  ///
  /// Inputs: None (uses instance properties).
  /// Outputs: Map String dynamic representing JSON payload.
  /// Side effects: None.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'otp': otp,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ResetPasswordRequestModel &&
        other.email == email &&
        other.otp == otp &&
        other.password == password &&
        other.passwordConfirmation == passwordConfirmation;
  }

  @override
  int get hashCode => Object.hash(email, otp, password, passwordConfirmation);

  @override
  String toString() {
    return 'ResetPasswordRequestModel(email: $email, otp: [HIDDEN], password: [HIDDEN], passwordConfirmation: [HIDDEN])';
  }
}