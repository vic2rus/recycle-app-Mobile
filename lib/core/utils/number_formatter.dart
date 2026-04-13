/// Utility class for formatting numbers and handling pluralization in the recycler app.
class NumberFormatter {
  /// Formats a number with comma separators for thousands.
  /// Example: 1234567 -> "1,234,567"
  static String formatWithCommas(num? value) {
    if (value == null) return '0';
    
    // Convert to string and handle decimal places
    String numStr = value.toString();
    List<String> parts = numStr.split('.');
    String integerPart = parts[0];
    String decimalPart = parts.length > 1 ? '.${parts[1]}' : '';
    
    // Add commas to integer part
    String formatted = '';
    for (int i = 0; i < integerPart.length; i++) {
      if (i > 0 && (integerPart.length - i) % 3 == 0) {
        formatted += ',';
      }
      formatted += integerPart[i];
    }
    
    return formatted + decimalPart;
  }

  /// Formats currency values with comma separators.
  /// Shows whole numbers when there are no decimals, shows decimals when there are fractional parts.
  /// Example: 1234.0 -> "1,234", 1234.56 -> "1,234.56"
  static String formatCurrency(num? value) {
    if (value == null) return '0';
    
    // Check if the value has a fractional part
    if (value == value.truncate()) {
      // No fractional part, format as integer
      return formatWithCommas(value.truncate());
    } else {
      // Has fractional part, format with decimals
      return formatWithCommas(value);
    }
  }

  /// Returns the correct pluralized form of a word based on count.
  /// Example: pluralize(1, 'Unit', 'Units') -> "Unit"
  /// Example: pluralize(5, 'Unit', 'Units') -> "Units"
  static String pluralize(int count, String singular, String plural) {
    return count == 1 ? singular : plural;
  }

  /// Formats a count with its appropriate unit text.
  /// Example: formatCountWithUnit(1, 'Unit', 'Units') -> "1 Unit"
  /// Example: formatCountWithUnit(5, 'Unit', 'Units') -> "5 Units"
  static String formatCountWithUnit(int? count, String singular, String plural) {
    final actualCount = count ?? 0;
    final formattedCount = formatWithCommas(actualCount);
    final unitText = pluralize(actualCount, singular, plural);
    return '$formattedCount $unitText';
  }
}