import 'package:flutter/foundation.dart';
import '../../../../core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import 'package:recycler_app_mobile/main.dart' show navigatorKey;
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/features/customer/history/presentation/providers/transactions_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Enum representing different authentication states for UI management
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Provider for managing authentication state and operations throughout the application
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  AuthProvider({
    required AuthRepository authRepository,
  }) : _authRepository = authRepository;
  // Private state variables
  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;
  bool _isCheckingAuth = false;

  // Public getters
  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated && _currentUser != null;
  bool get isLoading => _state == AuthState.loading;
  bool get isCheckingAuth => _isCheckingAuth;

  // Authenticate user with provided credentials and user type
  Future<bool> login({
    required String email,
    required String password,
    required UserType userType,
  }) async {
    // Validate inputs
    if (email.isEmpty || password.isEmpty) {
      _state = AuthState.error;
      _errorMessage = 'Email and password are required';
      notifyListeners();
      return false;
    }

    _state = AuthState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.login(
        email: email,
        password: password,
        userType: userType,
      );
      
      _currentUser = user;
      _state = AuthState.authenticated;
      _errorMessage = null;
      if (kDebugMode) {
        print('AuthProvider: Login successful for ${user.userType.name} user: ${user.email}');
      }
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      _state = AuthState.error;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } on ArgumentError catch (e) {
      _state = AuthState.error;
      _errorMessage = e.message ?? 'Invalid credentials';
      notifyListeners();
      return false;
    } catch (e) {
      _state = AuthState.error;
      _errorMessage = 'An unexpected error occurred. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // Sign out the current user and clear authentication state
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      _currentUser = null;
      _setState(AuthState.unauthenticated);
      _clearError();
      _resetUserScopedProviders();
    } catch (e) {
      // Even if logout fails, clear local state
      _currentUser = null;
      _setState(AuthState.unauthenticated);
      _clearError();
      _resetUserScopedProviders();
    }
  }

  // Check if user is currently authenticated by examining stored data
  Future<void> checkAuthenticationStatus() async {
    if (kDebugMode) {
      print('AuthProvider: Starting authentication check...');
    }
    _isCheckingAuth = true;
    _setState(AuthState.loading);

    try {
      final isAuth = await _authRepository.isAuthenticated();
      if (kDebugMode) {
        print('AuthProvider: isAuthenticated = $isAuth');
      }
      
      if (isAuth) {
        final user = await _authRepository.getCurrentUser();
        if (kDebugMode) {
          print('AuthProvider: getCurrentUser = ${user != null ? 'found' : 'null'}');
        }
        if (user != null) {
          _currentUser = user;
          _setState(AuthState.authenticated);
          if (kDebugMode) {
            print('AuthProvider: Set state to authenticated');
          }
        } else {
          _setState(AuthState.unauthenticated);
          if (kDebugMode) {
            print('AuthProvider: Set state to unauthenticated (user null)');
          }
        }
      } else {
        _setState(AuthState.unauthenticated);
        if (kDebugMode) {
          print('AuthProvider: Set state to unauthenticated (not auth)');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('AuthProvider: Error during auth check: $e');
      }
      _setState(AuthState.unauthenticated);
    } finally {
      _isCheckingAuth = false;
      notifyListeners();
    }
  }

  /// Clear state for providers that cache user-specific data.
  void _resetUserScopedProviders() {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;
    
    // Transactions history
    final txProv = ctx.read<TransactionsProvider>();
    txProv.reset();
    
    // Clear dashboard cache on logout
    _clearDashboardCache();
    
    // Add similar resets here as needed for other user-scoped providers.
  }

  /// Clear dashboard cache from SharedPreferences
  void _clearDashboardCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('dashboard_data');
      await prefs.remove('dashboard_cache_timestamp');
    } catch (e) {
      // Silently handle cache clearing errors
      if (kDebugMode) {
        print('Failed to clear dashboard cache: $e');
      }
    }
  }

  // Refresh the current user's access token using refresh token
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

  // Clear any existing error message from the state
  void clearError() {
    _clearError();
    notifyListeners();
  }

  // Register a new customer account with provided details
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
      await _authRepository.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        password: password,
        passwordConfirmation: passwordConfirmation,
        referralCode: referralCode,
      );
      
      _setState(AuthState.initial);
      return true;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred during sign up. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  // Register a new agent account for admin approval
  Future<bool> signUpAgent({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required int locationId,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    try {
      await _authRepository.signUpAgent(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        locationId: locationId,
      );
      
      _setState(AuthState.initial);
      return true;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred during agent registration. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  // Verify OTP code for account activation
  Future<bool> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    try {
      await _authRepository.verifyOtp(
        email: email,
        otpCode: otpCode,
      );
      
      _setState(AuthState.initial);
      return true;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred during OTP verification. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  // Resend OTP code to user's email address
  Future<void> resendOtp(String email) async {
    _setState(AuthState.loading);
    _clearError();
    try {
      await _authRepository.resendOtp(email);
      _setState(AuthState.initial);
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } catch (e) {
      _setError('An unexpected error occurred while sending OTP. Please try again.');
      _setState(AuthState.error);
      rethrow;
    }
  }

  // Initiate forgot password flow by sending OTP to user's email
  Future<void> forgotPassword(String email) async {
    _setState(AuthState.loading);
    _clearError();
    try {
      await _authRepository.forgotPassword(email);
      _setState(AuthState.initial);
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } catch (e) {
      _setError('An unexpected error occurred while sending reset code. Please try again.');
      _setState(AuthState.error);
      rethrow;
    }
  }

  // Reset user's password using OTP verification
  Future<void> resetPassword(String email, String otp, String password, String passwordConfirmation) async {
    _setState(AuthState.loading);
    _clearError();
    try {
      await _authRepository.resetPassword(email, otp, password, passwordConfirmation);
      _setState(AuthState.initial);
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      rethrow;
    } catch (e) {
      _setError('An unexpected error occurred while resetting password. Please try again.');
      _setState(AuthState.error);
      rethrow;
    }
  }

  // Change user's password while authenticated
  Future<bool> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setState(AuthState.loading);
    _clearError();
    try {
      final user = await _authRepository.changePassword(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      _currentUser = user;
      _setState(AuthState.authenticated);
      return true;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred while changing password. Please try again.');
      _setState(AuthState.error);
      return false;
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



  // Update customer's profile information
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    String? avatarBase64,
    String? gender,
  }) async {
    _setState(AuthState.loading);
    _clearError();

    try {
      final updatedUser = await _authRepository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        avatarBase64: avatarBase64,
        gender: gender,
      );

      _currentUser = updatedUser;
      _setState(AuthState.authenticated);
      return true;
    } on NetworkException catch (e) {
      final msg = e.statusCode != null
          ? '${e.message} (code: ${e.statusCode}, endpoint: ${ApiEndpoints.customerProfile})'
          : e.message;
      _setError(msg);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred while updating profile. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  }