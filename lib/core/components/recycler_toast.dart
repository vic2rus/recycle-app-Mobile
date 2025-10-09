import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/components/toast_models.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// A toast notification widget that displays temporary messages to users.
///
/// Intent:
/// - Provide non-intrusive feedback for user actions and system events.
/// - Follow the app's design system with consistent styling and animations.
/// - Support different notification types with appropriate visual indicators.
///
/// Inputs:
/// - [notification]: The toast notification data containing message, type, and behavior
/// - [onDismiss]: Callback triggered when the toast is dismissed
/// - [animation]: Animation controller for entrance/exit animations
///
/// Outputs:
/// - A styled toast widget positioned as an overlay
///
/// Side effects:
/// - Triggers onDismiss callback when user interacts with dismiss controls
/// - Executes action callbacks when action buttons are pressed
///
/// Usage:
/// ```dart
/// RecyclerToast(
///   notification: ToastNotification.success(
///     message: "Changes saved successfully!",
///   ),
///   onDismiss: () => _removeToast(),
///   animation: _animationController,
/// )
/// ```
class RecyclerToast extends StatelessWidget {
  final ToastNotification notification;
  final VoidCallback onDismiss;
  final Animation<double> animation;

  const RecyclerToast({
    super.key,
    required this.notification,
    required this.onDismiss,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, -1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      )),
      child: FadeTransition(
        opacity: animation,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowBlack08,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (notification.showIcon) ...[
                    _buildIcon(),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          notification.message,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'BeVietnamPro',
                          ),
                        ),
                        if (notification.actionText != null) ...[
                          const SizedBox(height: 8),
                          _buildActionButton(),
                        ],
                      ],
                    ),
                  ),
                  if (notification.dismissalType != ToastDismissalType.auto) ...[
                    const SizedBox(width: 8),
                    _buildCloseButton(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// _getBackgroundColor
  ///
  /// Intent:
  /// - Determine the appropriate background color based on toast type.
  /// - Ensure consistent visual hierarchy and semantic meaning.
  ///
  /// Inputs:
  /// - Uses notification.type from the widget's notification property.
  ///
  /// Outputs:
  /// - Color value appropriate for the toast type.
  ///
  /// Side effects:
  /// - None.
  Color _getBackgroundColor() {
    switch (notification.type) {
      case ToastType.success:
        return AppColors.brandGreen;
      case ToastType.error:
        return const Color(0xFFE53E3E); // Red for errors
      case ToastType.warning:
        return const Color(0xFFFF9800); // Orange for warnings
      case ToastType.info:
        return const Color(0xFF2196F3); // Blue for info
    }
  }

  /// _getIconColor
  ///
  /// Intent:
  /// - Provide appropriate icon color for contrast and readability.
  /// - Maintain consistent visual hierarchy across toast types.
  ///
  /// Inputs:
  /// - Uses notification.type from the widget's notification property.
  ///
  /// Outputs:
  /// - Color value for the toast icon.
  ///
  /// Side effects:
  /// - None.
  Color _getIconColor() {
    // All toast types use white icons for consistency and contrast
    return AppColors.white;
  }

  /// _buildIcon
  ///
  /// Intent:
  /// - Display an appropriate icon based on the toast notification type.
  /// - Provide visual context and improve accessibility.
  ///
  /// Inputs:
  /// - Uses notification.type from the widget's notification property.
  ///
  /// Outputs:
  /// - Widget containing the appropriate icon for the toast type.
  ///
  /// Side effects:
  /// - None.
  Widget _buildIcon() {
    IconData iconData;
    switch (notification.type) {
      case ToastType.success:
        iconData = Icons.check_circle;
        break;
      case ToastType.error:
        iconData = Icons.error;
        break;
      case ToastType.warning:
        iconData = Icons.warning;
        break;
      case ToastType.info:
        iconData = Icons.info;
        break;
    }

    return Icon(
      iconData,
      color: _getIconColor(),
      size: 20,
    );
  }

  /// _buildActionButton
  ///
  /// Intent:
  /// - Provide an interactive button for toast actions (e.g., "Undo", "Retry").
  /// - Follow the app's button styling conventions.
  ///
  /// Inputs:
  /// - Uses notification.actionText and notification.onActionPressed.
  ///
  /// Outputs:
  /// - Widget containing a styled action button.
  ///
  /// Side effects:
  /// - Executes notification.onActionPressed when tapped.
  Widget _buildActionButton() {
    return GestureDetector(
      onTap: notification.onActionPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Text(
          notification.actionText!,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            fontFamily: 'BeVietnamPro',
          ),
        ),
      ),
    );
  }

  /// _buildCloseButton
  ///
  /// Intent:
  /// - Provide a close button for manual and persistent toast dismissal.
  /// - Ensure accessibility with proper touch targets.
  ///
  /// Inputs:
  /// - None (uses onDismiss callback from widget properties).
  ///
  /// Outputs:
  /// - Widget containing a close button.
  ///
  /// Side effects:
  /// - Triggers onDismiss callback when tapped.
  Widget _buildCloseButton() {
    return GestureDetector(
      onTap: () {
        onDismiss();
        notification.onDismissed?.call();
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        child: Icon(
          Icons.close,
          color: AppColors.white.withValues(alpha: 0.8),
          size: 18,
        ),
      ),
    );
  }
}

/// A positioned wrapper for RecyclerToast that handles safe area and positioning.
///
/// Intent:
/// - Ensure toasts appear in the correct position relative to safe areas.
/// - Handle different screen sizes and orientations gracefully.
///
/// Inputs:
/// - [child]: The RecyclerToast widget to position
/// - [position]: Optional custom positioning (defaults to top)
///
/// Outputs:
/// - Positioned toast widget with proper safe area handling
///
/// Usage:
/// ```dart
/// RecyclerToastContainer(
///   child: RecyclerToast(
///     notification: notification,
///     onDismiss: onDismiss,
///     animation: animation,
///   ),
/// )
/// ```
class RecyclerToastContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets? customPadding;

  const RecyclerToastContainer({
    super.key,
    required this.child,
    this.customPadding,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final safePadding = mediaQuery.padding;
    
    return Positioned(
      top: safePadding.top + (customPadding?.top ?? 8),
      left: customPadding?.left ?? 0,
      right: customPadding?.right ?? 0,
      child: child,
    );
  }
}