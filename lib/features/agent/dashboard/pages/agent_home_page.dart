import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/services/push_notifications_service.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import 'package:recycler_app_mobile/core/utils/double_back_to_exit_mixin.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import '../../widgets/agent_bottom_navigation.dart';
import 'agent_home_content.dart';
import '../../review/pages/agent_review_page.dart';
import 'agent_history_page.dart';
import 'agent_profile_page.dart';

/// Home page for agent users with bottom navigation managing tab navigation between Home, History, Pickups, and Profile.
class AgentHomePage extends StatefulWidget {
  final int initialIndex;
  final int historyTabIndex;
  const AgentHomePage({super.key, this.initialIndex = 0, this.historyTabIndex = 0});

  @override
  State<AgentHomePage> createState() => _AgentHomePageState();
}

class _AgentHomePageState extends State<AgentHomePage> with DoubleBackToExitMixin {
  late int _currentIndex;
  late PageController _pageController;
  final GlobalKey<AgentHistoryPageState> _historyPageKey = GlobalKey<AgentHistoryPageState>();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);

    if (kDebugMode) {
      print('AgentHomePage: Initialized - agent successfully navigated to home screen');
    }
    // Reconcile push token state right after login without unnecessary prompts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final service = context.read<PushNotificationsService>();
      service.reconcileWithServerAfterLogin();
      
      // Auto-prompt biometric if available and not enabled
      final authProvider = context.read<AuthProvider>();
      final biometricService = context.read<BiometricService>();
      authProvider.maybePromptBiometricOnHome(biometricService);
      
      // Set history tab if specified
      if (widget.historyTabIndex != 0 && _currentIndex == 2) {
        _historyPageKey.currentState?.setActiveTab(widget.historyTabIndex);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Handle tab changes from bottom navigation.
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  /// Handle page changes from swipe gestures.
  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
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
        body: PageView(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            AgentHomeContent(
              onNavigateToHistory: () => _onTabTapped(2),
            ),
            const AgentReviewPage(),
            AgentHistoryPage(
              key: _historyPageKey,
              initialTabIndex: widget.historyTabIndex,
            ),
            const AgentProfilePage(),
          ],
        ),
        bottomNavigationBar: AgentBottomNavigation(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
        ),
      ),
    );
  }
}