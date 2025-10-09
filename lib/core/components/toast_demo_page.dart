import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// A demo page to test and showcase the toast notification system.
///
/// Intent:
/// - Provide a comprehensive testing interface for all toast types and behaviors.
/// - Demonstrate proper usage patterns for the toast notification system.
/// - Allow developers to verify toast functionality during development.
///
/// Inputs:
/// - User interactions through buttons and form inputs.
///
/// Outputs:
/// - Various toast notifications demonstrating different types and behaviors.
///
/// Side effects:
/// - Displays toast notifications using the ToastService.
/// - Logs interactions for debugging purposes.
class ToastDemoPage extends StatefulWidget {
  const ToastDemoPage({super.key});

  @override
  State<ToastDemoPage> createState() => _ToastDemoPageState();
}

class _ToastDemoPageState extends State<ToastDemoPage> {
  final TextEditingController _messageController = TextEditingController();
  int _counter = 0;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  /// _showBasicToasts
  ///
  /// Intent:
  /// - Demonstrate all four basic toast types with default configurations.
  /// - Show the simplest usage patterns for each toast type.
  ///
  /// Inputs:
  /// - None (uses predefined messages).
  ///
  /// Outputs:
  /// - Four different toast notifications in sequence.
  ///
  /// Side effects:
  /// - Creates success, error, warning, and info toasts.
  void _showBasicToasts() {
    ToastService.showSuccess(context, "Operation completed successfully!");
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        ToastService.showError(context, "Something went wrong. Please try again.");
      }
    });
    
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        ToastService.showWarning(context, "Your session will expire in 5 minutes.");
      }
    });
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        ToastService.showInfo(context, "New features are available in settings.");
      }
    });
  }

  /// _showToastsWithActions
  ///
  /// Intent:
  /// - Demonstrate toast notifications with action buttons and callbacks.
  /// - Show how to handle user interactions within toasts.
  ///
  /// Inputs:
  /// - None (uses predefined configurations).
  ///
  /// Outputs:
  /// - Toast notifications with interactive action buttons.
  ///
  /// Side effects:
  /// - Creates toasts with action buttons that trigger additional toasts.
  void _showToastsWithActions() {
    ToastService.showSuccess(
      context,
      "Profile updated successfully!",
      actionText: "View Profile",
      onActionPressed: () {
        ToastService.showInfo(context, "Navigating to profile page...");
      },
    );
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        ToastService.showError(
          context,
          "Failed to upload image",
          actionText: "Retry",
          onActionPressed: () {
            ToastService.showInfo(context, "Retrying upload...");
          },
          persistent: true,
        );
      }
    });
  }

  /// _showConvenienceToasts
  ///
  /// Intent:
  /// - Demonstrate the convenience methods for common use cases.
  /// - Show standardized messaging for typical app operations.
  ///
  /// Inputs:
  /// - None (uses predefined configurations).
  ///
  /// Outputs:
  /// - Standardized toast notifications for common operations.
  ///
  /// Side effects:
  /// - Creates network error, save success, and delete success toasts.
  void _showConvenienceToasts() {
    ToastService.showNetworkError(
      context,
      onRetry: () {
        ToastService.showInfo(context, "Retrying network request...");
      },
    );
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        ToastService.showSaveSuccess(context, itemName: "Document");
      }
    });
    
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        ToastService.showDeleteSuccess(
          context,
          itemName: "Photo",
          onUndo: () {
            ToastService.showInfo(context, "Photo restored successfully!");
          },
        );
      }
    });
  }

  /// _showCustomToast
  ///
  /// Intent:
  /// - Demonstrate custom toast creation with user-provided message.
  /// - Show how to create toasts with custom durations and configurations.
  ///
  /// Inputs:
  /// - User-provided message from text field.
  ///
  /// Outputs:
  /// - Custom toast notification with user message.
  ///
  /// Side effects:
  /// - Creates a custom toast with the message from the text field.
  void _showCustomToast() {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      ToastService.showWarning(context, "Please enter a message first!");
      return;
    }
    
    ToastService.showInfo(
      context,
      message,
      duration: const Duration(seconds: 5),
      actionText: "Copy",
      onActionPressed: () {
        ToastService.showSuccess(context, "Message copied to clipboard!");
      },
    );
  }

  /// _incrementCounter
  ///
  /// Intent:
  /// - Demonstrate toast notifications in response to user actions.
  /// - Show how toasts can provide feedback for interactive elements.
  ///
  /// Inputs:
  /// - None (increments internal counter).
  ///
  /// Outputs:
  /// - Toast notification with current counter value.
  ///
  /// Side effects:
  /// - Increments counter and shows success toast with count.
  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    
    ToastService.showSuccess(
      context,
      "Counter incremented to $_counter!",
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Toast Demo'),
        backgroundColor: AppColors.brandGreen,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Toast Notification System Demo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Test different types of toast notifications and their behaviors.',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // Basic Toast Types Section
            const Text(
              'Basic Toast Types',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showBasicToasts,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandGreen,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Show All Basic Types'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ToastService.showSuccess(context, "Success message!"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Success'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ToastService.showError(context, "Error message!"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Error'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ToastService.showWarning(context, "Warning message!"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    child: const Text('Warning'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => ToastService.showInfo(context, "Info message!"),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: const Text('Info'),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Toasts with Actions Section
            const Text(
              'Toasts with Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showToastsWithActions,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandGreen,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Show Toasts with Actions'),
            ),
            
            const SizedBox(height: 32),
            
            // Convenience Methods Section
            const Text(
              'Convenience Methods',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showConvenienceToasts,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandGreen,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Show Convenience Toasts'),
            ),
            
            const SizedBox(height: 32),
            
            // Custom Toast Section
            const Text(
              'Custom Toast',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Custom Message',
                hintText: 'Enter your custom toast message...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _showCustomToast,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandGreen,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Show Custom Toast'),
            ),
            
            const SizedBox(height: 32),
            
            // Interactive Counter Section
            const Text(
              'Interactive Example',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Counter: $_counter',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _incrementCounter,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandGreen,
                        foregroundColor: AppColors.white,
                      ),
                      child: const Text('Increment Counter'),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Control Actions Section
            const Text(
              'Control Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ToastService.dismissAll(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[600],
                foregroundColor: AppColors.white,
              ),
              child: const Text('Dismiss All Toasts'),
            ),
            
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}