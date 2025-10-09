import '../../domain/entities/user.dart';

/// UserModel
///
/// Intent:
/// - Data model for user API responses with JSON deserialization.
/// - Converts between API response format and domain entities.
/// - Handles different response structures for customer and agent login.
///
/// Inputs: JSON data from API responses.
/// Outputs: UserModel with conversion to domain User entity.
/// Side effects: None.
class UserModel {
  final String id;
  final String email;
  final String accessToken;
  final String refreshToken;
  final UserType userType;
  final String? firstName;
  final String? lastName;
  final String? phone;

  const UserModel({
    required this.id,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.userType,
    this.firstName,
    this.lastName,
    this.phone,
  });

  /// fromJson
  ///
  /// Intent:
  /// - Create UserModel from API JSON response.
  /// - Handles different response structures for customer and agent endpoints.
  /// - Maps API field names to model properties.
  ///
  /// Inputs:
  /// - json: Map String dynamic from API response.
  /// - userType: UserType to set for the created user.
  ///
  /// Outputs: UserModel instance with populated data.
  /// Side effects: None.
  factory UserModel.fromJson(Map<String, dynamic> json, UserType userType) {
    // Handle nested user data structure
    final userData = json['user'] as Map<String, dynamic>? ?? json;
    
    return UserModel(
      id: userData['id']?.toString() ?? userData['_id']?.toString() ?? '',
      email: userData['email'] as String? ?? '',
      accessToken: json['access_token'] as String? ?? 
                   json['accessToken'] as String? ?? 
                   json['token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? 
                    json['refreshToken'] as String? ?? '',
      userType: userType,
      firstName: userData['first_name'] as String? ?? 
                 userData['firstName'] as String? ?? 
                 userData['name'] as String?,
      lastName: userData['last_name'] as String? ?? 
                userData['lastName'] as String?,
      phone: userData['phone'] as String? ?? 
             userData['phone_number'] as String?,
    );
  }

  /// toJson
  ///
  /// Intent:
  /// - Convert UserModel to JSON format for storage or API requests.
  ///
  /// Inputs: None (uses instance properties).
  /// Outputs: Map String dynamic representing JSON data.
  /// Side effects: None.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'user_type': userType.name,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
    };
  }

  /// toDomain
  ///
  /// Intent:
  /// - Convert UserModel to domain User entity.
  /// - Bridges data layer and domain layer.
  ///
  /// Inputs: None (uses instance properties).
  /// Outputs: User domain entity.
  /// Side effects: None.
  User toDomain() {
    return User(
      id: id,
      email: email,
      accessToken: accessToken,
      refreshToken: refreshToken,
      userType: userType,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
    );
  }

  /// fromDomain
  ///
  /// Intent:
  /// - Create UserModel from domain User entity.
  /// - Enables conversion from domain to data layer.
  ///
  /// Inputs:
  /// - user: Domain User entity.
  ///
  /// Outputs: UserModel instance.
  /// Side effects: None.
  factory UserModel.fromDomain(User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      accessToken: user.accessToken,
      refreshToken: user.refreshToken,
      userType: user.userType,
      firstName: user.firstName,
      lastName: user.lastName,
      phone: user.phone,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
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
    return 'UserModel(id: $id, email: $email, userType: $userType)';
  }
}