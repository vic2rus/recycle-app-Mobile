import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import '../../widgets/customer_bottom_navigation.dart';
import 'home_content.dart';
import '../../rewards/pages/redeem_page.dart';
import '../../recycle/pages/recycle_page.dart';
import '../../history/pages/history_page.dart';
import '../../profile/pages/profile_page.dart';

/// Main home page for customer users after login with bottom navigation managing tab navigation between Home, Redeem, History, and Profile.
class CustomerHomePage extends StatefulWidget {
  final int initialIndex;
  const CustomerHomePage({super.key, this.initialIndex = 0});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  int _currentIndex = 0; // Default to Home tab
  final GlobalKey<CustomerHomeContentState> _homeContentKey = GlobalKey<CustomerHomeContentState>();
  final GlobalKey _historyPageKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    if (kDebugMode) {
      print('CustomerHomePage: Initialized - user successfully navigated to home screen');
    }
    // Request FCM permissions now that user has reached home screen
    if (!kIsWeb) {
      _requestFCMPermissions();
    }
  }

  /// Request FCM permissions and configure iOS foreground presentation options
  Future<void> _requestFCMPermissions() async {
    try {
      await FirebaseMessaging.instance.requestPermission();
      await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      if (kDebugMode) {
        print('FCM permission request failed: $e');
      }
    }
  }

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
    const RecyclePage(),   // Recycle tab (center button)
    HistoryPage(key: _historyPageKey),   // History tab
    const ProfilePage(),   // Profile tab
  ];

  /// Handle bottom navigation tab selection and update current tab index.
  void _onTabTapped(int index) {
    final previousIndex = _currentIndex;
    setState(() {
      _currentIndex = index;
    });
    
    // Notify home content when it becomes visible
    if (index == 0 && previousIndex != 0) {
      _homeContentKey.currentState?.onVisibilityChanged(true);
    } else if (previousIndex == 0 && index != 0) {
      _homeContentKey.currentState?.onVisibilityChanged(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBody,
      body: IndexedStack(
        index: _currentIndex,
        children: _getPages(),
      ),
      bottomNavigationBar: CustomerBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}