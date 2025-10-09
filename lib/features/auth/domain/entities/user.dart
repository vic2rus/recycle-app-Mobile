/// UserType
///
/// Intent:
/// - Enumerate different types of users in the system.
///
/// Inputs: None (enum definition).
/// Outputs: Enum values for user types.
/// Side effects: None.
enum UserType {
  customer,
  agent,
  admin,
}

/// User
///
/// Intent:
/// - Domain entity representing an authenticated user in the system.
/// - Contains essential user information and authentication tokens.
///
/// Inputs:
/// - id: Unique identifier for the user.
/// - email: User's email address.
/// - accessToken: JWT access token for API authentication.
/// - refreshToken: JWT refresh token for token renewal.
/// - userType: Type of user (customer, agent, admin).
/// - firstName: Optional first name.
/// - lastName: Optional last name.
/// - phone: Optional phone number.
///
/// Outputs:
/// - User entity with all provided information.
///
/// Side effects: None.
class User {
  final String id;
  final String email;
  final String accessToken;
  final String refreshToken;
  final UserType userType;
  final String? firstName;
  final String? lastName;
  final String? phone;

  const User({
    required this.id,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.userType,
    this.firstName,
    this.lastName,
    this.phone,
  });

  /// copyWith
  ///
  /// Intent:
  /// - Create a new User instance with updated fields while preserving existing values.
  ///
  /// Inputs:
  /// - Optional parameters for each field that can be updated.
  ///
  /// Outputs:
  /// - New User instance with updated values.
  ///
  /// Side effects: None.
  User copyWith({
    String? id,
    String? email,
    String? accessToken,
    String? refreshToken,
    UserType? userType,
    String? firstName,
    String? lastName,
    String? phone,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      userType: userType ?? this.userType,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.email == email &&
        other.accessToken == accessToken &&
        other.refreshToken == refreshToken &&
        other.userType == userType &&
        other.firstName == firstName &&
        other.lastName == lastName &&
        other.phone == phone;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      email,
      accessToken,
      refreshToken,
      userType,
      firstName,
      lastName,
      phone,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, userType: $userType, firstName: $firstName, lastName: $lastName)';
  }
}