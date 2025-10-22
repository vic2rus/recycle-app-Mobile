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
  @override
  void initState() {
    super.initState();
    // Defer heavy auth status check until after first frame to avoid jank
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().checkAuthenticationStatus();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show loading while provider initializes or checks status
        if (authProvider.state == AuthState.initial || authProvider.isCheckingAuth) {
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