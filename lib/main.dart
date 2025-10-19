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
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/core/network/api_client.dart';
import 'package:recycler_app_mobile/features/customer/home/presentation/providers/dashboard_provider.dart';
import 'package:recycler_app_mobile/features/customer/home/data/repositories/dashboard_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/dashboard_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/home/data/repositories/submissions_repository_impl.dart';
import 'package:recycler_app_mobile/features/customer/home/data/datasources/submissions_remote_datasource.dart';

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
  await Firebase.initializeApp();

  // Configure status bar to match app theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.brandGreen,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  // Request notification permissions (Android 13+ requires runtime permission).
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // Ensure background handler is registered.
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // For iOS behavior (no-op on Android): present notifications while app is in foreground.
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

  // Initialize dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  final apiClient = ApiClient();
  final authLocalDataSource = AuthLocalDataSourceImpl(sharedPreferences);
  final authRemoteDataSource = AuthRemoteDataSourceImpl(apiClient);
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    localDataSource: authLocalDataSource,
  );

  // Initialize dashboard dependencies
  final dashboardRemoteDataSource = DashboardRemoteDataSourceImpl(apiClient);
  
  // Initialize submissions dependencies
  final submissionsRemoteDataSource = SubmissionsRemoteDataSourceImpl(apiClient);
  final submissionsRepository = SubmissionsRepositoryImpl(submissionsRemoteDataSource);

  runApp(MyApp(
    authRepository: authRepository,
    dashboardRemoteDataSource: dashboardRemoteDataSource,
    apiClient: apiClient,
    submissionsRepository: submissionsRepository,
  ));
}

class MyApp extends StatefulWidget {
  final ApiClient apiClient;
  final AuthRepositoryImpl authRepository;
  final DashboardRemoteDataSourceImpl dashboardRemoteDataSource;
  final SubmissionsRepositoryImpl submissionsRepository;

  const MyApp({
    super.key,
    required this.apiClient,
    required this.authRepository,
    required this.dashboardRemoteDataSource,
    required this.submissionsRepository,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showSplash = false;

  @override
  void initState() {
    super.initState();
    _decideSplash();
  }

  Future<void> _decideSplash() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeen = prefs.getBool('has_seen_splash') ?? false;
    if (!hasSeen) {
      setState(() => _showSplash = true);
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
        ChangeNotifierProvider<AuthProvider>(
          create: (context) {
            final authProvider = AuthProvider(authRepository: widget.authRepository);
            
            // Configure 401 handling: attempt token refresh on unauthorized
            widget.apiClient.setUnauthorizedCallback(() async {
              try {
                final refreshed = await authProvider.refreshToken();
                if (!refreshed) {
                  await authProvider.logout();
                }
              } catch (_) {
                await authProvider.logout();
              }
            });

            // Automatically attach Authorization header from current user
            widget.apiClient.setAuthTokenProvider(() => authProvider.currentUser?.accessToken ?? '');

            // Kick off initial auth check
            authProvider.checkAuthenticationStatus();
            return authProvider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, DashboardProvider>(
          create: (context) => DashboardProvider(
            dashboardRepository: DashboardRepositoryImpl(
              widget.dashboardRemoteDataSource,
              context.read<AuthProvider>(),
            ),
            submissionsRepository: widget.submissionsRepository,
          ),
          update: (context, authProvider, dashboardProvider) {
            // Always create a new provider with updated auth dependency
            // This ensures the dashboard provider has access to the latest auth token
            return DashboardProvider(
              dashboardRepository: DashboardRepositoryImpl(
                widget.dashboardRemoteDataSource,
                authProvider,
              ),
              submissionsRepository: widget.submissionsRepository,
            );
          },
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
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
            : const AuthWrapper(),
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
            fit: BoxFit.cover,
          ),
          // Center logo
          Center(
            child: SvgPicture.asset(
              'assets/images/general/green_logo.svg',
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
