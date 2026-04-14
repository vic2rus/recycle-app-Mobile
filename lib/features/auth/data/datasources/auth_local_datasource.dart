import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';

/// Handle local storage of authentication data.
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

/// Stores auth tokens in FlutterSecureStorage (Keystore-backed) and
/// non-sensitive profile fields in SharedPreferences.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  // SharedPreferences keys (non-sensitive profile data only)
  static const String _userProfileKey = 'auth_user_profile';

  // SecureStorage keys (token material)
  static const String _accessTokenKey = 'auth_access_token';
  static const String _refreshTokenKey = 'auth_refresh_token';

  // Legacy keys retained for migration-on-read
  static const String _legacyUserKey = 'auth_user';
  static const String _legacyTokenKey = 'auth_token';

  const AuthLocalDataSourceImpl(this._prefs, this._secureStorage);

  @override
  Future<void> saveUser(UserModel user) async {
    // Store tokens in secure storage
    await _secureStorage.write(key: _accessTokenKey, value: user.accessToken);
    await _secureStorage.write(key: _refreshTokenKey, value: user.refreshToken);

    // Store non-sensitive profile fields in SharedPreferences
    final profileJson = jsonEncode(_profileFields(user));
    await _prefs.setString(_userProfileKey, profileJson);

    // Remove legacy plaintext token entries if they exist
    await _prefs.remove(_legacyUserKey);
    await _prefs.remove(_legacyTokenKey);
  }

  @override
  Future<UserModel?> getUser() async {
    final accessToken = await _secureStorage.read(key: _accessTokenKey);
    final refreshToken = await _secureStorage.read(key: _refreshTokenKey);

    if (accessToken != null && accessToken.isNotEmpty) {
      // Reconstruct user from secure tokens + profile prefs
      final profileJson = _prefs.getString(_userProfileKey);
      final profile = profileJson != null
          ? jsonDecode(profileJson) as Map<String, dynamic>
          : <String, dynamic>{};

      return UserModel.fromJson({
        ...profile,
        'access_token': accessToken,
        'refresh_token': refreshToken ?? '',
      }, _parseUserType(profile['user_type'] as String?));
    }

    // Migrate legacy plaintext data to secure storage on first read
    return _migrateLegacyData();
  }

  @override
  Future<void> clearUser() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _prefs.remove(_userProfileKey);
    // Also clear any remaining legacy keys
    await _prefs.remove(_legacyUserKey);
    await _prefs.remove(_legacyTokenKey);
  }

  @override
  Future<bool> hasUser() async {
    final token = await _secureStorage.read(key: _accessTokenKey);
    if (token != null && token.isNotEmpty) return true;
    // Also check for unmigrated legacy data
    return _prefs.containsKey(_legacyUserKey) || _prefs.containsKey(_legacyTokenKey);
  }

  /// Returns only non-sensitive profile fields safe to store unencrypted.
  Map<String, dynamic> _profileFields(UserModel user) {
    final full = Map<String, dynamic>.from(user.toJson());
    full.remove('access_token');
    full.remove('refresh_token');
    return full;
  }

  /// Migrates plaintext token data written by older app versions to secure storage.
  Future<UserModel?> _migrateLegacyData() async {
    final legacyJson = _prefs.getString(_legacyUserKey);
    if (legacyJson != null) {
      try {
        final map = jsonDecode(legacyJson) as Map<String, dynamic>;
        final userType = _parseUserType(map['user_type'] as String?);
        final user = UserModel.fromJson(map, userType);
        // Re-save through secure path, which also clears the legacy keys
        await saveUser(user);
        return user;
      } catch (_) {
        await clearUser();
        return null;
      }
    }

    final legacyToken = _prefs.getString(_legacyTokenKey);
    if (legacyToken != null && legacyToken.isNotEmpty) {
      final user = UserModel(
        id: '',
        email: '',
        accessToken: legacyToken,
        refreshToken: '',
        userType: UserType.customer,
      );
      await saveUser(user);
      return user;
    }

    return null;
  }

  UserType _parseUserType(String? value) {
    if (value == 'agent') return UserType.agent;
    return UserType.customer;
  }
}