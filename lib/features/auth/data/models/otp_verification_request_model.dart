/// OtpVerificationRequestModel
///
/// Intent:
/// - Data model for OTP verification API request payload.
/// - Handles serialization to JSON for API communication.
///
/// Inputs:
/// - email: User's email address for OTP verification.
/// - otpCode: The OTP code entered by the user.
///
/// Outputs: Model with JSON serialization capabilities.
/// Side effects: None.
class OtpVerificationRequestModel {
  final String email;
  final String otpCode;

  const OtpVerificationRequestModel({
    required this.email,
    required this.otpCode,
  });

  /// toJson
  ///
  /// Intent:
  /// - Convert the model to JSON format for API requests.
  /// - Ensures consistent data structure for OTP verification.
  ///
  /// Inputs: None (uses instance properties).
  /// Outputs: Map String dynamic representing JSON payload.
  /// Side effects: None.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'otp': otpCode,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OtpVerificationRequestModel &&
        other.email == email &&
        other.otpCode == otpCode;
  }

  @override
  int get hashCode => Object.hash(email, otpCode);

  @override
  String toString() {
    return 'OtpVerificationRequestModel(email: $email, otpCode: [HIDDEN])';
  }
}

/// ResendOtpRequestModel
///
/// Intent:
/// - Data model for resending OTP API request payload.
/// - Handles serialization to JSON for API communication.
///
/// Inputs:
/// - email: User's email address for OTP resend.
///
/// Outputs: Model with JSON serialization capabilities.
/// Side effects: None.
class ResendOtpRequestModel {
  final String email;

  const ResendOtpRequestModel({
    required this.email,
  });

  /// toJson
  ///
  /// Intent:
  /// - Convert the model to JSON format for API requests.
  /// - Ensures consistent data structure for OTP resend.
  ///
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
    return other is ResendOtpRequestModel && other.email == email;
  }

  @override
  int get hashCode => email.hashCode;

  @override
  String toString() {
    return 'ResendOtpRequestModel(email: $email)';
  }
}