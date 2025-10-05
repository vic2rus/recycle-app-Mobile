/// LoginRequestModel
///
/// Intent:
/// - Data model for login API request payload.
/// - Handles serialization to JSON for API communication.
///
/// Inputs:
/// - email: User's email address.
/// - password: User's password.
///
/// Outputs: Model with JSON serialization capabilities.
/// Side effects: None.
class LoginRequestModel {
  final String email;
  final String password;

  const LoginRequestModel({
    required this.email,
    required this.password,
  });

  /// toJson
  ///
  /// Intent:
  /// - Convert the model to JSON format for API requests.
  /// - Ensures consistent data structure for both customer and agent login.
  ///
  /// Inputs: None (uses instance properties).
  /// Outputs: Map String dynamic representing JSON payload.
  /// Side effects: None.
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginRequestModel &&
        other.email == email &&
        other.password == password;
  }

  @override
  int get hashCode => Object.hash(email, password);

  @override
  String toString() {
    return 'LoginRequestModel(email: $email)';
  }
}