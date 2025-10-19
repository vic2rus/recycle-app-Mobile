import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';

/// Handle local storage of authentication data using SharedPreferences.
abstract class AuthLocalDataSource {
  /// Save user data to local storage.
  Future<void> saveUser(UserModel user);

  /// Retrieve stored user data from local storage.
  Future<UserModel?> getUser();

  /// Remove all stored user data from local storage.
  Future<void> clearUser();

  /// Check if user data exists in local storage.
  Future<bool> hasUser();
}

/// - Concrete implementation of AuthLocalDataSource using SharedPreferences.
/// - Handles JSON serialization/deserialization for user data storage.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _prefs;
  static const String _userKey = 'auth_user';
  static const String _tokenKey = 'auth_token'; // For backward compatibility

  const AuthLocalDataSourceImpl(this._prefs);

  @override
  Future<void> saveUser(UserModel user) async {
    // Convert user to JSON
    final userJson = jsonEncode(user.toJson());
    
    // Save user JSON
    await _prefs.setString(_userKey, userJson);
    
    // Save token separately for backward compatibility
    await _prefs.setString(_tokenKey, user.accessToken);
  }

  @override
  Future<UserModel?> getUser() async {
    if (kDebugMode) {
      print('AuthLocalDataSource: Getting user from SharedPreferences...');
    }
    // Try to get user JSON first
    final userJson = _prefs.getString(_userKey);
    
    if (kDebugMode) {
      print('AuthLocalDataSource: userJson = ${userJson != null ? 'found' : 'null'}');
    }
    
    if (userJson != null) {
      // Parse user from JSON
      try {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        final user = UserModel.fromJson(userMap, UserType.customer);
        if (kDebugMode) {
          print('AuthLocalDataSource: Successfully parsed user, token length: ${user.accessToken.length}');
        }
        return user;
      } catch (e) {
        if (kDebugMode) {
          print('AuthLocalDataSource: Error parsing user data: $e');
        }
        // Clear corrupted data
        await clearUser();
        return null;
      }
    }
    
    // Fallback: check for legacy token
    final legacyToken = _prefs.getString(_tokenKey);
    
    if (kDebugMode) {
      print('AuthLocalDataSource: Legacy token = ${legacyToken != null ? 'found' : 'null'}');
    }
    
    if (legacyToken != null && legacyToken.isNotEmpty) {
      // Create minimal user with legacy token
      final minimalUser = UserModel(
        id: '',
        email: '',
        accessToken: legacyToken,
        refreshToken: '',
        userType: UserType.customer,
      );
      return minimalUser;
    }
    
    if (kDebugMode) {
      print('AuthLocalDataSource: No user data found');
    }
    return null;
  }

  @override
  Future<void> clearUser() async {
    await _prefs.remove(_userKey);
    await _prefs.remove(_tokenKey);
  }

  @override
  Future<bool> hasUser() async {
    final hasUserData = _prefs.containsKey(_userKey);
    final hasLegacyToken = _prefs.containsKey(_tokenKey);
    return hasUserData || hasLegacyToken;
  }
}