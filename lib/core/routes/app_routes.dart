import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/routes/page_transitions.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/login_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/sign_up_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/forgot_password_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/otp_verification_page.dart';
import 'package:recycler_app_mobile/features/auth/presentation/ui/reset_password_page.dart';
import 'package:recycler_app_mobile/features/customer/home/pages/customer_home_page.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/pages/agent_home_page.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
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
import 'package:recycler_app_mobile/features/customer/rewards/pages/withdraw_page.dart';
import 'package:recycler_app_mobile/features/customer/rewards/pages/withdraw_success_page.dart';
import 'package:recycler_app_mobile/features/customer/history/pages/submission_detail_page.dart';
import 'package:recycler_app_mobile/features/customer/history/pages/redemption_detail_page.dart';
import 'package:recycler_app_mobile/features/customer/history/data/models/redemption_transaction.dart';
import 'package:recycler_app_mobile/features/customer/profile/pages/profile_edit_page.dart';
import 'package:recycler_app_mobile/features/customer/bank_accounts/presentation/pages/bank_accounts_page.dart';
import 'package:recycler_app_mobile/features/customer/addresses/presentation/pages/customer_addresses_page.dart';
import 'package:recycler_app_mobile/features/customer/profile/pages/change_password_page.dart';
import 'package:recycler_app_mobile/features/customer/referrals/pages/referral_page.dart';
import 'package:recycler_app_mobile/features/customer/referrals/pages/referral_list_page.dart';
import 'package:recycler_app_mobile/features/agent/profile/pages/agent_profile_edit_page.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/pages/agent_history_page.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/pages/agent_submission_detail_page.dart';
import 'package:recycler_app_mobile/features/agent/dashboard/data/models/agent_submission_model.dart';
import 'package:recycler_app_mobile/features/agent/review/pages/agent_review_detail_page.dart';
import 'package:recycler_app_mobile/features/agent/review/pages/agent_review_otp_page.dart';
import 'package:recycler_app_mobile/features/agent/review/pages/agent_review_success_page.dart';
import 'package:recycler_app_mobile/features/customer/achievements/presentation/pages/achievements_page.dart';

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
  static const String profileEdit = '/profile-edit';
  static const String bankAccounts = '/bank-accounts';
  static const String customerAddresses = '/customer-addresses';
  static const String changePassword = '/change-password';
  static const String agentProfileEdit = '/agent-profile-edit';
  static const String agentChangePassword = '/agent-change-password';
  static const String withdraw = '/withdraw';
  static const String withdrawSuccess = '/withdraw-success';
  static const String referrals = '/referrals';
  static const String referralsList = '/referrals-list';
  static const String agentHistory = '/agent-history';
  static const String agentSubmissionDetail = '/agent-submission-detail';
  static const String agentReviewDetail = '/agent-review-detail';
  static const String agentReviewOtp = '/agent-review-otp';
  static const String agentReviewSuccess = '/agent-review-success';
  static const String achievements = '/achievements';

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
        referrals: (context) => const ReferralPage(),
        referralsList: (context) => const ReferralListPage(),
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
        debugPrint(
            '🔍 Route Handler - UserType from args: ${args?['userType']}');
        debugPrint(
            '🔍 Route Handler - IsFromForgotPassword from args: ${args?['isFromForgotPassword']}');

        return PageTransitions.slideFromRight<dynamic>(
          OtpVerificationPage(
            email: args?['email'] ?? '',
            userType: args?['userType'] ?? UserType.customer,
            isFromForgotPassword: args?['isFromForgotPassword'] ?? false,
          ),
          settings: settings,
        );

      case customerHome:
        final args = settings.arguments as Map<String, dynamic>?;
        final int initialIndex = (args?['initialIndex'] as int?) ?? 0;
        return PageTransitions.slideFromRight<dynamic>(
          CustomerHomePage(initialIndex: initialIndex),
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
        } else if (materialArg is Map<String, dynamic> &&
            materialArg['material'] is MaterialItem) {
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
          debugPrint(
              '❗️Invalid arguments for $submissionDetail: $submissionArg2');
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
          return PageTransitions.slideFromRight(
              AirtimeSuccessPage(summary: args));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(
              body:
                  Center(child: Text('Invalid arguments for airtime success'))),
        );

      case AppRoutes.mobileData:
        return PageTransitions.slideFromRight<dynamic>(
          const MobileDataPage(),
          settings: settings,
        );

      case AppRoutes.mobileDataSuccess:
        final args = settings.arguments;
        if (args is MobileDataPaymentSummary) {
          return PageTransitions.slideFromRight(
              MobileDataSuccessPage(summary: args));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(
              body: Center(
                  child: Text('Invalid arguments for mobile data success'))),
        );

      case AppRoutes.electricity:
        return PageTransitions.slideFromRight<dynamic>(
          const ElectricityPage(),
          settings: settings,
        );

      case AppRoutes.electricitySuccess:
        final args = settings.arguments;
        if (args is ElectricityPaymentSummary) {
          return PageTransitions.slideFromRight(
              ElectricitySuccessPage(summary: args));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(
              body: Center(
                  child: Text('Invalid arguments for electricity success'))),
        );

      case AppRoutes.television:
        return PageTransitions.slideFromRight<dynamic>(
          const TelevisionPage(),
          settings: settings,
        );

      case AppRoutes.televisionSuccess:
        final args2 = settings.arguments;
        if (args2 is TelevisionPaymentSummary) {
          return PageTransitions.slideFromRight(
              TelevisionSuccessPage(summary: args2));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(
              body: Center(
                  child: Text('Invalid arguments for television success'))),
        );

      case AppRoutes.referrals:
        return PageTransitions.slideFromRight<dynamic>(
          const ReferralPage(),
          settings: settings,
        );

      case AppRoutes.referralsList:
        return PageTransitions.slideFromRight<dynamic>(
          const ReferralListPage(),
          settings: settings,
        );

      case AppRoutes.withdrawSuccess:
        final args3 = settings.arguments;
        if (args3 is RedemptionTransaction) {
          return PageTransitions.slideFromRight(
              WithdrawSuccessPage(summary: args3));
        }
        return PageTransitions.slideFromRight(
          const Scaffold(
              body: Center(
                  child: Text('Invalid arguments for withdraw success'))),
        );

      case AppRoutes.profileEdit:
        return PageTransitions.slideFromRight<dynamic>(
          const ProfileEditPage(),
          settings: settings,
        );

      case AppRoutes.bankAccounts:
        return PageTransitions.slideFromRight<dynamic>(
          const BankAccountsPage(),
          settings: settings,
        );

      case AppRoutes.customerAddresses:
        return PageTransitions.slideFromRight<dynamic>(
          const CustomerAddressesPage(),
          settings: settings,
        );

      case AppRoutes.changePassword:
        return PageTransitions.slideFromRight<dynamic>(
          const ChangePasswordPage(),
          settings: settings,
        );

      case AppRoutes.agentProfileEdit:
        return PageTransitions.slideFromRight<dynamic>(
          const AgentProfileEditPage(),
          settings: settings,
        );

      case AppRoutes.agentChangePassword:
        return PageTransitions.slideFromRight<dynamic>(
          const ChangePasswordPage(),
          settings: settings,
        );

      case AppRoutes.agentHistory:
        return PageTransitions.slideFromRight<dynamic>(
          const AgentHistoryPage(),
          settings: settings,
        );

      case AppRoutes.agentSubmissionDetail:
        final submission = settings.arguments as AgentSubmissionModel;
        return PageTransitions.slideFromRight<dynamic>(
          AgentSubmissionDetailPage(submission: submission),
          settings: settings,
        );

      case AppRoutes.agentReviewDetail:
        final submission = settings.arguments as AgentSubmissionModel;
        return PageTransitions.slideFromRight<dynamic>(
          AgentReviewDetailPage(submission: submission),
          settings: settings,
        );

      case AppRoutes.agentReviewOtp:
        final args = settings.arguments as Map<String, dynamic>;
        final submissionId = args['submissionId'] as int;
        return PageTransitions.slideFromRight<dynamic>(
          AgentReviewOtpPage(submissionId: submissionId),
          settings: settings,
        );

      case AppRoutes.agentReviewSuccess:
        final submission = settings.arguments as AgentSubmissionModel;
        return PageTransitions.slideFromRight<dynamic>(
          AgentReviewSuccessPage(submission: submission),
          settings: settings,
        );

      case AppRoutes.withdraw:
        return PageTransitions.slideFromRight<dynamic>(
          const WithdrawPage(),
          settings: settings,
        );

      case achievements:
        return PageTransitions.slideFromRight<dynamic>(
          const AchievementsPage(),
          settings: settings,
        );

      default:
        return null;
    }
  }

  /// Navigate to login page, replacing current route.
  static Future<void> navigateToLogin(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isAuthenticated) {
      final target = auth.currentUser?.userType == UserType.agent
          ? agentHome
          : customerHome;
      return Navigator.pushNamedAndRemoveUntil(
          context, target, (route) => false);
    }
    return Navigator.pushNamedAndRemoveUntil(context, login, (route) => false);
  }

  /// Navigate to sign-up page, replacing current route.
  static Future<void> navigateToSignUp(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isAuthenticated) {
      final target = auth.currentUser?.userType == UserType.agent
          ? agentHome
          : customerHome;
      return Navigator.pushNamedAndRemoveUntil(
          context, target, (route) => false);
    }
    return Navigator.pushReplacementNamed(context, signUp);
  }

  /// Navigate to forgot password page.
  static Future<void> navigateToForgotPassword(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isAuthenticated) {
      final target = auth.currentUser?.userType == UserType.agent
          ? agentHome
          : customerHome;
      return Navigator.pushNamedAndRemoveUntil(
          context, target, (route) => false);
    }
    return Navigator.pushNamed(context, forgotPassword);
  }

  /// Navigate to OTP verification page with required parameters.
  static Future<void> navigateToOtpVerification(
    BuildContext context, {
    required String email,
    UserType userType = UserType.customer,
    bool isFromForgotPassword = false,
  }) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isAuthenticated) {
      final target = auth.currentUser?.userType == UserType.agent
          ? agentHome
          : customerHome;
      return Navigator.pushNamedAndRemoveUntil(
          context, target, (route) => false);
    }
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
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.isAuthenticated) {
      final target = auth.currentUser?.userType == UserType.agent
          ? agentHome
          : customerHome;
      return Navigator.pushNamedAndRemoveUntil(
          context, target, (route) => false);
    }
    return Navigator.pushNamed(
      context,
      resetPassword,
      arguments: {
        'email': email,
      },
    );
  }

  /// Navigate to profile edit page.
  static Future<void> navigateToProfileEdit(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, profileEdit);
  }

  /// Navigate to bank accounts page.
  static Future<void> navigateToBankAccounts(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, bankAccounts);
  }

  /// Navigate to change password page.
  static Future<void> navigateToChangePassword(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, changePassword);
  }

  /// Navigate to agent profile edit page.
  static Future<void> navigateToAgentProfileEdit(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, agentProfileEdit);
  }

  /// Navigate to agent change password page.
  static Future<void> navigateToAgentChangePassword(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, agentChangePassword);
  }

  /// Navigate to withdraw page.
  static Future<void> navigateToWithdraw(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, withdraw);
  }

  /// Navigate to referrals page.
  static Future<void> navigateToReferrals(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, referrals);
  }

  /// Navigate to referrals list page.
  static Future<void> navigateToReferralsList(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, referralsList);
  }

  /// Navigate to achievements page.
  static Future<void> navigateToAchievements(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (!auth.isAuthenticated) {
      return Navigator.pushNamedAndRemoveUntil(
          context, login, (route) => false);
    }
    return Navigator.pushNamed(context, achievements);
  }
}
