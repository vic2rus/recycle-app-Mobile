/// ApiEndpoints
///
/// Intent:
/// - Centralized configuration for all API endpoints and base URL.
/// - Provides constants for consistent API endpoint management.
///
/// Inputs: None (static configuration).
/// Outputs: Static endpoint strings.
/// Side effects: None.
class ApiEndpoints {
  static const String baseUrl = 'http://recycler-app-backend.test/api';

  // Authentication endpoints
  static const String customerLogin = '/v1/customer/auth/login';
  static const String customerRefresh = '/v1/customer/auth/refresh';
  static const String customerRegister = '/v1/customer/auth/register';
  static const String customerVerifyOtp = '/v1/customer/auth/verify-otp';
  static const String customerResendOtp = '/v1/customer/auth/resend-verification';
  static const String forgotPasswordOtp = '/v1/auth/forgot-password-otp';
  static const String resetPasswordDirectOtp = '/v1/auth/reset-password-direct-otp';
  static const String agentLogin = '/v1/agent/auth/login';
  static const String agentRefresh = '/v1/agent/auth/refresh';
  static const String adminLogin = '/v1/admin/auth/login';
  static const String adminRefresh = '/v1/admin/auth/refresh';
}
