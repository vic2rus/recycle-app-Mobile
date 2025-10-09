import 'dart:async';
import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/components/toast_models.dart';
import 'package:recycler_app_mobile/core/components/recycler_toast.dart';

/// Manages the display and lifecycle of toast notifications using Flutter's Overlay system.
///
/// Intent:
/// - Provide a centralized system for showing and managing toast notifications.
/// - Handle multiple simultaneous toasts with proper positioning and animations.
/// - Manage auto-dismiss timers and user interactions.
///
/// Inputs:
/// - Toast notifications to display via show() method.
/// - Overlay context for rendering toasts above other UI elements.
///
/// Outputs:
/// - Visual toast notifications positioned appropriately on screen.
/// - Callbacks when toasts are dismissed or actions are triggered.
///
/// Side effects:
/// - Inserts and removes overlay entries for toast display.
/// - Manages timers for auto-dismissing toasts.
/// - Triggers notification callbacks when appropriate.
///
/// Usage:
/// ```dart
/// final manager = ToastOverlayManager();
/// manager.show(
///   context,
///   ToastNotification.success(message: "Operation completed!"),
/// );
/// ```
class ToastOverlayManager {
  static final ToastOverlayManager _instance = ToastOverlayManager._internal();
  factory ToastOverlayManager() => _instance;
  ToastOverlayManager._internal();

  final List<_ToastEntry> _activeToasts = [];
  static const int _maxToasts = 3;
  static const double _toastSpacing = 8.0;

  /// show
  ///
  /// Intent:
  /// - Display a toast notification with proper positioning and animations.
  /// - Manage the queue of active toasts to prevent screen overcrowding.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing the overlay and theme.
  /// - [notification]: The toast notification data to display.
  ///
  /// Outputs:
  /// - String identifier for the created toast (for potential manual dismissal).
  ///
  /// Side effects:
  /// - Creates overlay entry and adds it to the overlay.
  /// - Starts animation and auto-dismiss timer if applicable.
  /// - May remove oldest toast if maximum limit is exceeded.
  String show(BuildContext context, ToastNotification notification) {
    // Generate unique ID for this toast
    final toastId = DateTime.now().millisecondsSinceEpoch.toString();
    final updatedNotification = notification.copyWith(id: toastId);

    // Remove oldest toast if we're at the limit
    if (_activeToasts.length >= _maxToasts) {
      _removeOldestToast();
    }

    // Create animation controller
    final animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: Overlay.of(context),
    );

