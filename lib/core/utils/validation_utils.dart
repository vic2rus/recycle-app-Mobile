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
}