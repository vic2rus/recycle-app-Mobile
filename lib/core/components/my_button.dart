import 'package:flutter/material.dart';

import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// A full-width, rounded action button used across the app.
///
/// Intent:
/// - Provide a consistent primary/disabled button with the app's design tokens.
/// - Centralize padding, corner radius, and loading behavior.
///
/// Inputs:
/// - buttonText: label displayed on the button.
/// - backgroundColor: optional override for the enabled background color.
/// - foregroundColor: optional override for the text/icon color.
/// - onTap: callback when the button is tapped (disabled when [isDisabled] is true).
/// - isLoading: shows a spinner instead of text.
/// - isDisabled: renders a non-interactive, gray button.
///
/// Outputs:
/// - Triggers [onTap] when enabled and pressed.
///
/// Side effects:
/// - None.
class MyButton extends StatefulWidget {
  final String buttonText;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isDisabled;

  const MyButton({
    super.key,
    required this.buttonText,
    this.backgroundColor,
    this.foregroundColor,
    required this.onTap,
    this.isLoading = false,
    this.isDisabled = false,
  });

  @override
  State<MyButton> createState() => _MyButtonState();
}

class _MyButtonState extends State<MyButton> {
  @override
  Widget build(BuildContext context) {
    final Color fg = widget.foregroundColor ?? AppColors.black;
    final Color bg = widget.isDisabled
        ? AppColors.black
        : (widget.backgroundColor ?? AppColors.brandGreen);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: bg,
          foregroundColor: fg,
          textStyle: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: widget.isDisabled ? null : widget.onTap,
        child: widget.isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(fg),
                  strokeWidth: 2.0,
                ),
              )
            : Text(widget.buttonText),
      ),
    );
  }
}
