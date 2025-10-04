import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

class MyPasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final String? errorMessage;
  final bool isRequired;
  final ValueChanged<String>? onChanged;
  final Function(bool)? onFocusChanged;

  const MyPasswordTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.labelText,
    this.errorMessage,
    this.isRequired = false,
    this.onChanged,
    this.onFocusChanged,
  });

  @override
  State<MyPasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<MyPasswordTextField> {
  bool _obscureText = true;
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      if (widget.onFocusChanged != null) {
        widget.onFocusChanged!(_focusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  /// _togglePasswordVisibility
  ///
  /// Intent:
  /// - Toggle whether the password text is obscured or visible.
  ///
  /// Inputs:
  /// - None.
  ///
  /// Outputs:
  /// - None (updates state and triggers a rebuild).
  ///
  /// Side effects:
  /// - Updates local state to switch the suffix icon and obscureText flag.
  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  /// build
  ///
  /// Intent:
  /// - Render a password input field that matches the app's design tokens while exposing common hooks.
  ///
  /// Inputs:
  /// - context: for theming and color access.
  ///
  /// Outputs:
  /// - Returns column containing optional label and a styled TextField.
  ///
  /// Side effects:
  /// - None; pure UI composition.
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.labelText != null) ...[
          Row(
            children: [
              Text(
                widget.labelText!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
              if (widget.isRequired)
                Text(
                  ' *',
                  style: TextStyle(color: cs.error, fontWeight: FontWeight.bold),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          obscureText: _obscureText,
          controller: widget.controller,
          focusNode: _focusNode,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 16,
              color: AppColors.grey600,
            ),
            filled: true,
            fillColor: AppColors.fillLightGray,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                width: 1,
                color: (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)
                    ? cs.error
                    : AppColors.borderLightGray,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: cs.primary,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            suffixIcon: GestureDetector(
              onTap: _togglePasswordVisibility,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: SvgPicture.asset(
                  _obscureText ? 'assets/images/auth/profile_circle_icon.svg' : 'assets/images/auth/profile_circle_icon.svg',
                ),
              ),
            ),
          ),
          style: Theme.of(context).textTheme.bodyLarge,
          onChanged: widget.onChanged,
        ),
        if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            widget.errorMessage!,
            style: TextStyle(color: cs.error, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ],
    );
  }
}