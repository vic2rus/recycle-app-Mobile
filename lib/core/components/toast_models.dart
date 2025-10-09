import 'package:flutter/material.dart';

/// Defines the different types of toast notifications available in the app.
///
/// Intent:
/// - Provide semantic meaning to different notification states.
/// - Enable consistent styling and behavior based on notification type.
///
/// Usage:
/// - Use ToastType.success for positive feedback (e.g., "Item saved successfully")
/// - Use ToastType.error for error states (e.g., "Network connection failed")
/// - Use ToastType.warning for cautionary messages (e.g., "Battery low")
/// - Use ToastType.info for general information (e.g., "New feature available")
enum ToastType {
  success,
  error,
  warning,
  info,
}

/// Defines how a toast notification should be dismissed.
///
/// Intent:
/// - Control user interaction requirements for different notification priorities.
/// - Provide flexibility in notification persistence based on importance.
///
/// Usage:
/// - Use ToastDismissalType.auto for non-critical notifications that disappear automatically
/// - Use ToastDismissalType.manual for important messages requiring user acknowledgment
/// - Use ToastDismissalType.persistent for critical alerts that need explicit action
enum ToastDismissalType {
  /// Toast automatically disappears after a set duration
  auto,
  
  /// Toast requires user tap to dismiss but has a close button
  manual,
  
  /// Toast stays until explicitly dismissed, no auto-dismiss timer
  persistent,
}

/// Represents a toast notification with all its properties and behavior.
///
/// Intent:
/// - Encapsulate all data needed to display and manage a toast notification.
/// - Provide a clean interface for creating different types of notifications.
///
/// Inputs:
/// - [message]: The text content to display in the toast
/// - [type]: The semantic type determining styling and icon
/// - [dismissalType]: How the toast should be dismissed
/// - [duration]: How long auto-dismiss toasts should remain visible
/// - [showIcon]: Whether to display an icon based on the toast type
/// - [actionText]: Optional action button text (e.g., "Undo", "Retry")
/// - [onActionPressed]: Callback for when action button is tapped
/// - [onDismissed]: Callback for when toast is dismissed
///
/// Usage:
/// ```dart
/// final successToast = ToastNotification(
///   message: "Profile updated successfully!",
///   type: ToastType.success,
///   dismissalType: ToastDismissalType.auto,
/// );
/// 
/// final errorToast = ToastNotification(
///   message: "Failed to save changes",
///   type: ToastType.error,
///   dismissalType: ToastDismissalType.manual,
///   actionText: "Retry",
///   onActionPressed: () => _retryOperation(),
/// );
/// ```
class ToastNotification {
  final String message;
  final ToastType type;
  final ToastDismissalType dismissalType;
  final Duration duration;
  final bool showIcon;
  final String? actionText;
  final VoidCallback? onActionPressed;
  final VoidCallback? onDismissed;
  final String? id;

  const ToastNotification({
    required this.message,
    required this.type,
    this.dismissalType = ToastDismissalType.auto,
    this.duration = const Duration(seconds: 4),
    this.showIcon = true,
    this.actionText,
    this.onActionPressed,
    this.onDismissed,
    this.id,
  });

  /// Creates a success toast with auto-dismiss behavior.
  ///
  /// Intent:
  /// - Provide a convenient factory for positive feedback notifications.
  ///
  /// Inputs:
  /// - [message]: Success message to display
  /// - [duration]: Optional custom duration (defaults to 3 seconds)
  /// - [actionText]: Optional action button text
  /// - [onActionPressed]: Optional action callback
  ///
  /// Outputs:
  /// - ToastNotification configured for success display
  factory ToastNotification.success({
    required String message,
    Duration duration = const Duration(seconds: 3),
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
  }) {
    return ToastNotification(
      message: message,
      type: ToastType.success,
      dismissalType: ToastDismissalType.auto,
      duration: duration,
      actionText: actionText,
      onActionPressed: onActionPressed,
      onDismissed: onDismissed,
    );
  }

  /// Creates an error toast with manual dismiss behavior.
  ///
  /// Intent:
  /// - Provide a convenient factory for error notifications that require user attention.
  ///
  /// Inputs:
  /// - [message]: Error message to display
  /// - [actionText]: Optional action button text (e.g., "Retry")
  /// - [onActionPressed]: Optional action callback
  /// - [persistent]: Whether the toast should persist until manually dismissed
  ///
  /// Outputs:
  /// - ToastNotification configured for error display
  factory ToastNotification.error({
    required String message,
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
    bool persistent = false,
  }) {
    return ToastNotification(
      message: message,
      type: ToastType.error,
      dismissalType: persistent ? ToastDismissalType.persistent : ToastDismissalType.manual,
      duration: const Duration(seconds: 6),
      actionText: actionText,
      onActionPressed: onActionPressed,
      onDismissed: onDismissed,
    );
  }

  /// Creates a warning toast with auto-dismiss behavior.
  ///
  /// Intent:
  /// - Provide a convenient factory for cautionary notifications.
  ///
  /// Inputs:
  /// - [message]: Warning message to display
  /// - [duration]: Optional custom duration (defaults to 4 seconds)
  /// - [actionText]: Optional action button text
  /// - [onActionPressed]: Optional action callback
  ///
  /// Outputs:
  /// - ToastNotification configured for warning display
  factory ToastNotification.warning({
    required String message,
    Duration duration = const Duration(seconds: 4),
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
  }) {
    return ToastNotification(
      message: message,
      type: ToastType.warning,
      dismissalType: ToastDismissalType.auto,
      duration: duration,
      actionText: actionText,
      onActionPressed: onActionPressed,
      onDismissed: onDismissed,
    );
  }

  /// Creates an info toast with auto-dismiss behavior.
  ///
  /// Intent:
  /// - Provide a convenient factory for informational notifications.
  ///
  /// Inputs:
  /// - [message]: Information message to display
  /// - [duration]: Optional custom duration (defaults to 3 seconds)
  /// - [actionText]: Optional action button text
  /// - [onActionPressed]: Optional action callback
  ///
  /// Outputs:
  /// - ToastNotification configured for info display
  factory ToastNotification.info({
    required String message,
    Duration duration = const Duration(seconds: 3),
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
  }) {
    return ToastNotification(
      message: message,
      type: ToastType.info,
      dismissalType: ToastDismissalType.auto,
      duration: duration,
      actionText: actionText,
      onActionPressed: onActionPressed,
      onDismissed: onDismissed,
    );
  }

  /// Creates a copy of this toast with updated properties.
  ///
  /// Intent:
  /// - Enable immutable updates to toast properties.
  ///
  /// Inputs:
  /// - Optional parameters to override existing values
  ///
  /// Outputs:
  /// - New ToastNotification instance with updated properties
  ToastNotification copyWith({
    String? message,
    ToastType? type,
    ToastDismissalType? dismissalType,
    Duration? duration,
    bool? showIcon,
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
    String? id,
  }) {
    return ToastNotification(
      message: message ?? this.message,
      type: type ?? this.type,
      dismissalType: dismissalType ?? this.dismissalType,
      duration: duration ?? this.duration,
      showIcon: showIcon ?? this.showIcon,
      actionText: actionText ?? this.actionText,
      onActionPressed: onActionPressed ?? this.onActionPressed,
      onDismissed: onDismissed ?? this.onDismissed,
      id: id ?? this.id,
    );
  }
}