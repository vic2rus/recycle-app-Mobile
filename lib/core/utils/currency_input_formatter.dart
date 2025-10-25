import 'package:flutter/services.dart';
import 'number_formatter.dart';

/// Custom TextInputFormatter that formats currency input with naira symbol and commas.
/// Displays formatted text like "₦1,234.56" while maintaining numeric values internally.
class CurrencyInputFormatter extends TextInputFormatter {
  static const String _nairaSymbol = '₦';
  
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Allow empty input
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Extract only digits and a single decimal point
    String cleaned = newValue.text.replaceAll(RegExp(r'[^\d.]'), '');
    final int firstDot = cleaned.indexOf('.');

    String integerPart;
    String decimalPart;

    if (firstDot >= 0) {
      integerPart = cleaned.substring(0, firstDot);
      decimalPart = cleaned.substring(firstDot + 1).replaceAll('.', '');
    } else {
      integerPart = cleaned;
      decimalPart = '';
    }

    // Normalize leading zeros in the integer part while allowing a single zero
    integerPart = integerPart.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (integerPart.isEmpty) {
      integerPart = '0';
    }

    // Format integer part with commas without altering decimal zeros
    final int intValue = int.tryParse(integerPart) ?? 0;
    final String formattedInteger = NumberFormatter.formatWithCommas(intValue);
    final String formattedText = decimalPart.isNotEmpty
        ? '$_nairaSymbol$formattedInteger.$decimalPart'
        : '$_nairaSymbol$formattedInteger';

    // Calculate cursor position
    final int cursorOffset = _calculateCursorPosition(
      oldValue.text,
      newValue.text,
      formattedText,
      newValue.selection.baseOffset,
    );

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }
  
  /// Calculates the appropriate cursor position after formatting.
  int _calculateCursorPosition(
    String oldText,
    String newText,
    String formattedText,
    int originalCursor,
  ) {
    // If cursor is at the end, place it at the end of formatted text
    if (originalCursor >= newText.length) {
      return formattedText.length;
    }
    
    // Count digits before cursor in the new text
    int digitsBeforeCursor = 0;
    for (int i = 0; i < originalCursor && i < newText.length; i++) {
      if (RegExp(r'\d').hasMatch(newText[i])) {
        digitsBeforeCursor++;
      }
    }
    
    // Find position in formatted text after the same number of digits
    int currentDigits = 0;
    for (int i = 0; i < formattedText.length; i++) {
      if (RegExp(r'\d').hasMatch(formattedText[i])) {
        currentDigits++;
        if (currentDigits == digitsBeforeCursor) {
          return i + 1;
        }
      }
    }
    
    // Default to end of text
    return formattedText.length;
  }
  
  /// Extracts the numeric value from formatted currency text.
  /// Example: "₦1,234.56" -> 1234.56
  static double getNumericValue(String formattedText) {
    if (formattedText.isEmpty) return 0.0;
    
    // Remove naira symbol and commas
    String numericText = formattedText
        .replaceAll(_nairaSymbol, '')
        .replaceAll(',', '')
        .trim();
    
    return double.tryParse(numericText) ?? 0.0;
  }
  
  /// Formats a numeric value to currency display format.
  /// Example: 1234.56 -> "₦1,234.56"
  static String formatCurrency(double value) {
    if (value == 0) return '';
    return '$_nairaSymbol${NumberFormatter.formatWithCommas(value)}';
  }
}