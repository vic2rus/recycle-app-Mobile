import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/auth/auth_wrapper.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/pages/agent_home_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/features/customer/home/presentation/providers/dashboard_provider.dart';
import 'package:recycler_app_mobile/features/customer/home/data/repositories/dashboard_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/dashboard_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/dashboard_local_datasource.dart';
import 'package:recycler_app_mobile/features/customer/home/data/repositories/submissions_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/submissions_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/recycle/presentation/providers/materials_provider.dart';
import 'package:recycler_app_mobile/features/customer/recycle/data/datasources/materials_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/recycle/data/repositories/materials_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/recycle/presentation/providers/locations_provider.dart';
import 'package:recycler_app_mobile/features/customer/recycle/domain/repositories/locations_repository.dart';
import 'package:recycler_app_mobile/features/customer/recycle/data/datasources/locations_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/recycle/presentation/providers/submission_cart_provider.dart';
import 'package:recycler_app_mobile/features/customer/home/domain/repositories/submissions_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/redeem_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/presentation/providers/billers_provider.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/datasources/billers_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/bank_accounts/presentation/providers/bank_accounts_provider.dart';
import 'package:recycler_app_mobile/features/customer/bank_accounts/data/datasources/bank_accounts_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/addresses/presentation/providers/addresses_provider.dart';
import 'package:recycler_app_mobile/features/customer/addresses/data/datasources/addresses_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/addresses/data/repositories/addresses_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/history/presentation/providers/transactions_provider.dart';
import 'package:recycler_app_mobile/features/customer/history/data/datasources/transactions_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/referrals/presentation/providers/referrals_provider.dart';
import 'package:recycler_app_mobile/features/customer/referrals/data/datasources/referrals_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/referrals/data/datasources/referrals_local_datasource.dart';
import 'package:recycler_app_mobile/features/customer/referrals/presentation/providers/referral_transactions_provider.dart';
import 'package:recycler_app_mobile/core/services/push_notifications_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/presentation/providers/agent_dashboard_provider.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/presentation/providers/agent_history_provider.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/repositories/agent_submissions_repository_impl.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/datasources/agent_submissions_remote_datasource.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/repositories/deals_repository_impl.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/datasources/deals_remote_datasource.dart';
import 'package:recycler_app_mobile/features/agent/review/presentation/providers/review_provider.dart';
import 'package:recycler_app_mobile/features/agent/review/data/repositories/review_repository_impl.dart';
import 'package:recycler_app_mobile/features/agent/review/data/datasources/review_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/achievements/data/datasources/achievements_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/achievements/data/repositories/achievements_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/achievements/presentation/providers/achievements_provider.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:async';
import 'dart:convert';

// Background message handler must be a top-level function.
// Handles messages when the app is in the background or terminated and the
// message is received by FCM. Keep it minimal.
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

