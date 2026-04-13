import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import '../models/login_request_model.dart';
import '../models/sign_up_request_model.dart';
import '../models/agent_sign_up_request_model.dart';
import '../models/otp_verification_request_model.dart';
import '../models/forgot_password_request_model.dart';
import '../models/user_model.dart';
import '../models/update_profile_request_model.dart';
import '../models/change_password_request_model.dart';

/// Handle all authentication-related API calls and abstract API communication details from repository layer.
abstract class AuthRemoteDataSource {
  /// Authenticate user with email and password via appropriate API endpoint.
  Future<UserModel> login({
    required String email,
    required String password,
    required UserType userType,
  });

  /// Refresh user's access token using refresh token.
  Future<UserModel> refreshToken({
    required String refreshToken,
    required UserType userType,
  });

  /// Register a new customer account with provided details and send OTP to user's email for verification.
  Future<void> signUp(SignUpRequestModel signUpRequest);

  /// Register a new agent account with provided details for admin approval.
  Future<void> signUpAgent(AgentSignUpRequestModel agentSignUpRequest);

  /// Verify OTP code for account activation or password reset.
  Future<void> verifyOtp(OtpVerificationRequestModel otpRequest);

  /// Resend OTP code to user's email address.
  Future<void> resendOtp(ResendOtpRequestModel resendRequest);

  /// Initiate forgot password flow by sending OTP to user's email.
  Future<void> forgotPassword(ForgotPasswordRequestModel forgotPasswordRequest);

  /// Reset user's password using OTP verification.
  Future<void> resetPassword(ResetPasswordRequestModel resetPasswordRequest);

  /// Change user's password while authenticated.
  Future<UserModel> changePassword(ChangePasswordRequestModel request);

  /// Update user's profile information (customer or agent).
  Future<UserModel> updateProfile(UpdateProfileRequestModel request, UserType userType);

  /// Fetch the latest profile data from the server for the current user.
  Future<UserModel> fetchProfile(UserType userType);
}

/// Concrete implementation of AuthRemoteDataSource using ApiClient for HTTP operations.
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

    try {
      final response = await _apiClient.post(
        endpoint,
        data: request.toJson(),
      );

      final userModel = UserModel.fromJson(response, userType);
      
      return userModel;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> signUp(SignUpRequestModel signUpRequest) async {
    await _apiClient.post(
      ApiEndpoints.customerRegister,
      data: signUpRequest.toJson(),
    );
    // No user data returned - only customer_id and email
  }

  @override
  Future<void> signUpAgent(AgentSignUpRequestModel agentSignUpRequest) async {
    await _apiClient.post(
      ApiEndpoints.agentRegister,
      data: agentSignUpRequest.toJson(),
    );
    // No user data returned - agent account pending admin approval
  }

  @override
  Future<void> verifyOtp(OtpVerificationRequestModel otpRequest) async {
    await _apiClient.post(
      ApiEndpoints.customerVerifyOtp,
      data: otpRequest.toJson(),
    );
    // No user data returned - user must login to get tokens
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
  Future<UserModel> changePassword(ChangePasswordRequestModel request) async {
    final response = await _apiClient.post(
      ApiEndpoints.changePassword,
      data: request.toJson(),
    );
    // Infer user type from response when available; fallback to customer
    return UserModel.fromJson(response, UserType.customer);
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
      headers: {
        'Authorization': 'Bearer $refreshToken',
      },
    );

    return UserModel.fromJson(response, userType);
  }

  @override
  Future<UserModel> updateProfile(UpdateProfileRequestModel request, UserType userType) async {
    // Select appropriate endpoint based on user type
    final endpoint = userType == UserType.customer
        ? ApiEndpoints.customerProfile
        : ApiEndpoints.agentProfile;
    
    final response = await _apiClient.put(
      endpoint,
      data: request.toJson(),
    );
    return UserModel.fromJson(response, userType);
  }

  @override
  Future<UserModel> fetchProfile(UserType userType) async {
    // Select appropriate endpoint based on user type
    final endpoint = userType == UserType.customer
        ? ApiEndpoints.customerProfile
        : ApiEndpoints.agentProfile;
    
    final response = await _apiClient.get(endpoint);
    return UserModel.fromJson(response, userType);
  }
}