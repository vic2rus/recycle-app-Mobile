import 'package:flutter/foundation.dart';

/// Centralized configuration for all API endpoints and base URL.
/// Side effects: None.
class ApiEndpoints {
  static String get baseUrl => kDebugMode
      // ? 'http://recycler-app-backend.test/api'
      ? 'https://committees-computing-hindu-tuner.trycloudflare.com/api'
      : 'https://recycler-app.axetechinnovations.com/api';

  // Authentication endpoints
  static const String customerLogin = '/v1/customer/auth/login';
  static const String customerRefresh = '/v1/customer/auth/refresh';
  static const String customerRegister = '/v1/customer/auth/register';
  static const String customerVerifyOtp = '/v1/customer/auth/verify-otp';
  static const String customerResendOtp = '/v1/customer/auth/resend-verification';
  static const String forgotPasswordOtp = '/v1/auth/forgot-password-otp';
  static const String resetPasswordDirectOtp = '/v1/auth/reset-password-direct-otp';
  static const String changePassword = '/v1/auth/change-password';
  static const String agentLogin = '/v1/agent/auth/login';
  static const String agentRefresh = '/v1/agent/auth/refresh';
  static const String agentRegister = '/v1/agent/auth/register';
  static const String adminLogin = '/v1/admin/auth/login';
  static const String adminRefresh = '/v1/admin/auth/refresh';
  static const String customerProfile = '/v1/customer/profile';

  // Agent profile endpoints
  static const String agentProfile = '/v1/agent/profile';

  // Customer account deletion
  static const String customerAccount = '/v1/customer/account';
  static const String customerAccountCancel = '/v1/customer/account/cancel';

  // Agent account deletion
  static const String agentAccount = '/v1/agent/account';
  static const String agentAccountCancel = '/v1/agent/account/cancel';

  // Customer dashboard endpoints
  static const String customerDashboard = '/v1/customer/dashboard';
  static const String customerAchievements = '/v1/customer/achievements';
  
  // Customer referrals endpoints
  static const String customerReferralsCode = '/v1/customer/referrals/code';
  static const String customerReferrals = '/v1/customer/referrals';

  // Customer submissions endpoints
  static const String customerSubmissions = '/v1/customer/submissions';
  static const String customerSubmissionsPreview = '/v1/customer/submissions/preview';

  // Locations endpoints
  static const String locations = '/v1/locations';

  // Materials endpoints
  static const String materials = '/v1/materials';

  // Bills endpoints
  static const String customerBillers = '/v1/customer/bills/billers';

  // Customer points endpoints
  static const String customerPointsCap = '/v1/customer/points/cap';

  // Customer transactions endpoints
  static const String customerTransactions = '/v1/customer/transactions';
  // Customer redemptions endpoints
  static const String customerRedemptionsTransfer = '/v1/customer/redemptions/transfer';

  // Customer banks and bank accounts endpoints
  static const String customerBanks = '/v1/customer/banks';
  static const String customerBankAccounts = '/v1/customer/bank-accounts';
  static const String customerBankAccountsResolve = '/v1/customer/bank-accounts/resolve';

  // Customer addresses endpoints
  static const String customerAddresses = '/v1/customer/addresses';
  static String customerAddressDefault(int id) => '/v1/customer/addresses/$id/default';

  // Push notification device tokens (scoped to customer)
  static const String pushTokens = '/v1/customer/push/tokens';
  static String pushTokenDelete(String token) => '/v1/customer/push/tokens/$token';

  // Agent push notification device tokens
  static const String agentPushTokens = '/v1/agent/push/tokens';
  static String agentPushTokenDelete(String token) => '/v1/agent/push/tokens/$token';

  // Agent submissions endpoints
  static const String agentSubmissions = '/v1/agent/submissions/pending';
  static const String agentSubmissionsLookup = '/v1/agent/submissions/lookup';
  static String agentSubmissionAccept(int id) => '/v1/agent/submissions/$id/accept';
  static String agentSubmissionReject(int id) => '/v1/agent/submissions/$id/reject';
  static String agentSubmissionApprove(int id) => '/v1/agent/submissions/$id/approve';
  static String agentSubmissionUpdate(int id) => '/v1/agent/submissions/$id/items';
  static String agentSubmissionGenerateOtp(int id) => '/v1/agent/submissions/$id/generate-otp';
  static String agentSubmissionVerifyOtp(int id) => '/v1/agent/submissions/$id/verify-otp';

  // Deals endpoints
  static const String deals = '/v1/deals';

  // Biller items endpoint builder
  static String customerBillerItemsFor(String billerCode) {
    return '/v1/customer/bills/billers/$billerCode/items';
  }

  // Item validation endpoint builder
  static String customerItemValidateFor(String itemCode) {
    return '/v1/customer/bills/items/$itemCode/validate';
  }

  // Biller item payment endpoint builder
  static String customerBillerItemPaymentFor(String billerCode, String itemCode) {
    return '/v1/customer/bills/billers/$billerCode/items/$itemCode/payment';
  }
}
