import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Shared helpers for formatting and colouring submission status values.
class SubmissionStatusUtils {
  SubmissionStatusUtils._();

  /// Convert a snake_case status string to Title Case for display.
  static String formatStatus(String status) {
    return status
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  /// Return the brand colour associated with a submission status.
  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.brandGreen;
      case 'rejected':
        return Colors.red;
      case 'in_review':
      case 'pending':
        return Colors.orange;
      default:
        return AppColors.darkText;
    }
  }

  /// Format a [DateTime] as "d Mon yyyy" (e.g. "3 Apr 2026").
  static String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
