import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/components/toast_models.dart';
import 'package:recycler_app_mobile/core/components/toast_overlay_manager.dart';

/// A singleton service that provides easy access to toast notifications throughout the app.
///
/// Intent:
/// - Provide a simple, consistent API for showing toast notifications from anywhere in the app.
/// - Abstract the complexity of overlay management and animation handling.
/// - Ensure proper resource management and prevent memory leaks.
///
/// Inputs:
/// - BuildContext for overlay access (passed to individual methods).
/// - Toast notification data and configuration.
///
/// Outputs:
/// - Visual toast notifications displayed to users.
/// - Toast IDs for programmatic control when needed.
///
/// Side effects:
/// - Manages overlay entries and animation controllers.
/// - Executes callbacks when toasts are dismissed or actions are triggered.
///
/// Usage:
/// ```dart
/// // Show a success toast
/// ToastService.showSuccess(context, "Profile updated successfully!");
/// 
/// // Show an error toast with retry action
/// ToastService.showError(
///   context,
///   "Failed to save changes",
///   actionText: "Retry",
///   onActionPressed: () => _retryOperation(),
/// );
/// 
/// // Show a custom toast
/// ToastService.show(context, ToastNotification.warning(
///   message: "Low battery detected",
///   duration: Duration(seconds: 5),
/// ));
/// ```
class ToastService {
  static final ToastService _instance = ToastService._internal();
  factory ToastService() => _instance;
  ToastService._internal();

  final ToastOverlayManager _overlayManager = ToastOverlayManager();

  /// show
  ///
  /// Intent:
  /// - Display a custom toast notification with full control over configuration.
  /// - Provide the most flexible method for showing toasts.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [notification]: Complete toast notification configuration.
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays a toast overlay with animations.
  static String show(BuildContext context, ToastNotification notification) {
    return _instance._overlayManager.show(context, notification);
  }