// Global navigator key to allow navigation from background/notification callbacks.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    await Firebase.initializeApp();
  }

  // Configure status bar to match app theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.brandGreen,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  // Ensure background handler is registered early.
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
  // Defer runtime notification permission and iOS foreground presentation options
  // to after first paint to avoid competing with initial frame timing.

  // Initialize dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  final apiClient = ApiClient();
  // Wire global unauthorized handling to force logout on 401
  // Note: Only call logout() - AuthWrapper handles navigation based on auth state
  apiClient.setUnauthorizedCallback(() {
    final ctx = navigatorKey.currentContext;
    if (ctx != null) {
      ctx.read<AuthProvider>().logout();
      // Navigation is handled by AuthWrapper when auth state changes
    }
  });
  // Provide auth token for automatic header injection
  apiClient.setAuthTokenProvider(() {
    try {
      return navigatorKey.currentContext?.read<AuthProvider>().currentUser?.accessToken ?? '';
    } catch (_) {
      return '';
    }
  });
  final authLocalDataSource = AuthLocalDataSourceImpl(sharedPreferences);
  final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient);
  
  // Initialize biometric service
  final localAuth = LocalAuthentication();
  const secureStorage = FlutterSecureStorage();
  final biometricService = BiometricService(localAuth, sharedPreferences, secureStorage);
  
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    localDataSource: authLocalDataSource,
    biometricService: biometricService,
  );

  // Initialize dashboard dependencies
  final dashboardRemoteDataSource = DashboardRemoteDataSourceImpl(apiClient);
  final dashboardLocalDataSource = DashboardLocalDataSourceImpl(sharedPreferences);
  
  // Initialize submissions dependencies
  final submissionsRemoteDataSource = SubmissionsRemoteDataSourceImpl(apiClient);
  final submissionsRepository = SubmissionsRepositoryImpl(submissionsRemoteDataSource);

  // Initialize agent submissions dependencies
  final agentSubmissionsRemoteDataSource = AgentSubmissionsRemoteDataSourceImpl(apiClient);
  final agentSubmissionsRepository = AgentSubmissionsRepositoryImpl(agentSubmissionsRemoteDataSource);

  // Initialize deals dependencies
  final dealsRemoteDataSource = DealsRemoteDataSourceImpl(apiClient);
  final dealsRepository = DealsRepositoryImpl(dealsRemoteDataSource);

  // Initialize review dependencies
  final reviewRemoteDataSource = ReviewRemoteDataSourceImpl(apiClient);
  final reviewRepository = ReviewRepositoryImpl(reviewRemoteDataSource);

  // Initialize achievements dependencies
  final achievementsRemoteDataSource = AchievementsRemoteDataSourceImpl(apiClient);
  final achievementsRepository = AchievementsRepositoryImpl(achievementsRemoteDataSource);

  // Initialize push notifications service as singleton
  final pushNotificationsService = PushNotificationsService(apiClient, sharedPreferences);

  runApp(MyApp(
    authRepository: authRepository,
    dashboardRemoteDataSource: dashboardRemoteDataSource,
    dashboardLocalDataSource: dashboardLocalDataSource,
    apiClient: apiClient,
    submissionsRepository: submissionsRepository,
    agentSubmissionsRepository: agentSubmissionsRepository,
    dealsRepository: dealsRepository,
    reviewRepository: reviewRepository,
    achievementsRepository: achievementsRepository,
    sharedPreferences: sharedPreferences,
    pushNotificationsService: pushNotificationsService,
    biometricService: biometricService,
  ));
}

class MyApp extends StatefulWidget {
  final ApiClient apiClient;
  final AuthRepositoryImpl authRepository;
  final DashboardRemoteDataSourceImpl dashboardRemoteDataSource;
  final DashboardLocalDataSourceImpl dashboardLocalDataSource;
  final SubmissionsRepositoryImpl submissionsRepository;
  final AgentSubmissionsRepositoryImpl agentSubmissionsRepository;
  final DealsRepositoryImpl dealsRepository;
  final ReviewRepositoryImpl reviewRepository;
  final AchievementsRepositoryImpl achievementsRepository;
  final SharedPreferences sharedPreferences;
  final PushNotificationsService pushNotificationsService;
  final BiometricService biometricService;

  const MyApp({
    super.key,
    required this.apiClient,
    required this.authRepository,
    required this.dashboardRemoteDataSource,
    required this.dashboardLocalDataSource,
    required this.submissionsRepository,
    required this.agentSubmissionsRepository,
    required this.dealsRepository,
    required this.reviewRepository,
    required this.achievementsRepository,
    required this.sharedPreferences,
    required this.pushNotificationsService,
    required this.biometricService,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showSplash = false;
  bool _assetsPrecached = false;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedSub;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  AndroidNotificationChannel? _androidChannel;

  @override
  void initState() {
    super.initState();
    _decideSplash();
    // FCM permission moved to home screens for better UX timing
    _initLocalNotifications();
    _setupFirebaseMessagingHandlers();
  }

  @override
  void dispose() {
    _onMessageSub?.cancel();
    _onMessageOpenedSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_assetsPrecached) {
      _assetsPrecached = true;
      _precacheCommonAssets();
    }
  }

  /// Registers listeners for FCM foreground messages and notification taps.
  void _setupFirebaseMessagingHandlers() {
    // Foreground messages: display system tray notifications using local plugin
    _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotificationFromMessage(message);
    });