    // Create overlay entry
    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => _buildToastOverlay(
        context,
        updatedNotification,
        animationController,
        () => _dismissToast(toastId),
      ),
    );

    // Create toast entry
    final toastEntry = _ToastEntry(
      id: toastId,
      notification: updatedNotification,
      overlayEntry: overlayEntry,
      animationController: animationController,
    );

    // Add to active toasts and overlay
    _activeToasts.add(toastEntry);
    Overlay.of(context).insert(overlayEntry);

    // Start entrance animation
    animationController.forward();

    // Set up auto-dismiss timer if needed
    if (updatedNotification.dismissalType == ToastDismissalType.auto) {
      toastEntry.timer = Timer(updatedNotification.duration, () {
        _dismissToast(toastId);
      });
    }

    return toastId;
  }

  /// dismiss
  ///
  /// Intent:
  /// - Manually dismiss a specific toast by its ID.
  /// - Provide programmatic control over toast lifecycle.
  ///
  /// Inputs:
  /// - [toastId]: The unique identifier of the toast to dismiss.
  ///
  /// Outputs:
  /// - Boolean indicating whether the toast was found and dismissed.
  ///
  /// Side effects:
  /// - Triggers exit animation and removes overlay entry.
  /// - Cancels any active auto-dismiss timer.
  bool dismiss(String toastId) {
    return _dismissToast(toastId);
  }

  /// dismissAll
  ///
  /// Intent:
  /// - Remove all currently active toast notifications.
  /// - Provide a way to clear the screen of all toasts.
  ///
  /// Inputs:
  /// - None.
  ///
  /// Outputs:
  /// - None.
  ///
  /// Side effects:
  /// - Dismisses all active toasts with animations.
  /// - Cancels all active timers.
  void dismissAll() {
    final toastIds = _activeToasts.map((entry) => entry.id).toList();
    for (final id in toastIds) {
      _dismissToast(id);
    }
  }

  /// _buildToastOverlay
  ///
  /// Intent:
  /// - Create the positioned overlay widget for a toast notification.
  /// - Handle proper positioning based on existing toasts.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing media query and theme.
  /// - [notification]: The toast notification data.
  /// - [animation]: Animation controller for entrance/exit animations.
  /// - [onDismiss]: Callback for when the toast is dismissed.
  ///
  /// Outputs:
  /// - Widget tree for the positioned toast overlay.
  ///
  /// Side effects:
  /// - None (pure widget building function).
  Widget _buildToastOverlay(
    BuildContext context,
    ToastNotification notification,
    AnimationController animation,
    VoidCallback onDismiss,
  ) {
    // Calculate position based on existing toasts
    final toastIndex = _activeToasts.indexWhere((entry) => entry.id == notification.id);
    final topOffset = _calculateTopOffset(context, toastIndex);

    return RecyclerToastContainer(
      customPadding: EdgeInsets.only(top: topOffset),
      child: RecyclerToast(
        notification: notification,
        onDismiss: onDismiss,
        animation: animation,
      ),
    );
  }

  /// _calculateTopOffset
  ///
  /// Intent:
  /// - Calculate the appropriate top position for a toast based on existing toasts.
  /// - Ensure toasts stack properly without overlapping.
  ///
  /// Inputs:
  /// - [context]: BuildContext for accessing safe area information.
  /// - [toastIndex]: The index of this toast in the active toasts list.
  ///
  /// Outputs:
  /// - Double value representing the top offset in pixels.
  ///
  /// Side effects:
  /// - None (pure calculation function).
  double _calculateTopOffset(BuildContext context, int toastIndex) {
    final mediaQuery = MediaQuery.of(context);
    final safePadding = mediaQuery.padding;
    
    // Base offset from safe area top
    double baseOffset = safePadding.top + 8.0;
    
    // Add spacing for each previous toast
    // Assuming each toast is approximately 60px tall
    const double estimatedToastHeight = 60.0;
    final double stackOffset = toastIndex * (estimatedToastHeight + _toastSpacing);
    
    return baseOffset + stackOffset;
  }

  /// _dismissToast
  ///
  /// Intent:
  /// - Handle the dismissal process for a specific toast.
  /// - Manage animations, cleanup, and callback execution.
  ///
  /// Inputs:
  /// - [toastId]: The unique identifier of the toast to dismiss.
  ///
  /// Outputs:
  /// - Boolean indicating whether the toast was found and dismissed.
  ///
  /// Side effects:
  /// - Triggers exit animation and removes overlay entry.
  /// - Cancels timer and executes onDismissed callback.
  /// - Updates active toasts list and repositions remaining toasts.
  bool _dismissToast(String toastId) {
    final toastIndex = _activeToasts.indexWhere((entry) => entry.id == toastId);
    if (toastIndex == -1) return false;

    final toastEntry = _activeToasts[toastIndex];
    
    // Cancel timer if active
    toastEntry.timer?.cancel();
    
    // Trigger exit animation
    toastEntry.animationController.reverse().then((_) {
      // Remove overlay entry
      toastEntry.overlayEntry.remove();
      
      // Dispose animation controller
      toastEntry.animationController.dispose();
      
      // Execute onDismissed callback
      toastEntry.notification.onDismissed?.call();
    });

    // Remove from active toasts
    _activeToasts.removeAt(toastIndex);
    
    // Reposition remaining toasts
    _repositionToasts();
    
    return true;
  }

  /// _removeOldestToast
  ///
  /// Intent:
  /// - Remove the oldest active toast to make room for new ones.
  /// - Maintain the maximum toast limit.
  ///
  /// Inputs:
  /// - None.
  ///
  /// Outputs:
  /// - None.
  ///
  /// Side effects:
  /// - Dismisses the oldest toast if any exist.
  void _removeOldestToast() {
    if (_activeToasts.isNotEmpty) {
      _dismissToast(_activeToasts.first.id);
    }
  }

  /// _repositionToasts
  ///
  /// Intent:
  /// - Update positions of remaining toasts after one is dismissed.
  /// - Ensure smooth visual transitions when toasts are removed.
  ///
  /// Inputs:
  /// - None.
  ///
  /// Outputs:
  /// - None.
  ///
  /// Side effects:
  /// - Triggers rebuild of remaining toast overlays with updated positions.
  void _repositionToasts() {
    // Note: In a more advanced implementation, you might want to animate
    // the repositioning of remaining toasts. For now, they will naturally
    // reposition on the next rebuild cycle.
    
    // Force rebuild of remaining toasts with updated positions
    for (int i = 0; i < _activeToasts.length; i++) {
      final entry = _activeToasts[i];
      entry.overlayEntry.markNeedsBuild();
    }
  }

  /// dispose
  ///
  /// Intent:
  /// - Clean up all resources when the manager is no longer needed.
  /// - Ensure proper disposal of animations and timers.
  ///
  /// Inputs:
  /// - None.
  ///
  /// Outputs:
  /// - None.
  ///
  /// Side effects:
  /// - Dismisses all active toasts and disposes resources.
  void dispose() {
    for (final entry in _activeToasts) {
      entry.timer?.cancel();
      entry.animationController.dispose();
      entry.overlayEntry.remove();
    }
    _activeToasts.clear();
  }
}

/// Internal class to track active toast entries with their associated resources.
///
/// Intent:
/// - Encapsulate all resources associated with a single toast notification.
/// - Provide a clean way to manage toast lifecycle and cleanup.
class _ToastEntry {
  final String id;
  final ToastNotification notification;
  final OverlayEntry overlayEntry;
  final AnimationController animationController;
  Timer? timer;

  _ToastEntry({
    required this.id,
    required this.notification,
    required this.overlayEntry,
    required this.animationController,
  });
}