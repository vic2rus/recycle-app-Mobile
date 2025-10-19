import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/login_page.dart';
import 'package:recycler_app_mobile/features/customer/home/pages/customer_home_page.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/pages/agent_home_page.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';

/// Handle authentication state initialization and routing based on auth status.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  // Track whether the initial authentication status check has completed
  bool _initialCheckComplete = false;

  @override
  void initState() {
    super.initState();
    // Check authentication status when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthStatus();
    });
  }

  /// Trigger authentication status check via AuthProvider with timeout to prevent infinite loading states.
  Future<void> _checkAuthStatus() async {
    // Check if widget is still mounted before accessing context
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Guard: if already authenticated (e.g., user just logged in), skip check
    if (authProvider.isAuthenticated && authProvider.currentUser != null) {
      if (mounted) {
        setState(() {
          _initialCheckComplete = true;
        });
      }
      return;
    }
    
    try {
      // Add timeout to prevent infinite loading
      await Future.any([
        authProvider.checkAuthenticationStatus(),
        Future.delayed(const Duration(seconds: 10)), // 10 second timeout
      ]);
    } catch (e) {
      // If auth check fails, default to unauthenticated state
      // Removed debug print
    }

    // Mark initial check as complete to avoid showing global loading screen during login flows
    if (mounted) {
      setState(() {
        _initialCheckComplete = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show loading screen only during the initial auth status check
        if (!_initialCheckComplete) {
          return const _LoadingScreen();
        }

        // If authenticated, navigate to appropriate home screen
        if (authProvider.isAuthenticated && authProvider.currentUser != null) {
          if (kDebugMode) {
            print('AuthWrapper: Navigating to ${authProvider.currentUser!.userType.name} home screen');
          }
          return _getHomeScreen(authProvider.currentUser!.userType);
        }

        // If not authenticated, show login screen
        if (kDebugMode) {
          print('AuthWrapper: User not authenticated, showing login screen');
        }
        return const LoginPage();
      },
    );
  }

  /// Return appropriate home screen widget based on user type.
  Widget _getHomeScreen(UserType userType) {
    switch (userType) {
      case UserType.customer:
        return const CustomerHomePage();
      case UserType.agent:
        return const AgentHomePage();
    }
  }
}

/// Display loading indicator while authentication status is being checked.
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}