    // Notification tap when app is in background
    _onMessageOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final route = message.data['route'] as String?;
      final navState = navigatorKey.currentState;
      if (route != null && route.isNotEmpty && navState != null) {
        try {
          navState.pushNamed(route);
        } catch (e) {
          debugPrint('FCM navigation failed for route "$route" from onMessageOpenedApp: $e');
        }
      }
    });

    // App launched from terminated via notification tap
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
      if (message == null) return;
      final route = message.data['route'] as String?;
      final navState = navigatorKey.currentState;
      if (route != null && route.isNotEmpty && navState != null) {
        try {
          navState.pushNamed(route);
        } catch (e) {
          debugPrint('FCM navigation failed for route "$route" from initial message: $e');
        }
      }
    });
  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final data = jsonDecode(payload) as Map<String, dynamic>;
          final route = data['route'] as String?;
          final navState = navigatorKey.currentState;
          final ctx = navState?.context;
          if (route != null && route.isNotEmpty && navState != null) {
            navState.pushNamed(route);
          } else if (ctx != null) {
            final title = (data['title'] ?? 'Notification').toString();
            final body = (data['body'] ?? '').toString();
            final display = [title, body].where((e) => e.isNotEmpty).join('\n');
            if (display.isNotEmpty) {
              ToastService.showInfo(ctx, display, duration: const Duration(seconds: 4));
            }
          }
        } catch (e) {
          debugPrint('Local notification response parse error: $e');
        }
      },
    );

    // Android notification channel
    _androidChannel = const AndroidNotificationChannel(
      'recycler_high_importance',
      'Recycler Notifications',
      description: 'General notifications',
      importance: Importance.high,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel!);
  }

  Future<void> _showLocalNotificationFromMessage(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title']?.toString();
    final body = message.notification?.body ?? message.data['body']?.toString();
    final payloadMap = <String, dynamic>{...message.data};
    if (title != null) payloadMap['title'] = title;
    if (body != null) payloadMap['body'] = body;
    final payload = jsonEncode(payloadMap);

    final androidDetails = AndroidNotificationDetails(
      _androidChannel?.id ?? 'recycler_high_importance',
      _androidChannel?.name ?? 'Recycler Notifications',
      channelDescription: _androidChannel?.description,
      icon: '@mipmap/launcher_icon',
      importance: Importance.high,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails();
    final details = NotificationDetails(android: androidDetails, iOS: darwinDetails);
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    try {
      await _localNotifications.show(id, title ?? 'Notification', body ?? '', details, payload: payload);
    } catch (e) {
      debugPrint('Local notification show failed: $e');
    }
  }

  Future<void> _precacheCommonAssets() async {
    try {
      await Future.wait([
        rootBundle.load('assets/images/general/wireframe.svg'),
        rootBundle.load('assets/images/general/green_logo.svg'),
        rootBundle.load('assets/images/general/white_logo.svg'),
      ]);
    } catch (_) {
      // Ignore precache errors
    }
  }

  Future<void> _decideSplash() async {
    final prefs = widget.sharedPreferences;
    final hasSeen = prefs.getBool('has_seen_splash') ?? false;
    _showSplash = !hasSeen; // Set synchronously before first build to avoid double mounting
    if (_showSplash) {
      await Future.delayed(const Duration(seconds: 3));
      await prefs.setBool('has_seen_splash', true);
      if (!mounted) return;
      setState(() => _showSplash = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Push notifications service provider (singleton instance)
        Provider<PushNotificationsService>.value(
          value: widget.pushNotificationsService,
        ),
        // Biometric service provider
        Provider<BiometricService>(
          create: (context) => widget.biometricService,
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) {
            final authProvider = AuthProvider(
              authRepository: widget.authRepository,
            );
            // Set up user type provider for push notifications service
            widget.pushNotificationsService.setUserTypeProvider(
              () => authProvider.currentUser?.userType ?? UserType.customer,
            );
            return authProvider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, DashboardProvider>(
          create: (context) => DashboardProvider(
            dashboardRepository: DashboardRepositoryImpl(
              widget.dashboardRemoteDataSource,
              widget.dashboardLocalDataSource,
              context.read<AuthProvider>(),
            ),
            submissionsRepository: widget.submissionsRepository,
          ),
          update: (context, authProvider, previous) {
            // Always create a new provider with updated auth dependency
            // This ensures the dashboard provider has access to the latest auth token
            return DashboardProvider(
              dashboardRepository: DashboardRepositoryImpl(
                widget.dashboardRemoteDataSource,
                widget.dashboardLocalDataSource,
                authProvider,
              ),
              submissionsRepository: widget.submissionsRepository,
            );
          },
        ),
        // Provide submissions repository for pages outside dashboard
        Provider<SubmissionsRepository>.value(value: widget.submissionsRepository),
        ChangeNotifierProvider<MaterialsProvider>(
          create: (context) => MaterialsProvider(
            repository: MaterialsRepositoryImpl(
              MaterialsRemoteDataSourceImpl(widget.apiClient),
            ),
          ),
        ),
        // Locations and cart providers for recycle flow
        ChangeNotifierProvider<LocationsProvider>(
          create: (context) => LocationsProvider(
            repository: LocationsRepositoryImpl(
              LocationsRemoteDataSourceImpl(widget.apiClient),
            ),
          ),
        ),
        ChangeNotifierProvider<BillersProvider>(
          create: (context) => BillersProvider(
            remote: BillersRemoteDataSourceImpl(widget.apiClient),
          ),
        ),
        ChangeNotifierProvider<TransactionsProvider>(
          create: (context) => TransactionsProvider(
            remote: TransactionsRemoteDataSourceImpl(widget.apiClient),
          ),
        ),
        ChangeNotifierProvider<ReferralTransactionsProvider>(
          create: (context) => ReferralTransactionsProvider(
            remote: TransactionsRemoteDataSourceImpl(widget.apiClient),
          ),
        ),
        ChangeNotifierProvider<BankAccountsProvider>(
          create: (context) => BankAccountsProvider(
            remote: BankAccountsRemoteDataSourceImpl(widget.apiClient),
          ),
        ),
        ChangeNotifierProvider<AddressesProvider>(
          create: (context) => AddressesProvider(
            repository: AddressesRepositoryImpl(
              AddressesRemoteDataSourceImpl(widget.apiClient),
            ),
          ),
        ),
        ChangeNotifierProvider<ReferralsProvider>(
          create: (context) => ReferralsProvider(
            remote: ReferralsRemoteDataSourceImpl(widget.apiClient),
            local: ReferralsLocalDataSourceImpl(widget.sharedPreferences),
          ),
        ),
        ChangeNotifierProvider<SubmissionCartProvider>(
          create: (_) => SubmissionCartProvider(),
        ),
        // Agent dashboard provider
        ChangeNotifierProvider<AgentDashboardProvider>(
          create: (context) => AgentDashboardProvider(
            submissionsRepository: widget.agentSubmissionsRepository,
            dealsRepository: widget.dealsRepository,
          ),
        ),
        // Agent history provider
        ChangeNotifierProvider<AgentHistoryProvider>(
          create: (context) => AgentHistoryProvider(
            repository: widget.agentSubmissionsRepository,
          ),
        ),
        // Agent review provider
        ChangeNotifierProvider<ReviewProvider>(
          create: (context) => ReviewProvider(
            repository: widget.reviewRepository,
          ),
        ),
        ChangeNotifierProvider<AchievementsProvider>(
          create: (context) => AchievementsProvider(
            repository: widget.achievementsRepository,
          ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Recycler Rewards',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brandGreen),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: AppColors.brandGreen,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
            ),
          ),
        ),
        onGenerateRoute: AppRoutes.onGenerateRoute,
        routes: AppRoutes.routes, // Kept for fallback compatibility
        home: _showSplash
            ? const SplashScreen()
            : (kIsWeb ? const RedeemPage() : const AuthWrapper()),
      ),
    );
  }
}

// Minimal splash screen using provided SVG assets.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background wireframe
          SvgPicture.asset(
            'assets/images/general/wireframe.svg',
            allowDrawingOutsideViewBox: false,
            fit: BoxFit.cover,
          ),
          // Center logo
          Center(
            child: SvgPicture.asset(
              'assets/images/general/green_logo.svg',
              allowDrawingOutsideViewBox: false,
              width: 120,
            ),
          ),
        ],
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
  String _role = 'recycler';

  @override
  void initState() {
    super.initState();
    _loadRole();
  }

  Future<void> _loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('user_role');
    if (!mounted) return;
    setState(() {
      _role = saved ?? 'recycler';
    });
  }

  /// Saves user role to SharedPreferences and updates UI state
  Future<void> _setRole(String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_role', role);
    if (!mounted) return;
    setState(() {
      _role = role;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('${widget.title} (${_role.toUpperCase()})'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _setRole,
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'recycler', child: Text('Recycler')),
              PopupMenuItem(value: 'agent', child: Text('Agent')),
            ],
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Switch role',
          ),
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
              const AgentHomePage(),
              const SizedBox(height: 24),
              const Divider(),
            ],
          ),
        ),
      ),
    );
  }
}
