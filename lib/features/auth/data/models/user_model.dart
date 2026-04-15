import 'package:recycler_app_mobile/core/entities/user.dart';

/// Data model for user API responses with JSON deserialization.
class UserModel {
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
  /// ISO8601 timestamp if the account has a pending deletion, null otherwise.
  final DateTime? deletionScheduledAt;

  const UserModel({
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

  /// Create UserModel from API JSON response with different response structures.
  factory UserModel.fromJson(Map<String, dynamic> json, UserType fallbackType) {
    // Handle nested response structure with 'data' object
    final responseData = json['data'] as Map<String, dynamic>? ?? json;

    // Handle nested user data structure within the data object
    final userData = responseData['user'] as Map<String, dynamic>? ?? responseData;

    // Infer user type from payload: abilities or explicit user_type
    UserType? inferredType;

    final abilities = responseData['abilities'];
    if (abilities is List) {
      final abilitiesLower = abilities.map((e) => e.toString().toLowerCase()).toList();
      if (abilitiesLower.contains('agent')) {
        inferredType = UserType.agent;
      } else if (abilitiesLower.contains('customer')) {
        inferredType = UserType.customer;
      }
    }

    final typeValue = (userData['user_type'] ??
        userData['userType'] ??
        responseData['user_type'] ??
        responseData['userType'] ??
        userData['type'] ??
        responseData['type'])?.toString();

    if (typeValue != null) {
      switch (typeValue.toLowerCase()) {
        case 'agent':
          inferredType = UserType.agent;
          break;
        case 'customer':
          inferredType = UserType.customer;
          break;
      }
    }

    final resolvedType = inferredType ?? fallbackType;

    return UserModel(
      id: userData['id']?.toString() ?? userData['_id']?.toString() ?? '',
      email: userData['email'] as String? ?? '',
      accessToken: responseData['access_token'] as String? ??
          responseData['accessToken'] as String? ??
          responseData['token'] as String? ??
          json['access_token'] as String? ??
          json['accessToken'] as String? ??
          json['token'] as String? ?? '',
      refreshToken: responseData['refresh_token'] as String? ??
          responseData['refreshToken'] as String? ??
          json['refresh_token'] as String? ??
          json['refreshToken'] as String? ?? '',
      userType: resolvedType,
      firstName: userData['first_name'] as String? ??
          userData['firstName'] as String? ??
          userData['name'] as String?,
      lastName: userData['last_name'] as String? ??
          userData['lastName'] as String?,
      phone: userData['phone'] as String? ??
          userData['phone_number'] as String?,
      avatarUrl: userData['avatar_url'] as String? ??
          userData['avatarUrl'] as String? ??
          userData['avatar'] as String?,
      gender: userData['gender'] as String?,
      deletionScheduledAt: _parseDate(
        userData['deletion_scheduled_at'] ?? userData['deletionScheduledAt'],
      ),
    );
  }

  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    try {
      return DateTime.parse(raw.toString()).toLocal();
    } catch (_) {
      return null;
    }
  }

  /// Convert UserModel to JSON format for storage or API requests.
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
      'avatar_url': avatarUrl,
      'gender': gender,
      'deletion_scheduled_at': deletionScheduledAt?.toIso8601String(),
    };
  }

  /// Convert UserModel to domain User entity.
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
      avatarUrl: avatarUrl,
      gender: gender,
      deletionScheduledAt: deletionScheduledAt,
    );
  }

  /// Create UserModel from domain User entity.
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
      avatarUrl: user.avatarUrl,
      gender: user.gender,
      deletionScheduledAt: user.deletionScheduledAt,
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
    return 'UserModel(id: $id, email: $email, userType: $userType)';
  }
}