  /// showSuccess
  ///
  /// Intent:
  /// - Display a success toast with predefined styling and behavior.
  /// - Provide a convenient method for positive feedback notifications.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [message]: Success message to display to the user.
  /// - [duration]: Optional custom duration (defaults to 3 seconds).
  /// - [actionText]: Optional action button text (e.g., "View").
  /// - [onActionPressed]: Optional callback for action button.
  /// - [onDismissed]: Optional callback when toast is dismissed.
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays a green success toast with check icon.
  static String showSuccess(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
  }) {
    return show(
      context,
      ToastNotification.success(
        message: message,
        duration: duration,
        actionText: actionText,
        onActionPressed: onActionPressed,
        onDismissed: onDismissed,
      ),
    );
  }

  /// showError
  ///
  /// Intent:
  /// - Display an error toast with predefined styling and manual dismiss behavior.
  /// - Provide a convenient method for error notifications that require attention.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [message]: Error message to display to the user.
  /// - [actionText]: Optional action button text (e.g., "Retry", "Details").
  /// - [onActionPressed]: Optional callback for action button.
  /// - [onDismissed]: Optional callback when toast is dismissed.
  /// - [persistent]: Whether the toast should persist until manually dismissed.
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays a red error toast with error icon and close button.
  static String showError(
    BuildContext context,
    String message, {
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
    bool persistent = false,
  }) {
    return show(
      context,
      ToastNotification.error(
        message: message,
        actionText: actionText,
        onActionPressed: onActionPressed,
        onDismissed: onDismissed,
        persistent: persistent,
      ),
    );
  }

  /// showWarning
  ///
  /// Intent:
  /// - Display a warning toast with predefined styling and auto-dismiss behavior.
  /// - Provide a convenient method for cautionary notifications.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [message]: Warning message to display to the user.
  /// - [duration]: Optional custom duration (defaults to 4 seconds).
  /// - [actionText]: Optional action button text (e.g., "Settings").
  /// - [onActionPressed]: Optional callback for action button.
  /// - [onDismissed]: Optional callback when toast is dismissed.
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays an orange warning toast with warning icon.
  static String showWarning(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 4),
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
  }) {
    return show(
      context,
      ToastNotification.warning(
        message: message,
        duration: duration,
        actionText: actionText,
        onActionPressed: onActionPressed,
        onDismissed: onDismissed,
      ),
    );
  }

  /// showInfo
  ///
  /// Intent:
  /// - Display an info toast with predefined styling and auto-dismiss behavior.
  /// - Provide a convenient method for informational notifications.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [message]: Information message to display to the user.
  /// - [duration]: Optional custom duration (defaults to 3 seconds).
  /// - [actionText]: Optional action button text (e.g., "Learn More").
  /// - [onActionPressed]: Optional callback for action button.
  /// - [onDismissed]: Optional callback when toast is dismissed.
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays a blue info toast with info icon.
  static String showInfo(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
    String? actionText,
    VoidCallback? onActionPressed,
    VoidCallback? onDismissed,
  }) {
    return show(
      context,
      ToastNotification.info(
        message: message,
        duration: duration,
        actionText: actionText,
        onActionPressed: onActionPressed,
        onDismissed: onDismissed,
      ),
    );
  }

  /// dismiss
  ///
  /// Intent:
  /// - Programmatically dismiss a specific toast by its ID.
  /// - Provide control over toast lifecycle from calling code.
  ///
  /// Inputs:
  /// - [toastId]: The unique identifier returned when the toast was created.
  ///
  /// Outputs:
  /// - Boolean indicating whether the toast was found and dismissed.
  ///
  /// Side effects:
  /// - Triggers exit animation and removes the specified toast.
  static bool dismiss(String toastId) {
    return _instance._overlayManager.dismiss(toastId);
  }

  /// dismissAll
  ///
  /// Intent:
  /// - Remove all currently active toast notifications.
  /// - Provide a way to clear the screen when needed (e.g., navigation).
  ///
  /// Inputs:
  /// - None.
  ///
  /// Outputs:
  /// - None.
  ///
  /// Side effects:
  /// - Dismisses all active toasts with exit animations.
  static void dismissAll() {
    _instance._overlayManager.dismissAll();
  }

  /// Convenience methods for common use cases
  
  /// showNetworkError
  ///
  /// Intent:
  /// - Display a standardized network error toast with retry option.
  /// - Provide consistent messaging for network-related failures.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [onRetry]: Optional callback for retry action.
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays a network error toast with retry button.
  static String showNetworkError(
    BuildContext context, {
    VoidCallback? onRetry,
  }) {
    return showError(
      context,
      "Network connection failed. Please check your internet connection.",
      actionText: onRetry != null ? "Retry" : null,
      onActionPressed: onRetry,
      persistent: true,
    );
  }

  /// showSaveSuccess
  ///
  /// Intent:
  /// - Display a standardized success message for save operations.
  /// - Provide consistent messaging for successful data persistence.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [itemName]: Optional name of the saved item (defaults to "Changes").
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays a success toast for save operations.
  static String showSaveSuccess(
    BuildContext context, {
    String itemName = "Changes",
  }) {
    return showSuccess(
      context,
      "$itemName saved successfully!",
    );
  }

  /// showDeleteSuccess
  ///
  /// Intent:
  /// - Display a standardized success message for delete operations with undo option.
  /// - Provide consistent messaging and undo functionality for deletions.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay system.
  /// - [itemName]: Optional name of the deleted item (defaults to "Item").
  /// - [onUndo]: Optional callback for undo action.
  ///
  /// Outputs:
  /// - String identifier for the created toast.
  ///
  /// Side effects:
  /// - Creates and displays a success toast with undo button for deletions.
  static String showDeleteSuccess(
    BuildContext context, {
    String itemName = "Item",
    VoidCallback? onUndo,
  }) {
    return showSuccess(
      context,
      "$itemName deleted successfully",
      duration: const Duration(seconds: 5),
      actionText: onUndo != null ? "Undo" : null,
      onActionPressed: onUndo,
    );
  }

  /// dispose
  ///
  /// Intent:
  /// - Clean up resources when the service is no longer needed.
  /// - Ensure proper disposal of overlay manager and prevent memory leaks.
  ///
  /// Inputs:
  /// - None.
  ///
  /// Outputs:
  /// - None.
  ///
  /// Side effects:
  /// - Disposes overlay manager and cleans up all active toasts.
  static void dispose() {
    _instance._overlayManager.dispose();
  }
}