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
      debugPrint('PushNotificationsService: Error getting permission status: $e');
      return PushPermissionStatus.denied;
    }
  }

  /// Requests permission with status check, returns true if granted, false if permanently denied.
  Future<PushPermissionStatus> requestPermissionWithStatusCheck() async {
    debugPrint('PushNotificationsService: 🔐 Starting permission request with status check...');
    
    try {
      // Check current status first
      debugPrint('PushNotificationsService: → Checking current permission status...');
      final currentStatus = await getPermissionStatus();
      debugPrint('PushNotificationsService: ✓ Current status: $currentStatus');
      
      // If already granted or provisional, proceed with registration
      if (currentStatus == PushPermissionStatus.granted || 
          currentStatus == PushPermissionStatus.provisional) {
        debugPrint('PushNotificationsService: ✓ Permission already granted/provisional, proceeding with registration...');
        await requestPermissionAndRegisterIfNeeded();
        return PushPermissionStatus.granted;
      }
      
      // If permanently denied, return that status
      if (currentStatus == PushPermissionStatus.permanentlyDenied) {
        debugPrint('PushNotificationsService: ⊗ Permission permanently denied, cannot proceed');
        return PushPermissionStatus.permanentlyDenied;
      }
      
      // Otherwise, request permission
      debugPrint('PushNotificationsService: → Permission not granted, requesting now...');
      
      if (!kIsWeb && Platform.isAndroid) {
        debugPrint('PushNotificationsService: → Using Android permission handler...');
        final osRequest = await Permission.notification.request();
        debugPrint('PushNotificationsService: ✓ Android permission result: $osRequest');
        
        if (osRequest.isGranted) {
          debugPrint('PushNotificationsService: ✓ Android permission granted, proceeding with registration...');
          await requestPermissionAndRegisterIfNeeded();
          return PushPermissionStatus.granted;
        }
        if (osRequest.isPermanentlyDenied) {
          debugPrint('PushNotificationsService: ⊗ Android permission permanently denied');
          return PushPermissionStatus.permanentlyDenied;
        }
        debugPrint('PushNotificationsService: ⊗ Android permission denied');
        return PushPermissionStatus.denied;
      } else {
        debugPrint('PushNotificationsService: → Using Firebase messaging permission request...');
        final settings = await FirebaseMessaging.instance.requestPermission();
        debugPrint('PushNotificationsService: ✓ Firebase permission result: ${settings.authorizationStatus}');
        
        if (settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional) {
          debugPrint('PushNotificationsService: ✓ Firebase permission granted, proceeding with registration...');
          await requestPermissionAndRegisterIfNeeded();
          return PushPermissionStatus.granted;
        } else if (settings.authorizationStatus == AuthorizationStatus.denied) {
          debugPrint('PushNotificationsService: ⊗ Firebase permission denied');
          return PushPermissionStatus.denied;
        } else {
          debugPrint('PushNotificationsService: ⊗ Firebase permission not determined/denied');
          return PushPermissionStatus.denied;
        }
      }
    } catch (e) {
      debugPrint('PushNotificationsService: ✗ Error requesting permission: $e');
      return PushPermissionStatus.denied;
    }
  }

  /// Requests notification permission and registers the device token with backend if needed.
  Future<void> requestPermissionAndRegisterIfNeeded() async {
    debugPrint('PushNotificationsService: 🔧 Starting permission request and registration...');
    
    try {
      debugPrint('PushNotificationsService: → Requesting Firebase permission...');
      await FirebaseMessaging.instance.requestPermission();
      debugPrint('PushNotificationsService: ✓ Firebase permission request completed');
      
      // iOS-specific foreground presentation options
      if (!kIsWeb && Platform.isIOS) {
        debugPrint('PushNotificationsService: → Setting iOS foreground presentation options...');
        await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
        debugPrint('PushNotificationsService: ✓ iOS presentation options set');
        
        // Gate registration until APNS token is available (real device only)
        debugPrint('PushNotificationsService: → Checking APNS token availability...');
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          // Listen once for token refresh; registration will be attempted when FCM token becomes available
          debugPrint('PushNotificationsService: ⚠️ APNS token not available, setting up token refresh listener...');
          _listenForTokenRefreshOnce();
          debugPrint('PushNotificationsService: ⏳ Waiting for APNS token via refresh listener');
          return;
        }
        debugPrint('PushNotificationsService: ✓ APNS token available: ${apnsToken.substring(0, 20)}...');
      }

      debugPrint('PushNotificationsService: → Getting FCM token...');
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        debugPrint('PushNotificationsService: ⚠️ No FCM token available immediately after permission grant');
        debugPrint('PushNotificationsService: → Setting up token refresh listener for delayed token...');
        // Ensure we register once token becomes available (Android and iOS)
        _listenForTokenRefreshOnce();
        debugPrint('PushNotificationsService: ⏳ Waiting for FCM token via refresh listener');
        return;
      }

      debugPrint('PushNotificationsService: ✓ FCM token obtained: ${token.substring(0, 20)}...');

      // If already registered and enabled, skip.
      if (savedToken == token && isEnabled) {
        debugPrint('PushNotificationsService: ✓ Token already registered and enabled, skipping registration');
        return;
      }

      debugPrint('PushNotificationsService: → Registering token with backend...');
      final platform = kIsWeb ? 'web' : (Platform.isIOS ? 'ios' : 'android');
      debugPrint('PushNotificationsService:   Platform: $platform');
      debugPrint('PushNotificationsService:   Token: ${token.substring(0, 20)}...');
      
      final payload = {
        'token': token,
        'platform': platform,
      };

      await _apiClient.post(_getPushTokensEndpoint(), data: payload);
      debugPrint('PushNotificationsService: ✓ Token registered with backend successfully');

      await _prefs.setString(_kPushTokenKey, token);
      await _prefs.setBool(_kPushEnabledKey, true);
      pushEnabled.value = true;
      debugPrint('PushNotificationsService: ✓ Local state updated: pushEnabled = true');

      // Sync push status from profile to ensure toggle reflects server state
      debugPrint('PushNotificationsService: → Syncing profile after registration...');
      try {
        await syncPushStatusFromProfile();
        debugPrint('PushNotificationsService: ✓ Profile sync after registration completed');
      } catch (e) {
        debugPrint('PushNotificationsService: ⚠️ Profile sync after registration failed: $e');
      }
    } catch (e) {
      debugPrint('PushNotificationsService: ✗ Registration failed: $e');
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

      await _apiClient.delete(_getPushTokenDeleteEndpoint(token));
      await _prefs.remove(_kPushTokenKey);
      await _prefs.setBool(_kPushEnabledKey, false);
      pushEnabled.value = false;
      debugPrint('PushNotificationsService: Unregistered token and disabled push');
    } catch (e) {
      debugPrint('PushNotificationsService: Unregister failed: $e');
    }
  }

  /// Syncs push tokens from the `/v1/customer/profile` endpoint.
  /// IMPORTANT: This method ONLY updates savedToken from server; it does NOT change pushEnabled.
  /// Only reconcileWithServerAfterLogin() and manual toggle should change pushEnabled.
  Future<void> syncPushStatusFromProfile() async {
    debugPrint('PushNotificationsService: 🔄 Starting profile sync...');
    debugPrint('PushNotificationsService:   Current local token: ${savedToken?.substring(0, 20) ?? "null"}...');
    debugPrint('PushNotificationsService:   Current pushEnabled: ${pushEnabled.value}');
    
    try {
      final profile = await _apiClient.get(ApiEndpoints.customerProfile);
      debugPrint('PushNotificationsService: ✓ Profile API call successful');
      
      final dataObj = profile['data'];

      if (dataObj is Map<String, dynamic>) {
        final prefsObj = dataObj['preferences'];
        Map<String, dynamic>? preferences;
        if (prefsObj is Map<String, dynamic>) {
          preferences = prefsObj;
          debugPrint('PushNotificationsService: ✓ Found preferences object');
        } else {
          debugPrint('PushNotificationsService: ⚠️ preferences is not a Map. type=${prefsObj.runtimeType}');
        }

        Map<String, dynamic>? notifications;
        if (preferences != null) {
          final notifObj = preferences['notifications'];
          if (notifObj is Map<String, dynamic>) {
            notifications = notifObj;
            debugPrint('PushNotificationsService: ✓ Found notifications object');
          } else {
            debugPrint('PushNotificationsService: ⚠️ notifications is not a Map. type=${notifObj.runtimeType}');
          }
        }

        if (notifications != null) {
          final tokensObj = notifications['push_tokens'];
          debugPrint('PushNotificationsService: → Checking push_tokens array...');
          
          if (tokensObj is List && tokensObj.isNotEmpty) {
            debugPrint('PushNotificationsService: ✓ Found ${tokensObj.length} token(s) on server');
            
            // Store the first server token for comparison (can be enhanced to match device token)
            final firstTokenObj = tokensObj.first;
            if (firstTokenObj is Map<String, dynamic>) {
              final serverToken = firstTokenObj['token'];
              final platform = firstTokenObj['platform'];
              
              if (serverToken is String && serverToken.isNotEmpty) {
                await _prefs.setString(_kPushTokenKey, serverToken);
                debugPrint('PushNotificationsService: ✓ Saved server token from profile');
                debugPrint('PushNotificationsService:   Server token: ${serverToken.substring(0, 20)}...');
                debugPrint('PushNotificationsService:   Platform: $platform');
                debugPrint('PushNotificationsService: 📌 IMPORTANT: pushEnabled unchanged (${pushEnabled.value})');
              } else {
                debugPrint('PushNotificationsService: ⚠️ Server token is empty or invalid');
              }
            } else {
              debugPrint('PushNotificationsService: ⚠️ First token object is not a Map');
            }
          } else {
            // No tokens on server, clear local saved token
            await _prefs.remove(_kPushTokenKey);
            debugPrint('PushNotificationsService: ⚠️ No tokens on server, cleared local token');
            debugPrint('PushNotificationsService: 📌 IMPORTANT: pushEnabled unchanged (${pushEnabled.value})');
          }
        } else {
          debugPrint('PushNotificationsService: ⚠️ No notifications object found in preferences');
        }
      } else {
        debugPrint('PushNotificationsService: ⚠️ profile.data is not a Map. type=${dataObj.runtimeType}');
      }

      await _prefs.setString(_kPushLastSyncKey, DateTime.now().toIso8601String());
      debugPrint('PushNotificationsService: Synced tokens from profile (pushEnabled unchanged)');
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
      debugPrint('PushNotificationsService: ⚠️ Reconcile already in progress, skipping');
      return;
    }

    _isReconciling = true;
    debugPrint('PushNotificationsService: 🚀 Starting reconcile after login (15s delay completed)');

    try {
      // Step 1: Set toggle OFF
      await _prefs.setBool(_kPushEnabledKey, false);
      pushEnabled.value = false;
      debugPrint('PushNotificationsService: ✓ Step 1: Reset toggle to OFF');

      // Step 2: Sync from server to get existing tokens (if any)
      debugPrint('PushNotificationsService: → Step 2: Syncing tokens from server...');
      try {
        await syncPushStatusFromProfile();
        debugPrint('PushNotificationsService: ✓ Step 2: Server sync complete');
      } catch (e) {
        debugPrint('PushNotificationsService: ✗ Step 2: Profile sync failed: $e');
      }

      // Step 3: Determine if new or existing user
      final hasServerToken = savedToken != null && savedToken!.isNotEmpty;
      debugPrint('PushNotificationsService: → Step 3: User type = ${hasServerToken ? "EXISTING (has token)" : "NEW (no token)"}');

      if (!hasServerToken) {
        // NEW USER: Prompt for permission
        debugPrint('PushNotificationsService: → NEW USER FLOW: Prompting for permission...');
        final settings = await FirebaseMessaging.instance.requestPermission();
        debugPrint('PushNotificationsService: Permission result = ${settings.authorizationStatus}');

        if (settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional) {
          // iOS APNS check
          if (!kIsWeb && Platform.isIOS) {
            final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken == null) {
              _listenForTokenRefreshOnce();
              debugPrint('PushNotificationsService: ⚠️ APNS not ready; will register on token refresh');
              return;
            }
          }

          // Get device token and register
          final token = await FirebaseMessaging.instance.getToken();
          if (token != null && token.isNotEmpty) {
            debugPrint('PushNotificationsService: → Registering new user token with server...');
            final platform = kIsWeb ? 'web' : (Platform.isIOS ? 'ios' : 'android');
            await _apiClient.post(_getPushTokensEndpoint(), data: {
              'token': token,
              'platform': platform,
            });

            await _prefs.setString(_kPushTokenKey, token);
            await _prefs.setBool(_kPushEnabledKey, true);
            pushEnabled.value = true;
            debugPrint('PushNotificationsService: ✓ NEW USER: Token registered; toggle ON');
          } else {
            debugPrint('PushNotificationsService: ✗ NEW USER: No token available after grant; will wait for refresh');
            _listenForTokenRefreshOnce();
          }
        } else {
          debugPrint('PushNotificationsService: ⊗ NEW USER: Permission DENIED; toggle stays OFF');
        }
      } else {
        // EXISTING USER: Silent check
        debugPrint('PushNotificationsService: → EXISTING USER FLOW: Checking permission silently...');
        var permissionStatus = await getPermissionStatus();
        debugPrint('PushNotificationsService: Permission status = $permissionStatus');

        // Case A: Server has token but device lacks permission → request again
        if (permissionStatus != PushPermissionStatus.granted &&
            permissionStatus != PushPermissionStatus.provisional) {
          debugPrint('PushNotificationsService: → EXISTING USER: Permission not granted, requesting...');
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
          debugPrint('PushNotificationsService: Permission after request = $permissionStatus');
        }

        if (permissionStatus == PushPermissionStatus.granted ||
            permissionStatus == PushPermissionStatus.provisional) {
          // iOS APNS check
          if (!kIsWeb && Platform.isIOS) {
            final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken == null) {
              _listenForTokenRefreshOnce();
              debugPrint('PushNotificationsService: ⚠️ APNS not ready; will register on token refresh');
              return;
            }
          }

          // Permission granted, get device token and compare
          final deviceToken = await FirebaseMessaging.instance.getToken();
          if (deviceToken == null || deviceToken.isEmpty) {
            debugPrint('PushNotificationsService: ✗ EXISTING USER: No device token available after grant; will wait for refresh');
            _listenForTokenRefreshOnce();
            return;
          }

          debugPrint('PushNotificationsService: → Comparing tokens...');
          debugPrint('PushNotificationsService:   Device: ${deviceToken.substring(0, 20)}...');
          debugPrint('PushNotificationsService:   Server: ${savedToken!.substring(0, 20)}...');

          if (deviceToken == savedToken) {
            // Same token: just enable toggle
            await _prefs.setBool(_kPushEnabledKey, true);
            pushEnabled.value = true;
            debugPrint('PushNotificationsService: ✓ EXISTING USER: Tokens MATCH; toggle ON (no server call)');
          } else {
            // Different token: register new one
            debugPrint('PushNotificationsService: ⚠️ EXISTING USER: Tokens DIFFER; registering new token...');
            final platform = kIsWeb ? 'web' : (Platform.isIOS ? 'ios' : 'android');
            await _apiClient.post(_getPushTokensEndpoint(), data: {
              'token': deviceToken,
              'platform': platform,
            });

            await _prefs.setString(_kPushTokenKey, deviceToken);
            await _prefs.setBool(_kPushEnabledKey, true);
            pushEnabled.value = true;
            debugPrint('PushNotificationsService: ✓ EXISTING USER: New token registered; toggle ON');
          }
        } else {
          debugPrint('PushNotificationsService: ⊗ EXISTING USER: Permission NOT granted; toggle stays OFF');
        }
      }

      debugPrint('PushNotificationsService: ✓ Reconcile complete');
    } catch (e) {
      debugPrint('PushNotificationsService: ✗ Reconcile failed: $e');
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