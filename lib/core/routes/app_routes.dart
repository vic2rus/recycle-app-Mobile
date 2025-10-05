import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/login_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/sign_up_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/forgot_password_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/otp_verification_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/reset_password_page.dart';
import 'package:recycler_app_mobile/features/home/presentation/ui/customer_home_page.dart';
import 'package:recycler_app_mobile/features/home/presentation/ui/agent_home_page.dart';
import 'package:recycler_app_mobile/features/home/presentation/ui/admin_home_page.dart';
import 'package:recycler_app_mobile/core/routes/page_transitions.dart';
import 'package:recycler_app_mobile/features/auth/domain/entities/user.dart';

/// AppRoutes
///
/// Intent:
/// - Centralized route management for the entire application.
/// - Provides clean separation of navigation logic from main.dart.
/// - Supports custom page transitions while maintaining existing API.
///
/// Usage:
/// - Use AppRoutes.onGenerateRoute in MaterialApp.onGenerateRoute
/// - Use route names from AppRoutes class for navigation
/// - Navigation methods automatically use enhanced slide transitions
class AppRoutes {
  // Route names
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';
  static const String customerHome = '/customer-home';
  static const String agentHome = '/agent-home';
  static const String adminHome = '/admin-home';
  
  // Route definitions (kept for backward compatibility)
  static Map<String, WidgetBuilder> get routes => {
    login: (context) => const LoginPage(),
    signUp: (context) => const SignUpPage(),
    forgotPassword: (context) => const ForgotPasswordPage(),
    customerHome: (context) => const CustomerHomePage(),
    agentHome: (context) => const AgentHomePage(),
    adminHome: (context) => const AdminHomePage(),
  };

  /// onGenerateRoute
  ///
  /// Intent:
  /// - Generate routes with custom page transitions.
  /// - Maintains existing route names and navigation patterns.
  /// - Applies appropriate transition types based on navigation context.
  ///
  /// Inputs:
  /// - settings: RouteSettings containing route name and arguments.
  ///
  /// Outputs:
  /// - PageRoute with custom transition, or null if route not found.
  ///
  /// Side effects:
  /// - Creates routes with enhanced slide transitions.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return PageTransitions.slideFromRight<dynamic>(
          const LoginPage(),
          settings: settings,
        );
      
      case signUp:
        return PageTransitions.slideFromRight<dynamic>(
          const SignUpPage(),
          settings: settings,
        );
      
      case forgotPassword:
        return PageTransitions.slideFromBottom<dynamic>(
          const ForgotPasswordPage(),
          settings: settings,
        );
      
      case otpVerification:
        final args = settings.arguments as Map<String, dynamic>?;
        debugPrint('🔍 Route Handler - Raw arguments: $args');
        debugPrint('🔍 Route Handler - Email from args: ${args?['email']}');
        debugPrint('🔍 Route Handler - UserType from args: ${args?['userType']}');
        debugPrint('🔍 Route Handler - IsFromForgotPassword from args: ${args?['isFromForgotPassword']}');
        
        return PageTransitions.slideFromRight<dynamic>(
          OtpVerificationPage(
            email: args?['email'] ?? '',
            userType: args?['userType'] ?? UserType.customer,
            isFromForgotPassword: args?['isFromForgotPassword'] ?? false,
          ),
          settings: settings,
        );
      
      case customerHome:
        return PageTransitions.slideFromRight<dynamic>(
          const CustomerHomePage(),
          settings: settings,
        );
      
      case agentHome:
        return PageTransitions.slideFromRight<dynamic>(
          const AgentHomePage(),
          settings: settings,
        );
      
      case adminHome:
        return PageTransitions.slideFromRight<dynamic>(
          const AdminHomePage(),
          settings: settings,
        );
      
      case resetPassword:
        final args = settings.arguments as Map<String, dynamic>?;
        return PageTransitions.slideFromRight<dynamic>(
          ResetPasswordPage(
            email: args?['email'] ?? '',
          ),
          settings: settings,
        );
      
      default:
        return null;
    }
  }
  
  /// navigateToLogin
  ///
  /// Intent:
  /// - Navigate to login page, replacing current route.
  ///
  /// Inputs:
  /// - context: BuildContext for navigation.
  ///
  /// Outputs:
  /// - Future that represents navigation completion.
  ///
  /// Side effects:
  /// - Replaces current route with login page.
  static Future<void> navigateToLogin(BuildContext context) {
    return Navigator.pushReplacementNamed(context, login);
  }
  
  /// navigateToSignUp
  ///
  /// Intent:
  /// - Navigate to sign-up page, replacing current route.
  ///
  /// Inputs:
  /// - context: BuildContext for navigation.
  ///
  /// Outputs:
  /// - Future that represents navigation completion.
  ///
  /// Side effects:
  /// - Replaces current route with sign-up page.
  static Future<void> navigateToSignUp(BuildContext context) {
    return Navigator.pushReplacementNamed(context, signUp);
  }
  
  /// navigateToForgotPassword
  ///
  /// Intent:
  /// - Navigate to forgot password page.
  ///
  /// Inputs:
  /// - context: BuildContext for navigation.
  ///
  /// Outputs:
  /// - Future that represents navigation completion.
  ///
  /// Side effects:
  /// - Pushes forgot password page onto navigation stack.
  static Future<void> navigateToForgotPassword(BuildContext context) {
    return Navigator.pushNamed(context, forgotPassword);
  }
  
  /// navigateToOtpVerification
  ///
  /// Intent:
  /// - Navigate to OTP verification page with required parameters.
  ///
  /// Inputs:
  /// - context: BuildContext for navigation.
  /// - email: Email address for OTP verification.
  /// - userType: Type of user (customer, agent, admin).
  /// - isFromForgotPassword: Whether navigation is from forgot password flow.
  ///
  /// Outputs:
  /// - Future that represents navigation completion.
  ///
  /// Side effects:
  /// - Pushes OTP verification page onto navigation stack with arguments.
  static Future<void> navigateToOtpVerification(
    BuildContext context, {
    required String email,
    UserType userType = UserType.customer,
    bool isFromForgotPassword = false,
  }) {
    return Navigator.pushNamed(
      context,
      otpVerification,
      arguments: {
        'email': email,
        'userType': userType,
        'isFromForgotPassword': isFromForgotPassword,
      },
    );
  }

  /// navigateToResetPassword
  ///
  /// Intent:
  /// - Navigate to reset password page with required parameters.
  ///
  /// Inputs:
  /// - context: BuildContext for navigation.
  /// - email: Email address for password reset.
  ///
  /// Outputs:
  /// - Future that represents navigation completion.
  ///
  /// Side effects:
  /// - Pushes reset password page onto navigation stack with arguments.
  static Future<void> navigateToResetPassword(
    BuildContext context, {
    required String email,
  }) {
    return Navigator.pushNamed(
      context,
      resetPassword,
      arguments: {
        'email': email,
      },
    );
  }
}