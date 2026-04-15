import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';

/// Mixin that provides double-tap back button functionality to exit the app.
/// 
/// This mixin tracks the last back button press and requires users to press
/// back twice within 2 seconds to exit the app, preventing accidental exits.
mixin DoubleBackToExitMixin<T extends StatefulWidget> on State<T> {
  DateTime? _lastBackPress;

  /// Handles the back button press with double-tap logic.
  /// 
  /// Returns true if the app should exit (second press within 2 seconds),
  /// false otherwise (shows toast on first press).
  bool handleBackPress() {
    final now = DateTime.now();
    
    // Check if this is the second press within 2 seconds
    if (_lastBackPress != null && 
        now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
      // Second press within time window - exit the app
      SystemNavigator.pop();
      return true;
    }
    
    // First press or press after timeout - show toast and update timestamp
    _lastBackPress = now;
    if (!mounted) return false;
    ToastService.showInfo(
      context,
      'Press back again to exit',
      duration: const Duration(seconds: 2),
    );
    return false;
  }
}







