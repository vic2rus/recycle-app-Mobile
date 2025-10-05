import 'package:flutter/foundation.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/repositories/auth_repository.dart';

/// AuthState
///
/// Intent:
/// - Enumerate different authentication states for UI management.
///
/// Inputs: None (enum definition).
/// Outputs: Enum values for authentication states.
/// Side effects: None.
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// AuthProvider
///
/// Intent:
/// - Manage authentication state throughout the application using ChangeNotifier.
/// - Provides methods for login, logout, and authentication status checking.
/// - Handles loading states and error management for UI components.
///
/// Inputs:
/// - loginUseCase: Use case for login operations.
/// - authRepository: Repository for authentication operations.
///
/// Outputs: Provider instance for authentication state management.
/// Side effects: Notifies listeners when state changes.
class AuthProvider extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final AuthRepository _authRepository;

  AuthProvider({
    required LoginUseCase loginUseCase,
    required AuthRepository authRepository,
  })  : _loginUseCase = loginUseCase,
        _authRepository = authRepository;

  // Private state variables
  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;

  // Public getters
  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated && _currentUser != null;
  bool get isLoading => _state == AuthState.loading;

  /// login
  ///
  /// Intent:
  /// - Authenticate user with provided credentials and user type.
  /// - Updates authentication state and notifies listeners.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - password: User's password.
  /// - userType: Type of user (customer or agent).
  ///
  /// Outputs: Future bool indicating success or failure.
  /// Side effects: Updates state and notifies listeners.
  Future<bool> login({
    required String email,
    required String password,
    required UserType userType,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    try {
      final loginParams = LoginParams(
        email: email,
        password: password,
        userType: userType,
      );

      final user = await _loginUseCase(loginParams);
      
      _currentUser = user;
      _setState(AuthState.authenticated);
      return true;
    } on NetworkException catch (e) {
      debugPrint('🔴 SignUp NetworkException: ${e.message}');
      debugPrint('📊 Exception Type: ${e.type}');
      debugPrint('🔢 Status Code: ${e.statusCode}');
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      debugPrint('🔴 SignUp ArgumentError: ${e.message}');
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  /// logout
  ///
  /// Intent:
  /// - Sign out the current user and clear authentication state.
  /// - Removes stored user data and resets state.
  ///
  /// Inputs: None.
  /// Outputs: Future void indicating completion.
  /// Side effects: Clears user data and notifies listeners.
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      _currentUser = null;
      _setState(AuthState.unauthenticated);
      _clearError();
    } catch (e) {
      // Even if logout fails, clear local state
      _currentUser = null;
      _setState(AuthState.unauthenticated);
      _clearError();
    }
  }

  /// checkAuthenticationStatus
  ///
  /// Intent:
  /// - Check if user is currently authenticated by examining stored data.
  /// - Called during app initialization to restore authentication state.
  ///
  /// Inputs: None.
  /// Outputs: Future void indicating completion.
  /// Side effects: Updates authentication state based on stored data.
  Future<void> checkAuthenticationStatus() async {
    _setState(AuthState.loading);

    try {
      final isAuth = await _authRepository.isAuthenticated();
      
      if (isAuth) {
        final user = await _authRepository.getCurrentUser();
        if (user != null) {
          _currentUser = user;
          _setState(AuthState.authenticated);
        } else {
          _setState(AuthState.unauthenticated);
        }
      } else {
        _setState(AuthState.unauthenticated);
      }
    } catch (e) {
      _setState(AuthState.unauthenticated);
    }
  }

  /// refreshToken
  ///
  /// Intent:
  /// - Refresh the current user's access token using refresh token.
  /// - Updates stored user data with new tokens.
  ///
  /// Inputs: None (uses current user's refresh token).
  /// Outputs: Future bool indicating success or failure.
  /// Side effects: Updates user data and notifies listeners.
  Future<bool> refreshToken() async {
    if (_currentUser == null) return false;

    try {
      final updatedUser = await _authRepository.refreshToken(
        refreshToken: _currentUser!.refreshToken,
        userType: _currentUser!.userType,
      );
      
      _currentUser = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      // If refresh fails, logout user
      await logout();
      return false;
    }
  }

  /// clearError
  ///
  /// Intent:
  /// - Clear any existing error message from the state.
  /// - Used when user starts a new operation or dismisses error.
  ///
  /// Inputs: None.
  /// Outputs: None.
  /// Side effects: Clears error message and notifies listeners.
  void clearError() {
    _clearError();
    notifyListeners();
  }

  /// signUp
  ///
  /// Intent:
  /// - Register a new customer account with provided details.
  /// - Initiates the sign-up process and sends OTP for verification.
  ///
  /// Inputs:
  /// - firstName: User's first name.
  /// - lastName: User's last name.
  /// - email: User's email address.
  /// - phone: User's phone number.
  /// - password: User's password.
  /// - passwordConfirmation: Password confirmation for validation.
  /// - referralCode: Optional referral code.
  ///
  /// Outputs: Future bool indicating success or failure.
  /// Side effects: Updates state and notifies listeners.
  Future<bool> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? referralCode,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    try {
      final user = await _authRepository.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
        referralCode: referralCode,
      );
      
      _currentUser = user;
      _setState(AuthState.authenticated);
      return true;
    } on NetworkException catch (e) {
      debugPrint('🔴 VerifyOtp NetworkException: ${e.message}');
      debugPrint('📊 Exception Type: ${e.type}');
      debugPrint('🔢 Status Code: ${e.statusCode}');
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      debugPrint('🔴 VerifyOtp ArgumentError: ${e.message}');
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred during sign up. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  /// verifyOtp
  ///
  /// Intent:
  /// - Verify OTP code for account activation.
  /// - Completes the registration process.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - otpCode: The OTP code entered by the user.
  ///
  /// Outputs: Future bool indicating success or failure.
  /// Side effects: Updates user data and notifies listeners.
  Future<bool> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    try {
      final user = await _authRepository.verifyOtp(
        email: email,
        otpCode: otpCode,
      );
      
      _currentUser = user;
      _setState(AuthState.authenticated);
      return true;
    } on NetworkException catch (e) {
      debugPrint('🔴 ResendOtp NetworkException: ${e.message}');
      debugPrint('📊 Exception Type: ${e.type}');
      debugPrint('🔢 Status Code: ${e.statusCode}');
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      debugPrint('🔴 ResendOtp ArgumentError: ${e.message}');
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred during OTP verification. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  /// resendOtp
  ///
  /// Intent:
  /// - Resend OTP code to user's email address.
  /// - Allows users to request a new OTP if the previous one expired or was not received.
  ///
  /// Inputs:
  /// - email: User's email address.
  ///
  /// Outputs: Future void indicating OTP was sent successfully.
  /// Side effects: Updates loading state and triggers new OTP email to user.
  Future<void> resendOtp(String email) async {
    _setState(AuthState.loading);
    _clearError();
    try {
      await _authRepository.resendOtp(email);
      _setState(AuthState.initial);
    } on NetworkException catch (e) {
      debugPrint('🔴 ResendOtp NetworkException: ${e.message}');
      debugPrint('📊 Exception Type: ${e.type}');
      debugPrint('🔢 Status Code: ${e.statusCode}');
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } catch (e) {
      _setError('An unexpected error occurred while sending OTP. Please try again.');
      _setState(AuthState.error);
      rethrow;
    }
  }

  /// forgotPassword
  ///
  /// Intent:
  /// - Initiate forgot password flow by sending OTP to user's email.
  /// - Allows users to reset their password via email verification.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - userType: Type of user (customer, agent, admin).
  ///
  /// Outputs: Future void indicating OTP was sent successfully.
  /// Side effects: Updates loading state and triggers OTP email for password reset.
  Future<void> forgotPassword(String email, String userType) async {
    _setState(AuthState.loading);
    _clearError();
    try {
      await _authRepository.forgotPassword(email, userType);
      _setState(AuthState.initial);
    } on NetworkException catch (e) {
      debugPrint('🔴 ForgotPassword NetworkException: ${e.message}');
      debugPrint('📊 Exception Type: ${e.type}');
      debugPrint('🔢 Status Code: ${e.statusCode}');
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } catch (e) {
      _setError('An unexpected error occurred while sending reset code. Please try again.');
      _setState(AuthState.error);
      rethrow;
    }
  }

  /// resetPassword
  ///
  /// Intent:
  /// - Reset user's password using OTP verification.
  /// - Completes the forgot password flow with new password.
  ///
  /// Inputs:
  /// - email: User's email address.
  /// - otp: OTP code for verification.
  /// - password: New password.
  /// - passwordConfirmation: Password confirmation.
  ///
  /// Outputs: Future void indicating password was reset successfully.
  /// Side effects: Updates loading state and updates user's password in the system.
  Future<void> resetPassword(String email, String otp, String password, String passwordConfirmation) async {
    _setState(AuthState.loading);
    _clearError();
    try {
      await _authRepository.resetPassword(email, otp, password, passwordConfirmation);
      _setState(AuthState.initial);
    } on NetworkException catch (e) {
      debugPrint('🔴 ResetPassword NetworkException: ${e.message}');
      debugPrint('📊 Exception Type: ${e.type}');
      debugPrint('🔢 Status Code: ${e.statusCode}');
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } catch (e) {
      _setError('An unexpected error occurred while resetting password. Please try again.');
      _setState(AuthState.error);
      rethrow;
    }
  }

  // Private helper methods
  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
  }

  void _clearError() {
    _errorMessage = null;
  }
}