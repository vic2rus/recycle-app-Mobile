import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io' show Platform;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

// Background message handler must be a top-level function.
// Handles messages when the app is in the background or terminated and the
// message is received by FCM. Keep it minimal.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

// Global navigator key to allow navigation from background/notification callbacks.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Local notifications plugin and a high-importance Android channel for heads-up notifications.
final FlutterLocalNotificationsPlugin _localNotifs = FlutterLocalNotificationsPlugin();
const AndroidNotificationChannel _highImportanceChannel = AndroidNotificationChannel(
  'high_importance_channel',
  'High Importance Notifications',
  description: 'Used for important notifications.',
  importance: Importance.max,
);

// Pretty-print a Map as JSON-like string for display purposes.
String prettyJson(Map<String, dynamic> map, {int indent = 0}) {
  final String indentStr = '  ' * indent;
  final StringBuffer buf = StringBuffer('{' '\n');
  final entries = map.entries.toList();
  for (int i = 0; i < entries.length; i++) {
    final key = entries[i].key;
    final value = entries[i].value;
    buf.write('$indentStr  "$key": ');
    if (value is Map) {
      buf.write(prettyJson(value.cast<String, dynamic>(), indent: indent + 1));
    } else if (value is List) {
      buf.write('[${value.join(', ')}]');
    } else if (value is String) {
      buf.write('"$value"');
    } else {
      buf.write('$value');
    }
    if (i < entries.length - 1) buf.write(',\n');
  }
  buf.write('\n$indentStr}');

  debugPrint(buf.toString());
  return buf.toString();
}

/// Fetches device info fields for display on the main screen.
/// Returns a map with: token, platform, device_id, app_version, locale.
Future<Map<String, String>> getDeviceInfo() async {
  try {
    final platform = Platform.isAndroid ? 'android' : 'unknown';

    // App version
    final pkg = await PackageInfo.fromPlatform();

    // Device model as device_id
    final deviceInfo = DeviceInfoPlugin();
    String deviceId = 'Unknown';
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.model;
    }

    // FCM token (may be null initially)
    final token = await FirebaseMessaging.instance.getToken();

    // Locale without relying on BuildContext
    final localeCode = WidgetsBinding.instance.platformDispatcher.locale.languageCode;

    return {
      'token': token ?? 'Unavailable',
      'platform': platform,
      'device_id': deviceId,
      'app_version': pkg.version,
      'locale': localeCode,
    };
  } catch (_) {
    return {
      'token': 'Unavailable',
      'platform': Platform.isAndroid ? 'android' : 'unknown',
      'device_id': 'Unknown',
      'app_version': 'Unknown',
      'locale': 'en',
    };
  }
}

/// Initialize local notifications and notification channel.
/// - Sets up Android initialization with default launcher icon
/// - Registers tap handler to navigate to NotificationDetailsPage with payload
Future<void> _initializeLocalNotifications() async {
  const AndroidInitializationSettings androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initSettings = InitializationSettings(android: androidInit);

  await _localNotifs.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      final payloadStr = response.payload;
      if (payloadStr == null) return;
      try {
        final decoded = jsonDecode(payloadStr);
        if (decoded is Map<String, dynamic>) {
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => NotificationDetailsPage(payload: decoded),
            ),
          );
        }
      } catch (_) {
        // Ignore malformed payloads.
      }
    },
  );

  // Ensure the high importance channel exists (Android 8+).
  await _localNotifs.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(_highImportanceChannel);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Request notification permissions (Android 13+ requires runtime permission).
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // Ensure background handler is registered.
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize local notifications for foreground display and tap handling.
  await _initializeLocalNotifications();

  // For iOS behavior (no-op on Android): present notifications while app is in foreground.
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Hold initial message if the app was opened from a terminated state via a notification.
  RemoteMessage? _initialMessage;

  @override
  void initState() {
    super.initState();

    // Handle notification opened when app is in background.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _navigateToDetails(message);
    });

    // Show a local notification when a message arrives in foreground (Android behavior).
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final remoteNotif = message.notification;
      final payloadStr = jsonEncode(_extractPayload(message));
      // If notification part exists, use its title/body; else fallback to generic label.
      final String title = remoteNotif?.title ?? 'Recycler Rewards';
      final String body = remoteNotif?.body ?? 'You have a new message';
      _localNotifs.show(
        remoteNotif.hashCode,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            channelDescription: 'Used for important notifications.',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        payload: payloadStr,
      );
    });

    // Handle notification that opened the app from a terminated state.
    _checkInitialMessage();
  }

  Future<void> _checkInitialMessage() async {
    final msg = await FirebaseMessaging.instance.getInitialMessage();
    if (!mounted) return;
    if (msg != null) {
      setState(() => _initialMessage = msg);
      _navigateToDetails(msg);
    }
  }

  void _navigateToDetails(RemoteMessage message) {
    final payload = _extractPayload(message);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationDetailsPage(payload: payload),
      ),
    );
  }

  Map<String, dynamic> _extractPayload(RemoteMessage message) {
    return {
      'title': message.notification?.title,
      'body': message.notification?.body,
      'data': message.data,
      'messageId': message.messageId,
      'sentTime': message.sentTime?.toIso8601String(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Recycler Rewards',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: MyHomePage(
        title: 'Recycler Rewards',
        onShowLastNotification: _initialMessage == null ? null : () => _navigateToDetails(_initialMessage!),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title, this.onShowLastNotification});

  final String title;
  final VoidCallback? onShowLastNotification;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  Map<String, String>? _deviceInfo;

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    final info = await getDeviceInfo();
    if (!mounted) return;
    setState(() {
      _deviceInfo = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, dynamic>? info = _deviceInfo;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          if (widget.onShowLastNotification != null)
            IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: widget.onShowLastNotification,
              tooltip: 'Show last notification payload',
            )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Device Info',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (info == null)
                const Text('Loading device info...')
              else
                Text(
                  prettyJson(info),
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'Send a push notification and tap it to view the notification details screen.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationDetailsPage extends StatelessWidget {
  const NotificationDetailsPage({super.key, required this.payload});

  final Map<String, dynamic> payload;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Payload')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notification Data',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                prettyJson(payload),
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
