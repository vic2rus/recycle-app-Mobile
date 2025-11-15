/// Data model for agent registration API request with JSON serialization.
class AgentSignUpRequestModel {
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final int locationId;

  const AgentSignUpRequestModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.locationId,
  });

  /// Converts the agent sign-up request to JSON format for API transmission.
  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone': phone,
      'location_id': locationId,
    };
  }
}

