import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/enums/submission_status.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Shared helpers for formatting and colouring submission status values.
class SubmissionStatusUtils {
  SubmissionStatusUtils._();

  /// Convert a [SubmissionStatus] to a Title Case display string.
  static String formatStatus(SubmissionStatus status) {
    return status.apiValue
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  /// Return the brand colour associated with a [SubmissionStatus].
  static Color statusColor(SubmissionStatus status) {
    switch (status) {
      case SubmissionStatus.approved:
        return AppColors.brandGreen;
      case SubmissionStatus.rejected:
        return Colors.red;
      case SubmissionStatus.inReview:
      case SubmissionStatus.pending:
        return Colors.orange;
      case SubmissionStatus.unknown:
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
