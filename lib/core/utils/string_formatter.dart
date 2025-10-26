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

  static String titleCase(String? text) {
    if (text == null) return '';
    final trimmed = text.trim();
    if (trimmed.isEmpty) return '';
    final words = trimmed.split(RegExp(r'\s+'));
    final cased = words.map((word) {
      // Handle hyphenated words individually
      final parts = word.split('-');
      return parts.map((p) => capitalizeFirstLetter(p)).join('-');
    }).join(' ');
    return cased;
  }
}