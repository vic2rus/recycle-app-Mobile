import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/routes/page_transitions.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/login_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/sign_up_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/forgot_password_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/otp_verification_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/reset_password_page.dart';
import 'package:recycler_app_mobile/features/customer/home/pages/customer_home_page.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/pages/agent_home_page.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';

/// Centralized route management for the entire application.
class AppRoutes {
  // Route names
  static const String login = '/login';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';
  static const String customerHome = '/customer-home';
  static const String agentHome = '/agent-home';
  
  // Route definitions (kept for backward compatibility)
  static Map<String, WidgetBuilder> get routes => {
    login: (context) => const LoginPage(),
    signUp: (context) => const SignUpPage(),
    forgotPassword: (context) => const ForgotPasswordPage(),
    customerHome: (context) => const CustomerHomePage(),
    agentHome: (context) => const AgentHomePage(),
  };

  /// Generate routes with custom page transitions and apply appropriate transition types based on navigation context.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    // Normal route handling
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
  
  /// Navigate to login page, replacing current route.
  static Future<void> navigateToLogin(BuildContext context) {
    return Navigator.pushReplacementNamed(context, login);
  }
  
  /// Navigate to sign-up page, replacing current route.
  static Future<void> navigateToSignUp(BuildContext context) {
    return Navigator.pushReplacementNamed(context, signUp);
  }
  
  /// Navigate to forgot password page.
  static Future<void> navigateToForgotPassword(BuildContext context) {
    return Navigator.pushNamed(context, forgotPassword);
  }
  
  /// Navigate to OTP verification page with required parameters.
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

  /// Navigate to reset password page with required parameters.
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