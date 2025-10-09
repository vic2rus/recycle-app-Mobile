import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';
import '../models/user_model.dart';

/// AuthLocalDataSource
///
/// Intent:
/// - Handle local storage of authentication data using SharedPreferences.
/// - Provides methods for storing, retrieving, and clearing user data.
/// - Abstracts local storage implementation from repository layer.
///
/// Inputs: SharedPreferences instance for local storage.
/// Outputs: Data source instance for local authentication operations.
/// Side effects: None (constructor only).
abstract class AuthLocalDataSource {
  /// saveUser
  ///
  /// Intent:
  /// - Store authenticated user data locally.
  /// - Persists user information and tokens for app sessions.
  ///
  /// Inputs:
  /// - user: UserModel to store locally.
  ///
  /// Outputs: Future void indicating completion.
  /// Side effects: Writes user data to SharedPreferences.
  Future<void> saveUser(UserModel user);

  /// getUser
  ///
  /// Intent:
  /// - Retrieve stored user data from local storage.
  /// - Returns null if no user data is found.
  ///
  /// Inputs: None.
  /// Outputs: Future UserModel? - Stored user or null.
  /// Side effects: Reads from SharedPreferences.
  Future<UserModel?> getUser();

  /// clearUser
  ///
  /// Intent:
  /// - Remove all stored user data from local storage.
  /// - Used during logout operations.
  ///
  /// Inputs: None.
  /// Outputs: Future void indicating completion.
  /// Side effects: Removes user data from SharedPreferences.
  Future<void> clearUser();

  /// hasUser
  ///
  /// Intent:
  /// - Check if user data exists in local storage.
  /// - Quick authentication status check.
  ///
  /// Inputs: None.
  /// Outputs: Future bool indicating presence of user data.
  /// Side effects: Reads from SharedPreferences.
  Future<bool> hasUser();
}

/// AuthLocalDataSourceImpl
///
/// Intent:
/// - Concrete implementation of AuthLocalDataSource using SharedPreferences.
/// - Handles JSON serialization/deserialization for user data storage.
///
/// Inputs: SharedPreferences instance for storage operations.
/// Outputs: Implementation of local authentication data source.
/// Side effects: None (constructor only).
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _prefs;
  static const String _userKey = 'auth_user';
  static const String _tokenKey = 'auth_token'; // For backward compatibility

  const AuthLocalDataSourceImpl(this._prefs);

  @override
  Future<void> saveUser(UserModel user) async {
    final userJson = json.encode(user.toJson());
    await _prefs.setString(_userKey, userJson);
    
    // Also save token separately for backward compatibility with existing code
    await _prefs.setString(_tokenKey, user.accessToken);
  }

  @override
  Future<UserModel?> getUser() async {
    final userJson = _prefs.getString(_userKey);
    if (userJson == null) return null;

    try {
      final userMap = json.decode(userJson) as Map<String, dynamic>;
      
      // Determine user type from stored data
      final userTypeString = userMap['user_type'] as String?;
      UserType userType = UserType.customer; // Default
      
      if (userTypeString != null) {
        switch (userTypeString) {
          case 'customer':
            userType = UserType.customer;
            break;
          case 'agent':
            userType = UserType.agent;
            break;
          case 'admin':
            userType = UserType.admin;
            break;
        }
      }
      
      return UserModel.fromJson(userMap, userType);
    } catch (e) {
      // If parsing fails, clear corrupted data
      await clearUser();
      return null;
    }
  }

  @override
  Future<void> clearUser() async {
    await _prefs.remove(_userKey);
    await _prefs.remove(_tokenKey); // Also clear legacy token
  }

  @override
  Future<bool> hasUser() async {
    return _prefs.containsKey(_userKey);
  }
}