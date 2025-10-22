/// Centralized configuration for all API endpoints and base URL.
/// Side effects: None.
class ApiEndpoints {
  static const String baseUrl = 'https://italiano-focusing-netscape-superintendent.trycloudflare.com/api';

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

  // Customer dashboard endpoints
  static const String customerDashboard = '/v1/customer/dashboard';
  
  // Customer submissions endpoints
  static const String customerSubmissions = '/v1/customer/submissions';
  static const String customerSubmissionsPreview = '/v1/customer/submissions/preview';

  // Locations endpoints
  static const String locations = '/v1/locations';

  // Materials endpoints
  static const String materials = '/v1/materials';
}
