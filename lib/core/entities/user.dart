/// Enum defining the types of users supported by the system for role-based access control and navigation routing.
enum UserType {
  customer,
  agent,
}

/// Domain entity representing an authenticated user in the system with essential user information and authentication tokens.
class User {
  final String id;
  final String email;
  final String accessToken;
  final String refreshToken;
  final UserType userType;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? avatarUrl;
  final String? gender;
  /// Non-null when the account has a pending deletion scheduled.
  final DateTime? deletionScheduledAt;

  const User({
    required this.id,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.userType,
    this.firstName,
    this.lastName,
    this.phone,
    this.avatarUrl,
    this.gender,
    this.deletionScheduledAt,
  });

  /// Create a new User instance with updated fields while preserving existing values.
  User copyWith({
    String? id,
    String? email,
    String? accessToken,
    String? refreshToken,
    UserType? userType,
    String? firstName,
    String? lastName,
    String? phone,
    String? avatarUrl,
    String? gender,
    DateTime? deletionScheduledAt,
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
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      deletionScheduledAt: deletionScheduledAt ?? this.deletionScheduledAt,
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
        other.phone == phone &&
        other.avatarUrl == avatarUrl &&
        other.gender == gender &&
        other.deletionScheduledAt == deletionScheduledAt;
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
      avatarUrl,
      gender,
      deletionScheduledAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, userType: $userType, firstName: $firstName, lastName: $lastName, avatarUrl: $avatarUrl, gender: $gender, deletionScheduledAt: $deletionScheduledAt)';
  }
}