/// SignUpRequestModel
///
/// Intent:
/// - Data model for sign up API request payload.
/// - Handles serialization to JSON for API communication.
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
/// Outputs: Model with JSON serialization capabilities.
/// Side effects: None.
class SignUpRequestModel {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String password;
  final String passwordConfirmation;
  final String? referralCode;

  const SignUpRequestModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.password,
    required this.passwordConfirmation,
    this.referralCode,
  });

  /// toJson
  ///
  /// Intent:
  /// - Convert the model to JSON format for API requests.
  /// - Ensures consistent data structure for customer registration.
  ///
  /// Inputs: None (uses instance properties).
  /// Outputs: Map String dynamic representing JSON payload.
  /// Side effects: None.
  Map<String, dynamic> toJson() {
    final json = {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'password': password,
      'password_confirmation': passwordConfirmation,
    };

    if (referralCode != null && referralCode!.isNotEmpty) {
      json['referral_code'] = referralCode!;
    }

    return json;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SignUpRequestModel &&
        other.firstName == firstName &&
        other.lastName == lastName &&
        other.email == email &&
        other.phone == phone &&
        other.password == password &&
        other.passwordConfirmation == passwordConfirmation &&
        other.referralCode == referralCode;
  }

  @override
  int get hashCode => Object.hash(
        firstName,
        lastName,
        email,
        phone,
        password,
        passwordConfirmation,
        referralCode,
      );

  @override
  String toString() {
    return 'SignUpRequestModel(firstName: $firstName, lastName: $lastName, email: $email, phone: $phone)';
  }
}