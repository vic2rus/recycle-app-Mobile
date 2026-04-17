import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../entities/user.dart';

/// Service for managing biometric authentication including availability checks,
/// enrollment validation, credential storage, and user type validation.
class BiometricService {
  final LocalAuthentication _localAuth;
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  static const String _kBiometricEnabledKey = 'biometric_enabled';
  static const String _kBiometricLastValidatedKey = 'biometric_last_validated';

  // SecureStorage keys — email, userType, and refreshToken all stored encrypted
  static const String _kBiometricRefreshTokenKey = 'biometric_refresh_token';
  static const String _kBiometricEmailSecureKey = 'biometric_email_secure';
  static const String _kBiometricUserTypeSecureKey = 'biometric_user_type_secure';

  // Legacy SharedPreferences keys — retained only for migrate-on-read
  static const String _kBiometricEmailKey = 'biometric_email';
  static const String _kBiometricUserTypeKey = 'biometric_user_type';

  BiometricService(this._localAuth, this._prefs, this._secureStorage);

  /// Check if the device supports biometric authentication.
  Future<bool> isAvailable() async {
    try {
      final bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();
      return canCheckBiometrics && isDeviceSupported;
    } catch (e) {
      debugPrint('BiometricService: Error checking availability: $e');
      return false;
    }
  }

  /// Check if biometrics are enrolled on the device.
  Future<bool> isEnrolled() async {
    try {
      final List<BiometricType> availableBiometrics = 
          await _localAuth.getAvailableBiometrics();
      return availableBiometrics.isNotEmpty;
    } catch (e) {
      debugPrint('BiometricService: Error checking enrollment: $e');
      return false;
    }
  }

  /// Get the primary biometric type available on the device.
  Future<BiometricType?> getBiometricType() async {
    try {
      final List<BiometricType> availableBiometrics = 
          await _localAuth.getAvailableBiometrics();
      
      if (availableBiometrics.isEmpty) {
        return null;
      }

      // Check for Face ID/Face recognition first (iOS/Android)
      if (availableBiometrics.contains(BiometricType.face)) {
        return BiometricType.face;
      }

      // Check for fingerprint
      if (availableBiometrics.contains(BiometricType.fingerprint)) {
        return BiometricType.fingerprint;
      }

      // Check for iris
      if (availableBiometrics.contains(BiometricType.iris)) {
        return BiometricType.iris;
      }

      // Default to fingerprint if available
      return availableBiometrics.first;
    } catch (e) {
      debugPrint('BiometricService: Error getting biometric type: $e');
      return null;
    }
  }

  /// Check if biometric authentication is currently enabled by the user.
  bool isEnabled() {
    return _prefs.getBool(_kBiometricEnabledKey) ?? false;
  }

  /// Perform biometric authentication.
  Future<bool> authenticate({
    String reason = 'Please authenticate to access your account',
  }) async {
    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      return didAuthenticate;
    } on PlatformException catch (e) {
      debugPrint('BiometricService: Authentication error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('BiometricService: Unexpected authentication error: $e');
      return false;
    }
  }

