import 'dart:io' show Platform;
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';

/// Enum representing the permission status for push notifications.
enum PushPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  provisional,
  notDetermined,
}

/// Service that manages push notification permissions, device token registration,
/// unregistration, and syncing status from the user profile.
class PushNotificationsService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;
  StreamSubscription<String>? _tokenRefreshSub;

  static const String _kPushEnabledKey = 'push_enabled';
  static const String _kPushTokenKey = 'push_token';
  static const String _kPushLastSyncKey = 'push_last_sync';

  PushNotificationsService(this._apiClient, this._prefs);

  bool get isEnabled => _prefs.getBool(_kPushEnabledKey) ?? false;
  String? get savedToken => _prefs.getString(_kPushTokenKey);

  /// Gets the current notification permission status without requesting permission.
  Future<PushPermissionStatus> getPermissionStatus() async {
    try {
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      
      switch (settings.authorizationStatus) {
        case AuthorizationStatus.authorized:
          return PushPermissionStatus.granted;
        case AuthorizationStatus.provisional:
          return PushPermissionStatus.provisional;
        case AuthorizationStatus.denied:
          return PushPermissionStatus.permanentlyDenied;
        case AuthorizationStatus.notDetermined:
          return PushPermissionStatus.notDetermined;
      }
    } catch (e) {
      debugPrint('PushNotificationsService: Error getting permission status: $e');
      return PushPermissionStatus.denied;
    }
  }

  /// Requests permission with status check, returns true if granted, false if permanently denied.
  Future<PushPermissionStatus> requestPermissionWithStatusCheck() async {
    try {
      // Check current status first
      final currentStatus = await getPermissionStatus();
      
      // If already granted or provisional, proceed with registration
      if (currentStatus == PushPermissionStatus.granted || 
          currentStatus == PushPermissionStatus.provisional) {
        await requestPermissionAndRegisterIfNeeded();
        return PushPermissionStatus.granted;
      }
      
      // If permanently denied, return that status
      if (currentStatus == PushPermissionStatus.permanentlyDenied) {
        return PushPermissionStatus.permanentlyDenied;
      }
      
      // Otherwise, request permission
      final settings = await FirebaseMessaging.instance.requestPermission();
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        await requestPermissionAndRegisterIfNeeded();
        return PushPermissionStatus.granted;
      } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return PushPermissionStatus.permanentlyDenied;
      } else {
        return PushPermissionStatus.denied;
      }
    } catch (e) {
      debugPrint('PushNotificationsService: Error requesting permission: $e');
      return PushPermissionStatus.denied;
    }
  }

  /// Requests notification permission and registers the device token with backend if needed.
  Future<void> requestPermissionAndRegisterIfNeeded() async {
    try {
      await FirebaseMessaging.instance.requestPermission();
      // iOS-specific foreground presentation options
      if (!kIsWeb && Platform.isIOS) {
        await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
        // Gate registration until APNS token is available (real device only)
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          // Listen once for token refresh; registration will be attempted when FCM token becomes available
          _listenForTokenRefreshOnce();
          debugPrint('PushNotificationsService: APNS token not set; waiting for token refresh.');
          return;
        }
      }

      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        debugPrint('PushNotificationsService: No FCM token available');
        return;
      }

      // If already registered and enabled, skip.
      if (savedToken == token && isEnabled) {
        return;
      }

      final platform = kIsWeb ? 'web' : (Platform.isIOS ? 'ios' : 'android');
      final payload = {
        'token': token,
        'platform': platform,
      };

      await _apiClient.post(ApiEndpoints.pushTokens, data: payload);

      await _prefs.setString(_kPushTokenKey, token);
      await _prefs.setBool(_kPushEnabledKey, true);
      debugPrint('PushNotificationsService: Registered token and enabled push');

      // Sync push status from profile to ensure toggle reflects server state
      try {
        await syncPushStatusFromProfile();
      } catch (e) {
        debugPrint('PushNotificationsService: Profile sync after registration failed: $e');
      }
    } catch (e) {
      debugPrint('PushNotificationsService: Registration failed: $e');
    }
  }

  /// Unregisters the device token on backend and disables push locally.
  Future<void> unregisterDeviceToken() async {
    try {
      final token = savedToken ?? await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        await _prefs.setBool(_kPushEnabledKey, false);
        debugPrint('PushNotificationsService: No token to unregister; disabled locally');
        return;
      }

      await _apiClient.delete(ApiEndpoints.pushTokenDelete(token));
      await _prefs.remove(_kPushTokenKey);
      await _prefs.setBool(_kPushEnabledKey, false);
      debugPrint('PushNotificationsService: Unregistered token and disabled push');
    } catch (e) {
      debugPrint('PushNotificationsService: Unregister failed: $e');
    }
  }

  /// Syncs the push status from the `/v1/customer/profile` endpoint and updates local state.
  Future<void> syncPushStatusFromProfile() async {
    try {
      final profile = await _apiClient.get(ApiEndpoints.customerProfile);
      final dataObj = profile['data'];

      // Default to current enabled state; adjust based on profile
      bool pushActive = isEnabled;

      if (dataObj is Map<String, dynamic>) {
        final prefsObj = dataObj['preferences'];
        Map<String, dynamic>? preferences;
        if (prefsObj is Map<String, dynamic>) {
          preferences = prefsObj;
        } else {
          debugPrint('PushNotificationsService: preferences is not a Map. type=${prefsObj.runtimeType}');
        }

        Map<String, dynamic>? notifications;
        if (preferences != null) {
          final notifObj = preferences['notifications'];
          if (notifObj is Map<String, dynamic>) {
            notifications = notifObj;
          } else {
            debugPrint('PushNotificationsService: notifications is not a Map. type=${notifObj.runtimeType}');
          }
        }

        if (notifications != null) {
          final pushFlag = notifications['push'];
          if (pushFlag is bool) {
            pushActive = pushFlag;
          }

          final tokensObj = notifications['push_tokens'];
          if (tokensObj is List) {
            // Attempt to match and persist only the local device token
            final localToken = savedToken ?? await FirebaseMessaging.instance.getToken();
            String? matchingToken;
            for (final item in tokensObj) {
              if (item is Map<String, dynamic>) {
                final serverToken = item['token'];
                if (serverToken is String && localToken != null && serverToken == localToken) {
                  matchingToken = serverToken;
                  break;
                }
              }
            }

            if (matchingToken != null && matchingToken.isNotEmpty) {
              await _prefs.setString(_kPushTokenKey, matchingToken);
            }

            // If push flag not provided, infer from whether any tokens exist
            if (pushFlag is! bool) {
              pushActive = tokensObj.isNotEmpty;
            }
          }
        }
      } else {
        debugPrint('PushNotificationsService: profile.data is not a Map. type=${dataObj.runtimeType}');
      }

      await _prefs.setBool(_kPushEnabledKey, pushActive);
      await _prefs.setString(_kPushLastSyncKey, DateTime.now().toIso8601String());
      debugPrint('PushNotificationsService: Synced push status from profile: $pushActive');
    } catch (e) {
      debugPrint('PushNotificationsService: Profile sync failed: $e');
    }
  }

  /// Convenience to toggle based on UI interaction.
  Future<void> setEnabled(bool enabled) async {
    if (enabled) {
      await requestPermissionAndRegisterIfNeeded();
    } else {
      await unregisterDeviceToken();
    }
  }

  void _listenForTokenRefreshOnce() {
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      try {
        if (token.isEmpty) return;
        if (savedToken == token && isEnabled) {
          return;
        }
        final platform = kIsWeb ? 'web' : (Platform.isIOS ? 'ios' : 'android');
        final payload = {
          'token': token,
          'platform': platform,
        };
        await _apiClient.post(ApiEndpoints.pushTokens, data: payload);
        await _prefs.setString(_kPushTokenKey, token);
        await _prefs.setBool(_kPushEnabledKey, true);
        debugPrint('PushNotificationsService: Registered token after refresh.');
      } catch (e) {
        debugPrint('PushNotificationsService: Registration on token refresh failed: $e');
      } finally {
        // Cancel one-shot subscription to avoid duplicate registrations
        _tokenRefreshSub?.cancel();
        _tokenRefreshSub = null;
      }
    });
  }
}