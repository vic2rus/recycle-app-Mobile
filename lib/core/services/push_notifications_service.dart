import 'dart:io' show Platform;
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../entities/user.dart';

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
  bool _isReconciling = false;
  UserType Function()? _userTypeProvider;
  
  /// Reactive notifier that mirrors the current push enabled state for UI binding.
  final ValueNotifier<bool> pushEnabled = ValueNotifier<bool>(false);

  static const String _kPushEnabledKey = 'push_enabled';
  static const String _kPushTokenKey = 'push_token';
  static const String _kPushLastSyncKey = 'push_last_sync';

  PushNotificationsService(this._apiClient, this._prefs) {
    // Always start with toggle OFF; reconcile will set correct state after login
    pushEnabled.value = false;
  }

  /// Set a provider function to supply the current user type for endpoint routing
  void setUserTypeProvider(UserType Function() provider) {
    _userTypeProvider = provider;
  }

  /// Get appropriate push token endpoint based on user type
  String _getPushTokensEndpoint() {
    final userType = _userTypeProvider?.call() ?? UserType.customer;
    return userType == UserType.customer 
        ? ApiEndpoints.pushTokens 
        : ApiEndpoints.agentPushTokens;
  }

  /// Get appropriate push token delete endpoint based on user type
  String _getPushTokenDeleteEndpoint(String token) {
    final userType = _userTypeProvider?.call() ?? UserType.customer;
    return userType == UserType.customer 
        ? ApiEndpoints.pushTokenDelete(token) 
        : ApiEndpoints.agentPushTokenDelete(token);
  }

  bool get isEnabled => _prefs.getBool(_kPushEnabledKey) ?? false;
  String? get savedToken => _prefs.getString(_kPushTokenKey);

  /// Gets the current notification permission status without requesting permission.
  Future<PushPermissionStatus> getPermissionStatus() async {
    try {
      // Prefer OS-level permission status on Android to avoid false positives
      if (!kIsWeb && Platform.isAndroid) {
        final status = await Permission.notification.status;
        if (status.isGranted) {
          return PushPermissionStatus.granted;
        }
        if (status.isPermanentlyDenied) {
          return PushPermissionStatus.permanentlyDenied;
        }
        // For first-time or denied states, treat as not determined/denied
        return PushPermissionStatus.denied;
      }

      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      
      switch (settings.authorizationStatus) {
        case AuthorizationStatus.authorized:
          return PushPermissionStatus.granted;
        case AuthorizationStatus.provisional:
          return PushPermissionStatus.provisional;
        case AuthorizationStatus.denied:
          return PushPermissionStatus.denied;
        case AuthorizationStatus.notDetermined:
          return PushPermissionStatus.notDetermined;
      }
    } catch (e) {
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
      if (!kIsWeb && Platform.isAndroid) {
        final osRequest = await Permission.notification.request();
        
        if (osRequest.isGranted) {
          await requestPermissionAndRegisterIfNeeded();
          return PushPermissionStatus.granted;
        }
        if (osRequest.isPermanentlyDenied) {
          return PushPermissionStatus.permanentlyDenied;
        }
        return PushPermissionStatus.denied;
      } else {
        final settings = await FirebaseMessaging.instance.requestPermission();
        
        if (settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional) {
          await requestPermissionAndRegisterIfNeeded();
          return PushPermissionStatus.granted;
        } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
          return PushPermissionStatus.denied;
        } else {
          return PushPermissionStatus.denied;
        }
      }
    } catch (e) {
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
          return;
        }
      }

      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        // Ensure we register once token becomes available (Android and iOS)
        _listenForTokenRefreshOnce();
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

      await _apiClient.post(_getPushTokensEndpoint(), data: payload);

      await _prefs.setString(_kPushTokenKey, token);
      await _prefs.setBool(_kPushEnabledKey, true);
      pushEnabled.value = true;

      // Sync push status from profile to ensure toggle reflects server state
      try {
        await syncPushStatusFromProfile();
      } catch (e) {
        // Silently handle profile sync errors after registration
      }
    } catch (e) {
      // Silently handle registration errors
    }
  }

  /// Unregisters the device token on backend and disables push locally.
  Future<void> unregisterDeviceToken() async {
    try {
      final token = savedToken ?? await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        await _prefs.setBool(_kPushEnabledKey, false);
        return;
      }

      await _apiClient.delete(_getPushTokenDeleteEndpoint(token));
      await _prefs.remove(_kPushTokenKey);
      await _prefs.setBool(_kPushEnabledKey, false);
      pushEnabled.value = false;
    } catch (e) {
      // Silently handle unregister errors
    }
  }

  /// Get appropriate profile endpoint based on user type.
  String _getProfileEndpoint() {
    final userType = _userTypeProvider?.call() ?? UserType.customer;
    return userType == UserType.customer
        ? ApiEndpoints.customerProfile
        : ApiEndpoints.agentProfile;
  }

  /// Syncs push tokens from the user profile endpoint (customer or agent).
  /// IMPORTANT: This method ONLY updates savedToken from server; it does NOT change pushEnabled.
  /// Only reconcileWithServerAfterLogin() and manual toggle should change pushEnabled.
  Future<void> syncPushStatusFromProfile() async {
    try {
      final profile = await _apiClient.get(_getProfileEndpoint());
      
      final dataObj = profile['data'];

      if (dataObj is Map<String, dynamic>) {
        final prefsObj = dataObj['preferences'];
        Map<String, dynamic>? preferences;
        if (prefsObj is Map<String, dynamic>) {
          preferences = prefsObj;
        }

        Map<String, dynamic>? notifications;
        if (preferences != null) {
          final notifObj = preferences['notifications'];
          if (notifObj is Map<String, dynamic>) {
            notifications = notifObj;
          }
        }

        if (notifications != null) {
          final tokensObj = notifications['push_tokens'];
          
          if (tokensObj is List && tokensObj.isNotEmpty) {
            // Store the first server token for comparison (can be enhanced to match device token)
            final firstTokenObj = tokensObj.first;
            if (firstTokenObj is Map<String, dynamic>) {
              final serverToken = firstTokenObj['token'];
              
              if (serverToken is String && serverToken.isNotEmpty) {
                await _prefs.setString(_kPushTokenKey, serverToken);
              }
            }
          } else {
            // No tokens on server, clear local saved token
            await _prefs.remove(_kPushTokenKey);
          }
        }
      }

      await _prefs.setString(_kPushLastSyncKey, DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('PushNotificationsService: Profile sync failed: $e');
    }
  }

  /// Reconciles push notification state after login (called 15 seconds after login).
  /// - New users (no server token): PROMPTS for permission
  /// - Existing users (has server token): Silently checks and compares tokens
  Future<void> reconcileWithServerAfterLogin() async {
    // Guard: prevent concurrent execution
    if (_isReconciling) {
      return;
    }

    _isReconciling = true;

    try {
      // Step 1: Set toggle OFF
      await _prefs.setBool(_kPushEnabledKey, false);
      pushEnabled.value = false;

      // Step 2: Sync from server to get existing tokens (if any)
      try {
        await syncPushStatusFromProfile();
      } catch (e) {
        // Silently handle profile sync errors
      }

      // Step 3: Determine if new or existing user
      final hasServerToken = savedToken != null && savedToken!.isNotEmpty;

      if (!hasServerToken) {
        // NEW USER: Prompt for permission
        final settings = await FirebaseMessaging.instance.requestPermission();

        if (settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional) {
          // iOS APNS check
          if (!kIsWeb && Platform.isIOS) {
            final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken == null) {
              _listenForTokenRefreshOnce();
              return;
            }
          }

          // Get device token and register
          final token = await FirebaseMessaging.instance.getToken();
          if (token != null && token.isNotEmpty) {
            final platform = kIsWeb ? 'web' : (Platform.isIOS ? 'ios' : 'android');
            await _apiClient.post(_getPushTokensEndpoint(), data: {
              'token': token,
              'platform': platform,
            });

            await _prefs.setString(_kPushTokenKey, token);
            await _prefs.setBool(_kPushEnabledKey, true);
            pushEnabled.value = true;
          } else {
            _listenForTokenRefreshOnce();
          }
        }
      } else {
        // EXISTING USER: Silent check
        var permissionStatus = await getPermissionStatus();

        // Case A: Server has token but device lacks permission → request again
        if (permissionStatus != PushPermissionStatus.granted &&
            permissionStatus != PushPermissionStatus.provisional) {
          if (!kIsWeb && Platform.isAndroid) {
            final osReq = await Permission.notification.request();
            if (osReq.isGranted) {
              permissionStatus = PushPermissionStatus.granted;
            } else if (osReq.isPermanentlyDenied) {
              permissionStatus = PushPermissionStatus.permanentlyDenied;
            } else {
              permissionStatus = PushPermissionStatus.denied;
            }
          } else {
            final settings = await FirebaseMessaging.instance.requestPermission();
            if (settings.authorizationStatus == AuthorizationStatus.authorized ||
                settings.authorizationStatus == AuthorizationStatus.provisional) {
              permissionStatus = PushPermissionStatus.granted;
            } else {
              permissionStatus = PushPermissionStatus.denied;
            }
          }
        }

        if (permissionStatus == PushPermissionStatus.granted ||
            permissionStatus == PushPermissionStatus.provisional) {
          // iOS APNS check
          if (!kIsWeb && Platform.isIOS) {
            final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken == null) {
              _listenForTokenRefreshOnce();
              return;
            }
          }

          // Permission granted, get device token and compare
          final deviceToken = await FirebaseMessaging.instance.getToken();
          if (deviceToken == null || deviceToken.isEmpty) {
            _listenForTokenRefreshOnce();
            return;
          }

          if (deviceToken == savedToken) {
            // Same token: just enable toggle
            await _prefs.setBool(_kPushEnabledKey, true);
            pushEnabled.value = true;
          } else {
            // Different token: register new one
            final platform = kIsWeb ? 'web' : (Platform.isIOS ? 'ios' : 'android');
            await _apiClient.post(_getPushTokensEndpoint(), data: {
              'token': deviceToken,
              'platform': platform,
            });

            await _prefs.setString(_kPushTokenKey, deviceToken);
            await _prefs.setBool(_kPushEnabledKey, true);
            pushEnabled.value = true;
          }
        }
      }
    } catch (e) {
      // Silently handle reconcile errors
    } finally {
      _isReconciling = false;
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
        await _apiClient.post(_getPushTokensEndpoint(), data: payload);
        await _prefs.setString(_kPushTokenKey, token);
        await _prefs.setBool(_kPushEnabledKey, true);
        pushEnabled.value = true;
      } catch (e) {
        // Silently handle registration errors on token refresh
      } finally {
        // Cancel one-shot subscription to avoid duplicate registrations
        _tokenRefreshSub?.cancel();
        _tokenRefreshSub = null;
      }
    });
  }
}