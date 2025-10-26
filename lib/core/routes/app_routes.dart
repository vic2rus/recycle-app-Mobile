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
import 'package:recycler_app_mobile/features/customer/recycle/pages/submission_entry_page.dart';
import 'package:recycler_app_mobile/features/customer/recycle/pages/submission_success_page.dart';
import 'package:recycler_app_mobile/features/customer/recycle/data/models/material_item.dart';
import 'package:recycler_app_mobile/features/customer/home/data/models/recent_submission_model.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/airtime_success_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/models/airtime_payment_summary.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/mobile_data_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/mobile_data_success_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/models/mobile_data_payment_summary.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/electricity_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/electricity_success_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/models/electricity_payment_summary.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/television_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/television_success_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/data/models/television_payment_summary.dart';
import 'package:recycler_app_mobile/features/customer/history/pages/submission_detail_page.dart';
import 'package:recycler_app_mobile/features/customer/history/pages/redemption_detail_page.dart';
import 'package:recycler_app_mobile/features/customer/history/data/models/redemption_transaction.dart';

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
  static const String recycleEntry = '/recycle-entry';
  static const String recycleSuccess = '/recycle-success';
  static const String airtimeSuccess = '/airtime-success';
  static const String mobileData = '/mobile-data';
  static const String mobileDataSuccess = '/mobile-data-success';
  static const String electricity = '/electricity';
  static const String electricitySuccess = '/electricity-success';
  static const String television = '/television';
  static const String televisionSuccess = '/television-success';
  static const String submissionDetail = '/submission-detail';
  static const String redemptionDetail = '/redemption-detail';
  
  // Route definitions (kept for backward compatibility)
  static Map<String, WidgetBuilder> get routes => {
    login: (context) => const LoginPage(),
    signUp: (context) => const SignUpPage(),
    forgotPassword: (context) => const ForgotPasswordPage(),
    customerHome: (context) => const CustomerHomePage(),
    agentHome: (context) => const AgentHomePage(),
    mobileData: (context) => const MobileDataPage(),
    electricity: (context) => const ElectricityPage(),
    television: (context) => const TelevisionPage(),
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
      
      case recycleEntry:
        final materialArg = settings.arguments;
        late final MaterialItem material;
        if (materialArg is MaterialItem) {
          material = materialArg;
        } else if (materialArg is Map<String, dynamic> && materialArg['material'] is MaterialItem) {
          material = materialArg['material'] as MaterialItem;
        } else {
          // Fallback: show an error page or return null
          debugPrint('❗️Invalid arguments for $recycleEntry: $materialArg');
          return null;
        }
        return PageTransitions.slideFromRight<dynamic>(
          SubmissionEntryPage(material: material),
          settings: settings,
        );
      
      case recycleSuccess:
        final submissionArg = settings.arguments;
        if (submissionArg is RecentSubmissionModel) {
          return PageTransitions.slideFromRight<dynamic>(
            SubmissionSuccessPage(submission: submissionArg),
            settings: settings,
          );
        } else {
          debugPrint('❗️Invalid arguments for $recycleSuccess: $submissionArg');
          return null;
        }
      
      case submissionDetail:
        final submissionArg2 = settings.arguments;
        if (submissionArg2 is RecentSubmissionModel) {
          return PageTransitions.slideFromRight<dynamic>(
            SubmissionDetailPage(submission: submissionArg2),
            settings: settings,
          );
        } else {
          debugPrint('❗️Invalid arguments for $submissionDetail: $submissionArg2');
          return null;
        }
      
      case AppRoutes.redemptionDetail:
        final redArg = settings.arguments;
        if (redArg is RedemptionTransaction) {
          return PageTransitions.slideFromRight<dynamic>(
            RedemptionDetailPage(tx: redArg),
            settings: settings,
          );
        } else {
          debugPrint('❗️Invalid arguments for $redemptionDetail: $redArg');
          return null;
        }
      
      case AppRoutes.airtimeSuccess:
        final args = settings.arguments;
        if (args is AirtimePaymentSummary) {
          return PageTransitions.slideFromRight(AirtimeSuccessPage(summary: args));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(body: Center(child: Text('Invalid arguments for airtime success'))),
        );
      
      case AppRoutes.mobileData:
        return PageTransitions.slideFromRight<dynamic>(
          const MobileDataPage(),
          settings: settings,
        );
      
      case AppRoutes.mobileDataSuccess:
        final args = settings.arguments;
        if (args is MobileDataPaymentSummary) {
          return PageTransitions.slideFromRight(MobileDataSuccessPage(summary: args));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(body: Center(child: Text('Invalid arguments for mobile data success'))),
        );
      
      case AppRoutes.electricity:
        return PageTransitions.slideFromRight<dynamic>(
          const ElectricityPage(),
          settings: settings,
        );
      
      case AppRoutes.electricitySuccess:
        final args = settings.arguments;
        if (args is ElectricityPaymentSummary) {
          return PageTransitions.slideFromRight(ElectricitySuccessPage(summary: args));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(body: Center(child: Text('Invalid arguments for electricity success'))),
        );
      
      case AppRoutes.television:
        return PageTransitions.slideFromRight<dynamic>(
          const TelevisionPage(),
          settings: settings,
        );
      
      case AppRoutes.televisionSuccess:
        final args2 = settings.arguments;
        if (args2 is TelevisionPaymentSummary) {
          return PageTransitions.slideFromRight(TelevisionSuccessPage(summary: args2));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(body: Center(child: Text('Invalid arguments for television success'))),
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