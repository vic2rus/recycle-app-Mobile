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

class _AuthWrapperState extends State<AuthWrapper> with WidgetsBindingObserver {
  bool? _lastIsAuthenticated;
  bool _forceShowLoader = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Ensure first frame shows a blocking loader
    _forceShowLoader = true;
    // Defer auth status check to post-frame to avoid calling notifyListeners during build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final p = context.read<AuthProvider>();
      await p.checkAuthenticationStatus();
      if (mounted) {
        setState(() => _forceShowLoader = false);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _recheckAuthOnResume();
    }
  }

  Future<void> _recheckAuthOnResume() async {
    if (mounted) setState(() => _forceShowLoader = true);
    try {
      final p = context.read<AuthProvider>();
      if (!p.isCheckingAuth) {
        await p.checkAuthenticationStatus();
      }
    } finally {
      if (mounted) setState(() => _forceShowLoader = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AuthProvider, ({bool isAuthed, bool isCheckingAuth})>(
      selector: (context, p) => (
        isAuthed: p.isAuthenticated && p.currentUser != null,
        isCheckingAuth: p.isCheckingAuth,
      ),
      shouldRebuild: (prev, next) => prev.isAuthed != next.isAuthed || prev.isCheckingAuth != next.isCheckingAuth,
      builder: (context, data, child) {
        // Show loading while provider initializes/checks status or when forced by resume
        if (_forceShowLoader || data.isCheckingAuth) {
          return const _LoadingScreen();
        }

        // If authenticated, navigate to appropriate home screen
        if (data.isAuthed) {
          final userType = Provider.of<AuthProvider>(context, listen: false).currentUser!.userType;
          if (kDebugMode) {
            print('AuthWrapper: Navigating to ${userType.name} home screen');
          }
          _lastIsAuthenticated = true;
          return _getHomeScreen(userType);
        }

        // If not authenticated, show login screen (log only on transition and not during loader)
        if (kDebugMode && !_forceShowLoader && !data.isCheckingAuth) {
          final shouldLog = _lastIsAuthenticated == null || _lastIsAuthenticated == true;
          if (shouldLog) {
            debugPrint('AuthWrapper: User not authenticated, showing login screen');
          }
        }
        _lastIsAuthenticated = false;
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