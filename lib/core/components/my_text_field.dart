import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

class MyTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final String? prefixImage;
  final String? suffixImage;
  final Color labelColor;
  final String? helperText;
  final String? topLabelText;
  final String? errorMessage;
  final String? actionText;
  final TextInputType? keyboardType;
  final VoidCallback? onActionTextTap;
  final VoidCallback? onSuffixImageTap;
  final VoidCallback? onFieldTap;
  final ValueChanged<String>? onChanged;
  final bool isRequired;
  final int? maxLines;
  final bool isDisabled;

  const MyTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.prefixImage,
    this.labelColor = Colors.black87,
    this.suffixImage,
    this.helperText,
    this.topLabelText,
    this.errorMessage,
    this.actionText,
    this.onActionTextTap,
    this.onSuffixImageTap,
    this.onFieldTap,
    this.keyboardType,
    this.onChanged,
    this.isRequired = false,
    this.maxLines = 1,
    this.isDisabled = false,
  });

  @override
  State<MyTextField> createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<MyTextField> {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    InputDecoration decoration = InputDecoration(
      hintText: widget.hintText,
      hintStyle: TextStyle(fontWeight: FontWeight.w400, color: AppColors.inputHintText),
      labelText: widget.labelText,
      labelStyle: TextStyle(color: widget.labelColor),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(
          width: 1,
          color: (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)
              ? cs.error
              : AppColors.borderLightGray,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(
          color: cs.primary,
          width: 1,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(
          width: 1,
          color: (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)
              ? cs.error
              : AppColors.borderLightGray,
        ),
      ),
      filled: true,
      fillColor: widget.isDisabled ? AppColors.fillLightGray : AppColors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
    );

    // Add prefixIcon only if prefixImage is provided
    if (widget.prefixImage != null) {
      decoration = decoration.copyWith(
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SvgPicture.asset(widget.prefixImage!),
        ),
      );
    }

    // Add suffixIcon only if suffixImage is provided.
    // When onSuffixImageTap is set, this is a password visibility toggle —
    // use a stateful Material icon reflecting current obscureText state.
    if (widget.suffixImage != null) {
      decoration = decoration.copyWith(
        suffixIcon: GestureDetector(
          onTap: widget.onSuffixImageTap,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: widget.onSuffixImageTap != null
                ? Icon(
                    widget.obscureText
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppColors.grey600,
                    size: 22,
                  )
                : SvgPicture.asset(widget.suffixImage!),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.topLabelText != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    widget.topLabelText!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  if (widget.isRequired)
                    Text(
                      ' *',
                      style: TextStyle(color: cs.error, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
              if (widget.actionText != null)
                GestureDetector(
                  onTap: widget.onActionTextTap,
                  child: Text(
                    widget.actionText!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.primary, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],

        TextField(
          enabled: !widget.isDisabled,
          obscureText: widget.obscureText,
          controller: widget.controller,
          decoration: decoration,
          keyboardType: widget.keyboardType,
          style: Theme.of(context).textTheme.bodyLarge,
          onTap: widget.onFieldTap,
          onChanged: widget.onChanged,
          maxLines: widget.maxLines,
        ),

        if (widget.helperText != null && widget.helperText != '') const SizedBox(height: 8),
        if (widget.helperText != null && widget.helperText != '')
          Row(
            children: [
              Text(
                widget.helperText!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),

        if (widget.errorMessage != null && widget.errorMessage != '') const SizedBox(height: 4),
        if (widget.errorMessage != null && widget.errorMessage != '')
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.errorMessage!,
                  style: TextStyle(color: cs.error, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
