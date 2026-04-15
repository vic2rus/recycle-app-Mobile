import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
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
  Widget build(BuildContext context) {
    return Selector<AuthProvider, ({bool isAuthed, bool isCheckingAuth, bool hasPendingDeletion})>(
      selector: (context, p) => (
        isAuthed: p.isAuthenticated && p.currentUser != null,
        isCheckingAuth: p.isCheckingAuth,
        hasPendingDeletion: p.pendingDeletionDate != null,
      ),
      shouldRebuild: (prev, next) =>
          prev.isAuthed != next.isAuthed ||
          prev.isCheckingAuth != next.isCheckingAuth ||
          prev.hasPendingDeletion != next.hasPendingDeletion,
      builder: (context, data, child) {
        // Show loading while provider initializes/checks status or when forced by resume
        if (_forceShowLoader || data.isCheckingAuth) {
          return const _LoadingScreen();
        }

        // If authenticated but deletion is pending, stay on login so the
        // reactivation sheet can block navigation until the user acts.
        if (data.isAuthed && data.hasPendingDeletion) {
          return const LoginPage();
        }

        // If authenticated, navigate to appropriate home screen
        if (data.isAuthed) {
          final userType = Provider.of<AuthProvider>(context, listen: false).currentUser!.userType;
          return _getHomeScreen(userType);
        }

        // If not authenticated, show login screen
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
/// Shows a white screen with centered loader to prevent any auth-protected screens from flashing.
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandGreen),
          ),
        ),
      ),
    );
  }
}