import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/user.dart';
import '../models/login_request_model.dart';
import '../models/sign_up_request_model.dart';
import '../models/otp_verification_request_model.dart';
import '../models/forgot_password_request_model.dart';
import '../models/user_model.dart';

/// AuthRemoteDataSource
///
/// Intent:
/// - Handle all authentication-related API calls.
/// - Provides methods for login, logout, and token refresh operations.
/// - Abstracts API communication details from repository layer.
///
/// Inputs: API client for network operations.
/// Outputs: Data source instance for authentication operations.
/// Side effects: None (constructor only).
abstract class AuthRemoteDataSource {
  /// login
  ///
  /// Intent:
  /// - Authenticate user with email and password via appropriate API endpoint.
  /// - Returns user data with authentication tokens.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - password: User's password.
  /// - userType: Type of user (customer or agent) for endpoint selection.
  ///
  /// Outputs: Future UserModel with authentication data.
  /// Side effects: Makes HTTP POST request to authentication API.
  Future<UserModel> login({
    required String email,
    required String password,
    required UserType userType,
  });

  /// refreshToken
  ///
  /// Intent:
  /// - Refresh user's access token using refresh token.
  /// - Returns updated user data with new tokens.
  ///
  /// Inputs:
  /// - refreshToken: Current refresh token.
  /// - userType: Type of user for appropriate endpoint selection.
  ///
  /// Outputs: Future UserModel with updated authentication data.
  /// Side effects: Makes HTTP POST request to token refresh API.
  Future<UserModel> refreshToken({
    required String refreshToken,
    required UserType userType,
  });

  /// signUp
  ///
  /// Intent:
  /// - Register a new customer account with provided details.
  /// - Sends OTP to user's email for verification.
  ///
  /// Inputs:
  /// - signUpRequest: SignUpRequestModel with user registration data.
  ///
  /// Outputs: Future UserModel with initial registration data.
  /// Side effects: Makes HTTP POST request to registration API and triggers OTP email.
  Future<UserModel> signUp(SignUpRequestModel signUpRequest);

  /// verifyOtp
  ///
  /// Intent:
  /// - Verify OTP code for account activation or password reset.
  /// - Completes the registration process or password reset flow.
  ///
  /// Inputs:
  /// - otpRequest: OtpVerificationRequestModel with email and OTP code.
  ///
  /// Outputs: Future UserModel with complete authentication data.
  /// Side effects: Makes HTTP POST request to OTP verification API.
  Future<UserModel> verifyOtp(OtpVerificationRequestModel otpRequest);

  /// resendOtp
  ///
  /// Intent:
  /// - Resend OTP code to user's email address.
  /// - Allows users to request a new OTP if the previous one expired or was not received.
  ///
  /// Inputs:
  /// - resendRequest: ResendOtpRequestModel with user's email.
  ///
  /// Outputs: Future void indicating OTP was sent successfully.
  /// Side effects: Makes HTTP POST request to resend OTP API and triggers new OTP email.
  Future<void> resendOtp(ResendOtpRequestModel resendRequest);

  /// forgotPassword
  ///
  /// Intent:
  /// - Initiate forgot password flow by sending OTP to user's email.
  /// - Allows users to reset their password via email verification.
  ///
  /// Inputs:
  /// - forgotPasswordRequest: ForgotPasswordRequestModel with email and user type.
  ///
  /// Outputs: Future void indicating OTP was sent successfully.
  /// Side effects: Makes HTTP POST request to forgot password API and triggers OTP email.
  Future<void> forgotPassword(ForgotPasswordRequestModel forgotPasswordRequest);

  /// resetPassword
  ///
  /// Intent:
  /// - Reset user's password using OTP verification.
  /// - Completes the forgot password flow with new password.
  ///
  /// Inputs:
  /// - resetPasswordRequest: ResetPasswordRequestModel with email, OTP, and new password.
  ///
  /// Outputs: Future void indicating password was reset successfully.
  /// Side effects: Makes HTTP POST request to reset password API and updates user's password.
  Future<void> resetPassword(ResetPasswordRequestModel resetPasswordRequest);
}

/// AuthRemoteDataSourceImpl
///
/// Intent:
/// - Concrete implementation of AuthRemoteDataSource.
/// - Uses ApiClient for HTTP operations and handles API responses.
///
/// Inputs: ApiClient instance for network operations.
/// Outputs: Implementation of authentication data source.
/// Side effects: None (constructor only).
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient _apiClient;

  const AuthRemoteDataSourceImpl(this._apiClient);

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    required UserType userType,
  }) async {
    final request = LoginRequestModel(
      email: email,
      password: password,
    );

    // Select appropriate endpoint based on user type
    final endpoint = userType == UserType.customer
        ? ApiEndpoints.customerLogin
        : ApiEndpoints.agentLogin;

    final response = await _apiClient.post(
      endpoint,
      data: request.toJson(),
    );

    return UserModel.fromJson(response, userType);
  }

  @override
  Future<UserModel> signUp(SignUpRequestModel signUpRequest) async {
    final response = await _apiClient.post(
      ApiEndpoints.customerRegister,
      data: signUpRequest.toJson(),
    );

    return UserModel.fromJson(response, UserType.customer);
  }

  @override
  Future<UserModel> verifyOtp(OtpVerificationRequestModel otpRequest) async {
    final response = await _apiClient.post(
      ApiEndpoints.customerVerifyOtp,
      data: otpRequest.toJson(),
    );

    return UserModel.fromJson(response, UserType.customer);
  }

  @override
  Future<void> resendOtp(ResendOtpRequestModel resendRequest) async {
    try {
      await _apiClient.post(
        ApiEndpoints.customerResendOtp,
        data: resendRequest.toJson(),
      );
    } catch (e) {
      throw Exception('Failed to resend OTP: $e');
    }
  }

  @override
  Future<void> forgotPassword(ForgotPasswordRequestModel forgotPasswordRequest) async {
    try {
      await _apiClient.post(
        ApiEndpoints.forgotPasswordOtp,
        data: forgotPasswordRequest.toJson(),
      );
    } catch (e) {
      throw Exception('Failed to send forgot password OTP: $e');
    }
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestModel resetPasswordRequest) async {
    try {
      await _apiClient.post(
        ApiEndpoints.resetPasswordDirectOtp,
        data: resetPasswordRequest.toJson(),
      );
    } catch (e) {
      throw Exception('Failed to reset password: $e');
    }
  }

  @override
  Future<UserModel> refreshToken({
    required String refreshToken,
    required UserType userType,
  }) async {
    // Select appropriate refresh endpoint based on user type
    final endpoint = userType == UserType.customer
        ? ApiEndpoints.customerRefresh
        : ApiEndpoints.agentRefresh;

    final response = await _apiClient.post(
      endpoint,
      data: {
        'refresh_token': refreshToken,
      },
    );

    return UserModel.fromJson(response, userType);
  }
}