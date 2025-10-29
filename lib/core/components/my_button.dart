import 'package:flutter/material.dart';

import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// A rounded action button used across the app with optional full-width behavior.
/// Side effects: None.
class MyButton extends StatefulWidget {
  final String buttonText;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final VoidCallback onTap;
  final bool isLoading;
  final bool isDisabled;
  final bool fullWidth;
  final EdgeInsetsGeometry? padding;
  final double? fontSize;

  const MyButton({
    super.key,
    required this.buttonText,
    this.backgroundColor,
    this.foregroundColor,
    required this.onTap,
    this.isLoading = false,
    this.isDisabled = false,
    this.fullWidth = false,
    this.padding,
    this.fontSize,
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

    final buttonWidget = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 0),
      child: TextButton(
        style: TextButton.styleFrom(
          padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
          backgroundColor: bg,
          foregroundColor: fg,
          textStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: (widget.isDisabled || widget.isLoading) ? null : widget.onTap,
        child: widget.isLoading
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(fg),
                  strokeWidth: 2.0,
                ),
              )
            : Text(widget.buttonText, style: TextStyle(fontSize: widget.fontSize ?? 16),),
      ),
    );

    return widget.fullWidth
        ? SizedBox(
            width: double.infinity,
            child: buttonWidget,
          )
        : buttonWidget;
  }
}