  /// Save biometric credentials (email + user type + refresh token).
  /// All three credential fields are stored in FlutterSecureStorage (Keystore-backed).
  Future<void> saveCredentials({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) async {
    // All sensitive credential fields go to secure storage
    await _secureStorage.write(key: _kBiometricEmailSecureKey, value: email);
    await _secureStorage.write(key: _kBiometricUserTypeSecureKey, value: userType.name);
    await _secureStorage.write(key: _kBiometricRefreshTokenKey, value: refreshToken);

    // Enabled flag stays in SharedPreferences (non-sensitive boolean)
    await _prefs.setBool(_kBiometricEnabledKey, true);
    // Timestamp stored in secure storage — prevents spoofing on rooted devices
    await _secureStorage.write(
      key: _kBiometricLastValidatedKey,
      value: DateTime.now().millisecondsSinceEpoch.toString(),
    );

    // Clear any legacy plaintext values left by older app versions
    await _prefs.remove(_kBiometricEmailKey);
    await _prefs.remove(_kBiometricUserTypeKey);
  }

  /// Get stored biometric credentials including refresh token.
  ///
  /// Reads from FlutterSecureStorage. If not found there, falls back to the
  /// legacy SharedPreferences keys and migrates them to secure storage on the
  /// spot, clearing the plaintext originals. Returns null if no credentials exist.
  Future<({String? email, UserType? userType, String? refreshToken})?> getStoredCredentials() async {
    // Primary path: read from secure storage
    String? email = await _secureStorage.read(key: _kBiometricEmailSecureKey);
    String? userTypeStr = await _secureStorage.read(key: _kBiometricUserTypeSecureKey);
    final refreshToken = await _secureStorage.read(key: _kBiometricRefreshTokenKey);

    // Migration path: existing users stored email/userType in SharedPreferences
    if ((email == null || userTypeStr == null) && refreshToken != null) {
      final legacyEmail = _prefs.getString(_kBiometricEmailKey);
      final legacyUserType = _prefs.getString(_kBiometricUserTypeKey);

      if (legacyEmail != null && legacyUserType != null) {
        // Migrate to secure storage and erase legacy plaintext entries
        await _secureStorage.write(key: _kBiometricEmailSecureKey, value: legacyEmail);
        await _secureStorage.write(key: _kBiometricUserTypeSecureKey, value: legacyUserType);
        await _prefs.remove(_kBiometricEmailKey);
        await _prefs.remove(_kBiometricUserTypeKey);
        email = legacyEmail;
        userTypeStr = legacyUserType;
      }
    }

    if (email == null || userTypeStr == null || refreshToken == null) {
      return null;
    }

    UserType? userType;
    if (userTypeStr == 'customer') {
      userType = UserType.customer;
    } else if (userTypeStr == 'agent') {
      userType = UserType.agent;
    }

    if (userType == null) {
      return null;
    }

    return (email: email, userType: userType, refreshToken: refreshToken);
  }

  /// Validate that the stored user credentials match the current login details.
  /// If mismatch (email, userType, or refreshToken), clears all biometric data.
  Future<bool> validateSavedCredentials({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) async {
    final credentials = await getStoredCredentials();
    
    if (credentials == null) {
      // No stored credentials, validation passes (nothing to invalidate)
      return true;
    }

    // Check if any credential component mismatches
    final bool emailMismatch = credentials.email != email;
    final bool userTypeMismatch = credentials.userType != userType;
    final bool tokenMismatch = credentials.refreshToken != refreshToken;

    if (emailMismatch || userTypeMismatch || tokenMismatch) {
      // Mismatch detected - clear all biometric data
      await clearCredentials();
      return false;
    }

    return true;
  }

  /// Clear all biometric credentials and disable biometric authentication.
  /// Deletes from both secure storage (current) and SharedPreferences (legacy).
  Future<void> clearCredentials() async {
    // Clear secure storage credential fields
    await _secureStorage.delete(key: _kBiometricEmailSecureKey);
    await _secureStorage.delete(key: _kBiometricUserTypeSecureKey);
    await _secureStorage.delete(key: _kBiometricRefreshTokenKey);

    // Clear any legacy plaintext remnants
    await _prefs.remove(_kBiometricEmailKey);
    await _prefs.remove(_kBiometricUserTypeKey);

    // Clear session state
    await _prefs.setBool(_kBiometricEnabledKey, false);
    await _secureStorage.delete(key: _kBiometricLastValidatedKey);
  }

  /// Check if biometric credentials need re-validation (30 days expired).
  Future<bool> needsRevalidation() async {
    final lastValidatedStr = await _secureStorage.read(key: _kBiometricLastValidatedKey);

    if (lastValidatedStr == null) return true;

    final lastValidated = int.tryParse(lastValidatedStr);
    if (lastValidated == null) return true;

    final lastValidatedDate = DateTime.fromMillisecondsSinceEpoch(lastValidated);
    final daysSinceValidation = DateTime.now().difference(lastValidatedDate).inDays;

    return daysSinceValidation >= 30;
  }

  /// Update the last validated timestamp.
  Future<void> updateLastValidated() async {
    await _secureStorage.write(
      key: _kBiometricLastValidatedKey,
      value: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  /// Enable biometric authentication after successful authentication.
  /// This should be called after user authenticates and agrees to enable biometric.
  Future<bool> enableBiometric({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) async {
    // First authenticate to verify biometric works
    final authenticated = await authenticate(
      reason: 'Authenticate to enable biometric login',
    );

    if (!authenticated) {
      return false;
    }

    // Save credentials including refresh token
    await saveCredentials(email: email, userType: userType, refreshToken: refreshToken);
    
    return true;
  }

  /// Disable biometric authentication.
  Future<void> disableBiometric() async {
    await clearCredentials();
  }

  /// Request biometric permission silently (for auto-request 5s after login).
  /// This doesn't actually authenticate, just checks if it's available.
  Future<void> requestPermissionSilently() async {
    try {
      // Just check availability - doesn't trigger biometric prompt
      await isAvailable();
      await isEnrolled();
    } catch (e) {
      // Silently fail
    }
  }

  /// Get user-friendly biometric type name.
  Future<String> getBiometricTypeName() async {
    final type = await getBiometricType();
    
    if (type == null) {
      return 'Biometric';
    }
    
    if (type == BiometricType.face) {
      return Platform.isIOS ? 'Face ID' : 'Face Recognition';
    } else if (type == BiometricType.fingerprint) {
      return Platform.isIOS ? 'Touch ID' : 'Fingerprint';
    } else if (type == BiometricType.iris) {
      return 'Iris Recognition';
    }
    
    return 'Biometric';
  }

  /// Check if device has Face ID (iOS) or Face Recognition (Android).
  Future<bool> hasFaceId() async {
    final type = await getBiometricType();
    return type == BiometricType.face;
  }

  /// Stop any ongoing biometric authentication.
  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (e) {
      debugPrint('BiometricService: Error stopping authentication: $e');
    }
  }
}

