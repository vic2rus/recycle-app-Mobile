import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/login_page.dart';
import 'package:recycler_app_mobile/features/home/agent/agent_home_page.dart';
import 'package:recycler_app_mobile/features/home/recycler/recycler_home_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:recycler_app_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:recycler_app_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:recycler_app_mobile/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:recycler_app_mobile/core/network/api_client.dart';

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
  final loginUseCase = LoginUseCase(authRepository);

  runApp(MyApp(
    authRepository: authRepository,
    loginUseCase: loginUseCase,
  ));
}

class MyApp extends StatefulWidget {
  final AuthRepositoryImpl authRepository;
  final LoginUseCase loginUseCase;

  const MyApp({
    super.key,
    required this.authRepository,
    required this.loginUseCase,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Hold initial message if the app was opened from a terminated state via a notification.
  bool _showSplash = false;
  // Authentication state is now managed by AuthProvider

  @override
  void initState() {
    super.initState();

    _decideSplash();
    // Remove _checkAuth() since AuthProvider will handle authentication state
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
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            loginUseCase: widget.loginUseCase,
            authRepository: widget.authRepository,
          ),
        ),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'Recycler Rewards',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: AppColors.brandGreen),
              useMaterial3: true,
            ),
            onGenerateRoute: AppRoutes.onGenerateRoute,
            routes: AppRoutes.routes, // Kept for fallback compatibility
            home: _showSplash
                ? const SplashScreen()
                : (authProvider.isAuthenticated
                    ? MyHomePage(title: 'Recycler Rewards')
                    : const LoginPage()),
          );
        },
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

  /// Persists the provided user role and updates UI.
  ///
  /// Intent:
  /// - Save 'user_role' to SharedPreferences and refresh the role-specific section.
  ///
  /// Inputs: [role] - 'recycler' or 'agent'.
  /// Outputs: None.
  /// Side effects: Writes to SharedPreferences and updates local state via setState.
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
              if (_role == 'recycler') const RecyclerHomePage() else const AgentHomePage(),
              const SizedBox(height: 24),
              const Divider(),
            ],
          ),
        ),
      ),
    );
  }
}
