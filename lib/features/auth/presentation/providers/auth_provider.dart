import 'package:flutter/material.dart';
import '../../../../core/network/network_exceptions.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';
import '../../domain/repositories/auth_repository.dart';
import 'package:recycler_app_mobile/core/network/api_endpoints.dart';
import 'package:recycler_app_mobile/core/navigation/navigator_key.dart';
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
  bool _biometricPromptShownThisSession = false;
  /// Set after login when the account has a pending deletion. Cleared once consumed by the UI.
  DateTime? _pendingDeletionDate;

  // Public getters
  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated && _currentUser != null;
  bool get isLoading => _state == AuthState.loading;
  bool get isCheckingAuth => _isCheckingAuth;
  /// Non-null after a successful login when the account has a pending deletion scheduled.
  DateTime? get pendingDeletionDate => _pendingDeletionDate;

  /// Consumes the pending deletion date, clearing it after the UI reads it once.
  DateTime? consumePendingDeletionDate() {
    final date = _pendingDeletionDate;
    _pendingDeletionDate = null;
    return date;
  }

  /// Seeds authenticated state directly for widget/unit tests.
  // ignore: invalid_use_of_visible_for_testing_member
  void seedForTest({required User user, DateTime? pendingDeletion}) {
    _currentUser = user;
    _state = AuthState.authenticated;
    _pendingDeletionDate = pendingDeletion;
    notifyListeners();
  }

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
      _pendingDeletionDate = user.deletionScheduledAt;
      _state = AuthState.authenticated;
      _errorMessage = null;
      notifyListeners();

      // Validate biometric credentials (clears if mismatch)
      await validateBiometricCredentials(
        email: user.email,
        userType: user.userType,
        refreshToken: user.refreshToken,
      );
      
      // Biometric auto-prompt will be handled by home screen
      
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
      // Do NOT clear biometric credentials on logout - they persist for next login
      _currentUser = null;
      _pendingDeletionDate = null;
      _setState(AuthState.unauthenticated);
      _clearError();
      _resetUserScopedProviders();
      _biometricPromptShownThisSession = false; // Reset for next login
    } catch (e) {
      // Even if logout fails, clear local state
      _currentUser = null;
      _pendingDeletionDate = null;
      _setState(AuthState.unauthenticated);
      _clearError();
      _resetUserScopedProviders();
      _biometricPromptShownThisSession = false; // Reset for next login
    }
  }

  // Check if user is currently authenticated by examining stored data
  Future<void> checkAuthenticationStatus() async {
    _isCheckingAuth = true;
    _setState(AuthState.loading);

    try {
      final isAuth = await _authRepository.isAuthenticated();
      
      if (isAuth) {
        final user = await _authRepository.getCurrentUser();
        if (user != null) {
          // Set current user BEFORE validation so token provider has access to it
          _currentUser = user;
          notifyListeners(); // Notify to update token provider
          
          // Verify token validity with server before setting authenticated state
          try {
            // Attempt to fetch fresh profile - this verifies the token
            final freshUser = await _authRepository.fetchProfile(userType: user.userType);
            
            // If successful, update local user with fresh data
            _currentUser = freshUser;
            _setState(AuthState.authenticated);
          } on NetworkException catch (e) {
            // If 401 Unauthorized, the token is invalid/expired
            if (e.statusCode == 401) {
              // Force logout to clear invalid token
              await logout();
              // State is already set to unauthenticated by logout()
            } else {
              // For other errors (e.g. no internet), allow access with cached user
              // This ensures offline support works
              _currentUser = user;
              _setState(AuthState.authenticated);
            }
          } catch (e) {
            // For unexpected errors, also allow access to be safe (prevent lockout)
            _currentUser = user;
            _setState(AuthState.authenticated);
          }
        } else {
          _setState(AuthState.unauthenticated);
        }
      } else {
        _setState(AuthState.unauthenticated);
      }
    } catch (e) {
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
      _setError(e.message?.toString() ?? 'Invalid input');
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
      _setError(e.message?.toString() ?? 'Invalid input');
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
      _setError(e.message?.toString() ?? 'Invalid input');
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
      _setError(e.message?.toString() ?? 'Invalid input');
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
      _setError(e.message?.toString() ?? 'Invalid input');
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
      _setError(e.message?.toString() ?? 'Invalid input');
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
      _setError(e.message?.toString() ?? 'Invalid input');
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



  // Update user's profile information (customer or agent)
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    String? avatarBase64,
    String? gender,
  }) async {
    if (_currentUser == null) {
      _setError('No user logged in');
      return false;
    }

    _setState(AuthState.loading);
    _clearError();

    try {
      final updatedUser = await _authRepository.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        avatarBase64: avatarBase64,
        gender: gender,
        userType: _currentUser!.userType,
      );

      _currentUser = updatedUser;
      _setState(AuthState.authenticated);
      return true;
    } on NetworkException catch (e) {
      final endpoint = _currentUser!.userType == UserType.customer 
          ? ApiEndpoints.customerProfile 
          : ApiEndpoints.agentProfile;
      final msg = e.statusCode != null
          ? '${e.message} (code: ${e.statusCode}, endpoint: $endpoint)'
          : e.message;
      _setError(msg);
      _setState(AuthState.error);
      return false;
    } on ArgumentError catch (e) {
      _setError(e.message?.toString() ?? 'Invalid input');
      _setState(AuthState.error);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred while updating profile. Please try again.');
      _setState(AuthState.error);
      return false;
    }
  }

  // Fetch the latest profile data from the server for the current user
  Future<bool> fetchProfile() async {
    if (_currentUser == null) {
      _setError('No user logged in');
      return false;
    }

    try {
      final updatedUser = await _authRepository.fetchProfile(
        userType: _currentUser!.userType,
      );

      _currentUser = updatedUser;
      notifyListeners();
      return true;
    } on NetworkException catch (e) {
      final endpoint = _currentUser!.userType == UserType.customer 
          ? ApiEndpoints.customerProfile 
          : ApiEndpoints.agentProfile;
      final msg = e.statusCode != null
          ? '${e.message} (code: ${e.statusCode}, endpoint: $endpoint)'
          : e.message;
      _setError(msg);
      return false;
    } on ArgumentError catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred while fetching profile. Please try again.');
      return false;
    }
  }

  // Validate password by attempting login
  // Enable biometric authentication for the current user
  Future<bool> enableBiometricAuth() async {
    if (_currentUser == null) {
      _setError('No user logged in');
      return false;
    }

    _clearError();

    try {
      final success = await _authRepository.enableBiometric(
        email: _currentUser!.email,
        userType: _currentUser!.userType,
        refreshToken: _currentUser!.refreshToken,
      );
      return success;
    } catch (e) {
      _setError('Failed to enable biometric authentication. Please try again.');
      return false;
    }
  }

  // Login using biometric authentication
  Future<bool> loginWithBiometric() async {
    _setState(AuthState.loading);
    _clearError();

    try {
      final user = await _authRepository.loginWithBiometric();
      
      if (user == null) {
        _setState(AuthState.unauthenticated);
        _setError('Biometric authentication failed');
        return false;
      }

      _currentUser = user;
      
      // Fetch fresh profile data after successful biometric login
      try {
        final freshProfile = await _authRepository.fetchProfile(userType: user.userType);
        _currentUser = freshProfile;
      } catch (e) {
        // Continue with login even if profile fetch fails
      }
      
      _setState(AuthState.authenticated);
      _clearError();
      
      return true;
    } catch (e) {
      _setState(AuthState.error);
      _setError('Biometric authentication failed. Please try again.');
      return false;
    }
  }

  // Validate biometric credentials and clear if mismatch
  Future<void> validateBiometricCredentials({
    required String email,
    required UserType userType,
    required String refreshToken,
  }) async {
    try {
      await _authRepository.validateBiometricCredentials(
        email: email,
        userType: userType,
        refreshToken: refreshToken,
      );
    } catch (e) {
      // Silently handle biometric validation errors
    }
  }

  // Disable biometric authentication
  Future<void> disableBiometric() async {
    try {
      await _authRepository.disableBiometric();
    } catch (e) {
      // Silently handle disable biometric errors
    }
  }

  /// Schedule account for deletion in 30 days.
  ///
  /// On success: clears local session, sets state to unauthenticated,
  /// and returns the scheduled deletion DateTime so the UI can display it
  /// before navigating away.
  ///
  /// Returns null on failure — errorMessage will contain the reason.
  Future<DateTime?> scheduleAccountDeletion({required String password}) async {
    _setState(AuthState.loading);
    _clearError();

    try {
      final deletionDate = await _authRepository.scheduleAccountDeletion(
        password: password,
      );

      // Session is cleared by the repository; reset provider state
      _currentUser = null;
      _setState(AuthState.unauthenticated);
      _clearError();
      _resetUserScopedProviders();
      _biometricPromptShownThisSession = false;

      return deletionDate;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.error);
      return null;
    } on ArgumentError catch (e) {
      _setError(e.message?.toString() ?? 'Invalid input');
      _setState(AuthState.error);
      return null;
    } catch (e) {
      _setError('An unexpected error occurred. Please try again.');
      _setState(AuthState.error);
      return null;
    }
  }

  /// Cancel a pending account deletion. Clears the pending deletion date on success.
  Future<bool> cancelAccountDeletion() async {
    _setState(AuthState.loading);
    _clearError();
    try {
      await _authRepository.cancelAccountDeletion();
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(deletionScheduledAt: null);
      }
      _pendingDeletionDate = null;
      _setState(AuthState.authenticated);
      return true;
    } on NetworkException catch (e) {
      _setError(e.message);
      _setState(AuthState.authenticated);
      return false;
    } catch (e) {
      _setError('Failed to cancel account deletion. Please try again.');
      _setState(AuthState.authenticated);
      return false;
    }
  }

  // Show confirmation dialog before enabling biometric
  Future<bool> _showBiometricEnableDialog(BiometricService service) async {
    final typeName = await service.getBiometricTypeName();
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return false;
    
    final result = await showDialog<bool>(
      context: ctx,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('Enable $typeName?'),
        content: Text('Do you want to enable $typeName to log in faster next time?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not Now'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }

  // Auto-prompt biometric on home screen (first time after login)
  Future<void> maybePromptBiometricOnHome(BiometricService biometricService) async {
    // Only prompt if user is logged in
    if (_currentUser == null) return;
    // Prevent duplicate prompts in same session
    if (_biometricPromptShownThisSession) return;
    _biometricPromptShownThisSession = true;
    
    try {
      // Check if biometric is available and enrolled
      final isAvailable = await biometricService.isAvailable();
      final isEnrolled = await biometricService.isEnrolled();
      final isEnabled = biometricService.isEnabled();
      
      // Only prompt if available, enrolled, but not yet enabled
      if (isAvailable && isEnrolled && !isEnabled) {
        // Show confirmation dialog first
        final confirmed = await _showBiometricEnableDialog(biometricService);
        if (!confirmed) return;
        
        // Then show device biometric prompt
        final authenticated = await biometricService.authenticate(
          reason: 'Enable biometric login for faster access',
        );
        
        if (authenticated) {
          // Save credentials directly (already authenticated, skip second prompt)
          await biometricService.saveCredentials(
            email: _currentUser!.email,
            userType: _currentUser!.userType,
            refreshToken: _currentUser!.refreshToken,
          );
        }
      }
    } catch (e) {
      // Silently fail - auto-prompt is optional
    }
  }

  }