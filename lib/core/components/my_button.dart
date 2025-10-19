import 'package:flutter/material.dart';

import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// A full-width, rounded action button used across the app.
/// Side effects: None.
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
        ? AppColors.buttonGray
        : (widget.backgroundColor ?? AppColors.accent);

    return SizedBox(
      width: double.infinity,
      child: TextButton(
        style: TextButton.styleFrom(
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
