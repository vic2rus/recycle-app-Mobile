/// Utility class for string formatting operations.
class StringFormatter {
  /// Capitalize the first letter of a word while keeping the rest lowercase.
  /// 
  /// Returns an empty string if [text] is null or empty.
  /// For single character strings, returns the uppercase version.
  /// For multi-character strings, capitalizes the first letter and lowercases the rest.
  static String capitalizeFirstLetter(String? text) {
    if (text == null || text.isEmpty) return '';
    if (text.length == 1) return text.toUpperCase();
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
}