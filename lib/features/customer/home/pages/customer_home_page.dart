import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/services/push_notifications_service.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/double_back_to_exit_mixin.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import '../../widgets/customer_bottom_navigation.dart';
import 'home_content.dart';
import '../../rewards/pages/redeem_page.dart';
import '../../recycle/pages/recycle_page.dart';
import '../../recycle/presentation/providers/submission_cart_provider.dart';
import '../../history/pages/history_page.dart';
import '../../profile/pages/profile_page.dart';

/// Main home page for customer users after login with bottom navigation managing tab navigation between Home, Redeem, History, and Profile.
class CustomerHomePage extends StatefulWidget {
  final int initialIndex;
  const CustomerHomePage({super.key, this.initialIndex = 0});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> with DoubleBackToExitMixin {
  int _currentIndex = 0; // Default to Home tab
  final GlobalKey<CustomerHomeContentState> _homeContentKey = GlobalKey<CustomerHomeContentState>();
  final GlobalKey _historyPageKey = GlobalKey();
  final GlobalKey<NavigatorState> _recycleNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ProfilePageState> _profilePageKey = GlobalKey<ProfilePageState>();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    if (kDebugMode) {
      print('CustomerHomePage: Initialized - user successfully navigated to home screen');
    }
    // Reconcile push token state right after login without unnecessary prompts
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final service = context.read<PushNotificationsService>();
        service.reconcileWithServerAfterLogin();
        
        // Auto-prompt biometric if available and not enabled
        final authProvider = context.read<AuthProvider>();
        final biometricService = context.read<BiometricService>();
        authProvider.maybePromptBiometricOnHome(biometricService);
      });
    }
  }

  /// FCM permissions are handled by PushNotificationsService

  List<Widget> _getPages() => [
    CustomerHomeContent(
      key: _homeContentKey,
      onNavigateToRecycle: () => _onTabTapped(2),
      onNavigateToHistory: () => _onTabTapped(3),
      onNavigateToRedeem: () => _onTabTapped(1),
    ), // Home tab
    RedeemPage(
      onNavigateToHistoryTab: (int tabIndex) {
        _onTabTapped(3);
        final state = _historyPageKey.currentState;
        if (state != null) {
          try {
            // Call setActiveTab on HistoryPage state
            (state as dynamic).setActiveTab(tabIndex);
          } catch (_) {
            // Swallow errors if type casting fails in release
          }
        }
      },
    ),    // Redeem tab
    Navigator(
      key: _recycleNavigatorKey,
      onGenerateRoute: (settings) {
        // Handle initial route for Recycle tab
        if (settings.name == null || settings.name == '/') {
          return MaterialPageRoute(
            builder: (context) => RecyclePage(onBack: () => _onTabTapped(0)),
            settings: settings,
          );
        }
        // Use app's route generator for all other routes
        return AppRoutes.onGenerateRoute(settings);
      },
    ),   // Recycle tab (center button) wrapped in Navigator for isolated navigation stack
    HistoryPage(key: _historyPageKey),   // History tab
    ProfilePage(key: _profilePageKey),   // Profile tab
  ];

  /// Handle bottom navigation tab selection and update current tab index.
  void _onTabTapped(int index) {
    final previousIndex = _currentIndex;
    
    // Clear recycle navigation stack when switching away from recycle tab
    if (previousIndex == 2 && index != 2) {
      final recycleNavigator = _recycleNavigatorKey.currentState;
      if (recycleNavigator != null && recycleNavigator.canPop()) {
        recycleNavigator.popUntil((route) => route.isFirst);
      }
      // Clear cart state when leaving recycle tab
      context.read<SubmissionCartProvider>().clear();
    }
    
    setState(() {
      _currentIndex = index;
    });
    
    // Notify home content when it becomes visible
    if (index == 0 && previousIndex != 0) {
      _homeContentKey.currentState?.onVisibilityChanged(true);
    } else if (previousIndex == 0 && index != 0) {
      _homeContentKey.currentState?.onVisibilityChanged(false);
    }
    
    // Notify profile page when it becomes visible to refresh push toggle state
    if (index == 4 && previousIndex != 4) {
      _profilePageKey.currentState?.onVisibilityChanged(true);
    } else if (previousIndex == 4 && index != 4) {
      _profilePageKey.currentState?.onVisibilityChanged(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          handleBackPress();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.screenBody,
        body: IndexedStack(
          index: _currentIndex,
          children: _getPages(),
        ),
        bottomNavigationBar: _currentIndex == 2 
          ? null 
          : CustomerBottomNavigation(
              currentIndex: _currentIndex,
              onTap: _onTabTapped,
            ),
      ),
    );
  }
}