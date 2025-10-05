import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// OtpInputField
///
/// Intent:
/// - Provides a 6-digit OTP input component with auto-focus progression.
/// - Supports paste functionality and proper validation states.
/// - Follows existing design system patterns from MyTextField.
///
/// Usage:
/// ```dart
/// OtpInputField(
///   onCompleted: (otp) => print('OTP: $otp'),
///   onChanged: (otp) => print('Current: $otp'),
/// )
/// ```
class OtpInputField extends StatefulWidget {
  final Function(String)? onCompleted;
  final Function(String)? onChanged;
  final String? errorMessage;
  final bool isLoading;

  const OtpInputField({
    super.key,
    this.onCompleted,
    this.onChanged,
    this.errorMessage,
    this.isLoading = false,
  });

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  final List<TextEditingController> _controllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  @override
  void initState() {
    super.initState();
    
    // Auto-focus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes[0].canRequestFocus) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  /// _updateOtp
  ///
  /// Intent:
  /// - Update the current OTP value and trigger callbacks.
  ///
  /// Inputs:
  /// - None. Reads from controllers.
  ///
  /// Outputs:
  /// - None. Updates state and triggers callbacks.
  ///
  /// Side effects:
  /// - Calls onChanged and onCompleted callbacks.
  void _updateOtp() {
    final otp = _controllers.map((controller) => controller.text).join();
    
    widget.onChanged?.call(otp);
    
    if (otp.length == 6) {
      widget.onCompleted?.call(otp);
    }
  }

  /// _onChanged
  ///
  /// Intent:
  /// - Handles text input changes for individual OTP fields.
  /// - Manages auto-focus progression and paste detection.
  ///
  /// Inputs:
  /// - value: New text value.
  /// - index: Field index (0-5).
  ///
  /// Outputs:
  /// - None. Updates controllers and focus.
  ///
  /// Side effects:
  /// - Moves focus to next/previous field.
  /// - Handles paste operations.
  void _onChanged(String value, int index) {
    if (value.isNotEmpty && value.length > 1) {
      // Handle paste operation
      _handlePaste(value, index);
      return;
    }

    if (value.isNotEmpty) {
      // Move to next field
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }

    _updateOtp();
  }

  /// _onKeyEvent
  ///
  /// Intent:
  /// - Handles backspace key events for proper field navigation.
  /// - Moves focus to previous field when current field is empty.
  ///
  /// Inputs:
  /// - event: Key event.
  /// - index: Field index.
  ///
  /// Outputs:
  /// - KeyEventResult indicating if event was handled.
  ///
  /// Side effects:
  /// - May move focus to previous field.
  KeyEventResult _onKeyEvent(KeyEvent event, int index) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  /// _handlePaste
  ///
  /// Intent:
  /// - Handles paste operations by distributing digits across fields.
  /// - Validates pasted content and fills appropriate fields.
  ///
  /// Inputs:
  /// - pastedText: The pasted text content.
  /// - startIndex: Starting field index.
  ///
  /// Outputs:
  /// - None. Updates controllers.
  ///
  /// Side effects:
  /// - Fills multiple OTP fields with pasted digits.
  void _handlePaste(String pastedText, int startIndex) {
    // Extract only digits from pasted text
    final digits = pastedText.replaceAll(RegExp(r'[^0-9]'), '');
    
    // Clear all fields first
    for (var controller in _controllers) {
      controller.clear();
    }

    // Fill fields with digits
    for (int i = 0; i < digits.length && i < 6; i++) {
      _controllers[i].text = digits[i];
    }

    // Focus appropriate field
    if (digits.length >= 6) {
      _focusNodes[5].unfocus();
    } else if (digits.isNotEmpty) {
      final nextIndex = digits.length < 6 ? digits.length : 5;
      _focusNodes[nextIndex].requestFocus();
    }

    _updateOtp();
  }

  /// _buildOtpField
  ///
  /// Intent:
  /// - Builds individual OTP input field with proper styling.
  /// - Applies error states and focus handling.
  ///
  /// Inputs:
  /// - index: Field index (0-5).
  ///
  /// Outputs:
  /// - Widget representing single OTP input field.
  ///
  /// Side effects:
  /// - None. Pure UI building function.
  Widget _buildOtpField(int index) {
    final cs = Theme.of(context).colorScheme;
    final hasError = widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasError 
              ? cs.error 
              : _focusNodes[index].hasFocus 
                  ? cs.primary 
                  : AppColors.borderLightGray,
          width: 1,
        ),
      ),
      child: Focus(
        onKeyEvent: (node, event) => _onKeyEvent(event, index),
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          enabled: !widget.isLoading,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 1,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: hasError ? cs.error : null,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: const InputDecoration(
            counterText: '',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) => _onChanged(value, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            6,
            (index) => _buildOtpField(index),
          ),
        ),
        
        if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            widget.errorMessage!,
            style: TextStyle(
              color: cs.error,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}