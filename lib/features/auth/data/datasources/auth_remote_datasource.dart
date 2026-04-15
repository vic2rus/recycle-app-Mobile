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

  /// Schedule account for deletion in 30 days. Returns the scheduled deletion date.
  /// Throws on wrong password (422) or network error.
  Future<DateTime> scheduleAccountDeletion({
    required String password,
    required UserType userType,
  });

  /// Cancel a previously scheduled account deletion.
  /// Throws on wrong password, no deletion scheduled, or network error.
  Future<void> cancelAccountDeletion({required UserType userType});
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
    await _apiClient.post(
      ApiEndpoints.customerResendOtp,
      data: resendRequest.toJson(),
    );
  }

  @override
  Future<void> forgotPassword(ForgotPasswordRequestModel forgotPasswordRequest) async {
    await _apiClient.post(
      ApiEndpoints.forgotPasswordOtp,
      data: forgotPasswordRequest.toJson(),
    );
  }

  @override
  Future<void> resetPassword(ResetPasswordRequestModel resetPasswordRequest) async {
    await _apiClient.post(
      ApiEndpoints.resetPasswordDirectOtp,
      data: resetPasswordRequest.toJson(),
    );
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

  @override
  Future<DateTime> scheduleAccountDeletion({
    required String password,
    required UserType userType,
  }) async {
    final endpoint = userType == UserType.customer
        ? ApiEndpoints.customerAccount
        : ApiEndpoints.agentAccount;

    final response = await _apiClient.delete(
      endpoint,
      data: {'password': password},
    );

    // Response shape: { "data": { "scheduled": true, "deletion_date": "<ISO8601>" } }
    final deletionDateStr = response['data']?['deletion_date'] as String? ??
        response['deletion_date'] as String?;

    if (deletionDateStr == null) {
      throw Exception('Missing deletion_date in server response.');
    }

    return DateTime.parse(deletionDateStr).toLocal();
  }

  @override
  Future<void> cancelAccountDeletion({required UserType userType}) async {
    final endpoint = userType == UserType.customer
        ? ApiEndpoints.customerAccountCancel
        : ApiEndpoints.agentAccountCancel;

    await _apiClient.post(endpoint);
  }
}