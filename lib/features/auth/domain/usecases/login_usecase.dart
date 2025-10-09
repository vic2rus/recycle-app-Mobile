import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// LoginParams
///
/// Intent:
/// - Data class to encapsulate login parameters for the use case.
/// - Ensures type safety and clear parameter passing.
///
/// Inputs:
/// - email: User's email address.
/// - password: User's password.
/// - userType: Type of user attempting to login.
///
/// Outputs: Immutable parameter object.
/// Side effects: None.
class LoginParams {
  final String email;
  final String password;
  final UserType userType;

  const LoginParams({
    required this.email,
    required this.password,
    required this.userType,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginParams &&
        other.email == email &&
        other.password == password &&
        other.userType == userType;
  }

  @override
  int get hashCode => Object.hash(email, password, userType);

  @override
  String toString() {
    return 'LoginParams(email: $email, userType: $userType)';
  }
}

/// LoginUseCase
///
/// Intent:
/// - Encapsulates the business logic for user authentication.
/// - Validates input parameters and delegates to repository.
/// - Follows Clean Architecture use case pattern.
///
/// Inputs:
/// - authRepository: Repository for authentication operations.
///
/// Outputs: Use case instance for login operations.
/// Side effects: None (constructor only).
class LoginUseCase {
  final AuthRepository _authRepository;

  const LoginUseCase(this._authRepository);

  /// call
  ///
  /// Intent:
  /// - Execute the login use case with provided parameters.
  /// - Validates input and performs authentication through repository.
  ///
  /// Inputs:
  /// - params: LoginParams containing email, password, and user type.
  ///
  /// Outputs:
  /// - Future User: Authenticated user entity on success.
  ///
  /// Side effects: May store authentication tokens through repository.
  Future<User> call(LoginParams params) async {
    // Validate email format
    if (!_isValidEmail(params.email)) {
      throw ArgumentError('Invalid email format');
    }

    // Validate password length
    if (params.password.isEmpty || params.password.length < 6) {
      throw ArgumentError('Password must be at least 6 characters long');
    }

    // Delegate to repository
    return await _authRepository.login(
      email: params.email.trim().toLowerCase(),
      password: params.password,
      userType: params.userType,
    );
  }

  /// _isValidEmail
  ///
  /// Intent:
  /// - Validate email format using regular expression.
  /// - Ensures basic email structure compliance.
  ///
  /// Inputs:
  /// - email: Email string to validate.
  ///
  /// Outputs:
  /// - bool: True if email format is valid, false otherwise.
  ///
  /// Side effects: None.
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email.trim());
  }
}