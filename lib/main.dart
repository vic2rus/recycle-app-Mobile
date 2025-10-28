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
import 'package:recycler_app_mobile/features/customer/history/presentation/providers/transactions_provider.dart';
import 'package:recycler_app_mobile/features/customer/history/data/datasources/transactions_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/referrals/presentation/providers/referrals_provider.dart';
import 'package:recycler_app_mobile/features/customer/referrals/data/datasources/referrals_remote_datasource.dart';
import 'package:recycler_app_mobile/features/customer/referrals/data/datasources/referrals_local_datasource.dart';
import 'package:recycler_app_mobile/features/customer/referrals/presentation/providers/referral_transactions_provider.dart';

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
  apiClient.setUnauthorizedCallback(() {
    final ctx = navigatorKey.currentContext;
    if (ctx != null) {
      ctx.read<AuthProvider>().logout();
      AppRoutes.navigateToLogin(ctx);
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
    sharedPreferences: sharedPreferences,
  ));
}

class MyApp extends StatefulWidget {
  final ApiClient apiClient;
  final AuthRepositoryImpl authRepository;
  final DashboardRemoteDataSourceImpl dashboardRemoteDataSource;
  final SubmissionsRepositoryImpl submissionsRepository;
  final SharedPreferences sharedPreferences;

  const MyApp({
    super.key,
    required this.apiClient,
    required this.authRepository,
    required this.dashboardRemoteDataSource,
    required this.submissionsRepository,
    required this.sharedPreferences,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showSplash = false;
  bool _assetsPrecached = false;

  @override
  void initState() {
    super.initState();
    _decideSplash();
    // FCM permission moved to home screens for better UX timing
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_assetsPrecached) {
      _assetsPrecached = true;
      _precacheCommonAssets();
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
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            authRepository: widget.authRepository,
          ),
        ),
        ChangeNotifierProxyProvider<AuthProvider, DashboardProvider>(
          create: (context) => DashboardProvider(
            dashboardRepository: DashboardRepositoryImpl(
              widget.dashboardRemoteDataSource,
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
        ChangeNotifierProvider<ReferralsProvider>(
          create: (context) => ReferralsProvider(
            remote: ReferralsRemoteDataSourceImpl(widget.apiClient),
            local: ReferralsLocalDataSourceImpl(widget.sharedPreferences),
          ),
        ),
        ChangeNotifierProvider<SubmissionCartProvider>(
          create: (_) => SubmissionCartProvider(),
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
