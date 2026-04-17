/// Utility class for common validation functions used across the application
class ValidationUtils {
  /// Validate email format using standard regex pattern
  /// 
  /// Returns null if email is valid, otherwise returns error message
  static String? validateEmail(String email) {
    if (email.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(email.trim())) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Check if email format is valid (returns boolean)
  ///
  /// Returns true if email is valid, false otherwise
  static bool isValidEmail(String email) {
    return validateEmail(email) == null;
  }

  /// Validate password strength — minimum 8 characters, at least one digit.
  ///
  /// Returns null if valid, otherwise returns error message.
  static String? validatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (password.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'\d').hasMatch(password)) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  /// Validate OTP — must be exactly [length] numeric digits.
  ///
  /// Returns null if valid, otherwise returns error message.
  static String? validateOtp(String otp, {int length = 6}) {
    if (otp.isEmpty) return 'OTP is required';
    if (!RegExp('^\\d{$length}\$').hasMatch(otp.trim())) {
      return 'Please enter a valid $length-digit code';
    }
    return null;
  }

  /// Validate phone number — digits only, 10–15 characters (E.164 compatible).
  ///
  /// Returns null if valid, otherwise returns error message.
  static String? validatePhone(String phone) {
    if (phone.isEmpty) return 'Phone number is required';
    final digits = phone.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (!RegExp(r'^\d{10,15}$').hasMatch(digits)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }
}