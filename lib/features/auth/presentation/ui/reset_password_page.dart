import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:math' as math;
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import '../providers/auth_provider.dart';
import '../../../../core/routes/app_routes.dart';

class ResetPasswordPage extends StatefulWidget {
  static const double _radius = 30.0;
  
  final String email;

  const ResetPasswordPage({
    super.key,
    required this.email,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  /// _validatePassword
  ///
  /// Intent:
  /// - Validate password meets minimum requirements.
  /// - Ensure password is at least 8 characters long.
  ///
  /// Inputs:
  /// - password: String to validate.
  ///
  /// Outputs:
  /// - String? error message or null if valid.
  ///
  /// Side effects: None.
  // String? _validatePassword(String password) {
  //   if (password.isEmpty) {
  //     return 'Password is required';
  //   }
  //   if (password.length < 8) {
  //     return 'Password must be at least 8 characters';
  //   }
  //   return null;
  // }

  /// _validateConfirmPassword
  ///
  /// Intent:
  /// - Validate confirm password matches the original password.
  /// - Ensure both passwords are identical.
  ///
  /// Inputs:
  /// - password: Original password string.
  /// - confirmPassword: Confirmation password string.
  ///
  /// Outputs:
  /// - String? error message or null if valid.
  ///
  /// Side effects: None.
  // String? _validateConfirmPassword(String password, String confirmPassword) {
  //   if (confirmPassword.isEmpty) {
  //     return 'Please confirm your password';
  //   }
  //   if (password != confirmPassword) {
  //     return 'Passwords do not match';
  //   }
  //   return null;
  // }

  /// Handles password reset by calling the API and navigating to login on success.
  Future<void> _handleResetPassword() async {
    FocusScope.of(context).unfocus();
    // Manual validation since MyTextField doesn't have validator
    final otp = _otpController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    
    if (otp.isEmpty) {
      ToastService.showError(context, 'OTP is required');
      return;
    }
    
    if (otp.length != 6) {
      ToastService.showError(context, 'OTP must be 6 digits');
      return;
    }
    
    if (password.isEmpty) {
      ToastService.showError(context, 'Password is required');
      return;
    }
    
    if (password.length < 8) {
      ToastService.showError(context, 'Password must be at least 8 characters');
      return;
    }
    
    if (confirmPassword.isEmpty) {
      ToastService.showError(context, 'Please confirm your password');
      return;
    }
    
    if (password != confirmPassword) {
      ToastService.showError(context, 'Passwords do not match');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      await authProvider.resetPassword(
        widget.email,
        otp,
        password,
        confirmPassword,
      );
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Show success message
        ToastService.showSuccess(context, 'Password reset successfully!');
        
        // Navigate to login page
        await AppRoutes.navigateToLogin(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Handle error messages to show clean user-friendly messages
        String errorMessage;
        if (e is NetworkException) {
          // Direct NetworkException - show only the clean message
          errorMessage = e.message;
        } else {
          // The exception might be wrapped, try to extract the NetworkException message
          final exceptionString = e.toString();
          
          // Pattern: "Exception: Failed to reset password: NetworkException: [MESSAGE] (Type: NetworkExceptionType.server, Status: XXX)"
          // We want to extract just [MESSAGE]
          final networkExceptionMatch = RegExp(r'NetworkException:\s*([^(]+?)\s*\(Type:', dotAll: false).firstMatch(exceptionString);
          
          if (networkExceptionMatch != null && networkExceptionMatch.groupCount >= 1) {
            // Extract the clean message between "NetworkException:" and "(Type:"
            errorMessage = networkExceptionMatch.group(1)!.trim();
          } else {
            // Fallback: show generic error message
            errorMessage = 'Failed to reset password. Please try again.';
          }
        }
        
        ToastService.showError(context, errorMessage);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.brandGreen,
      body: SingleChildScrollView(
        child: SizedBox(
          // Use full viewport height so the positioned card can anchor flush to the screen bottom
          height: MediaQuery.of(context).size.height,
          width: double.infinity,
          child: Stack(
            children: [
              // Header with pattern (full height)
              _Header(cs: cs),
              // Main card-like sheet (positioned to overlap header)
              Positioned(
                top: math.max(150.0, MediaQuery.of(context).size.height * 0.25), // Responsive positioning: minimum 150px, or 25% of screen height
                bottom: 0, // Extend card to the bottom of the viewport
                left: 0,
                right: 0,
                child: _buildResetPasswordCard(context, cs),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the main reset password card that overlaps the header.
  Widget _buildResetPasswordCard(BuildContext context, ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(ResetPasswordPage._radius),
          topRight: Radius.circular(ResetPasswordPage._radius),
        ),
        color: AppColors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 30.0, left: 24.0, right: 24.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button and title row
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: SvgPicture.asset(
                        'assets/images/general/back_icon.svg',
                        width: 24,
                        height: 24,
                      ),
                      style: IconButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(24, 24),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Reset Password',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                
                // Subtitle
                Text(
                  'Enter the OTP sent to ${widget.email} and your new password',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey600,
                      ),
                ),
                
                const SizedBox(height: 32),
                
                // OTP Field
                MyTextField(
                  controller: _otpController,
                  hintText: 'Enter OTP',
                  prefixImage: 'assets/images/auth/lock_icon.svg',
                  keyboardType: TextInputType.number,
                ),
                
                const SizedBox(height: 20),
                
                // New Password Field
                MyTextField(
                  controller: _passwordController,
                  hintText: 'New Password',
                  prefixImage: 'assets/images/auth/lock_icon.svg',
                  obscureText: _obscurePassword,
                  suffixImage: 'assets/images/auth/eye_icon.svg',
                  onSuffixImageTap: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                
                const SizedBox(height: 20),
                
                // Confirm Password Field
                MyTextField(
                  controller: _confirmPasswordController,
                  hintText: 'Confirm New Password',
                  prefixImage: 'assets/images/auth/lock_icon.svg',
                  obscureText: _obscureConfirmPassword,
                  suffixImage: 'assets/images/auth/eye_icon.svg',
                  onSuffixImageTap: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                ),
                
                const SizedBox(height: 40),
                
                // Reset Password Button
                MyButton(
                  onTap: _isLoading ? () {} : () => _handleResetPassword(),
                  buttonText: _isLoading ? 'Resetting...' : 'Reset Password',
                  isDisabled: _isLoading,
                  fullWidth: true,
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
   }
 }

class _Header extends StatelessWidget {
  const _Header({required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.primary,
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          // Pattern overlay
          SvgPicture.asset(
            'assets/images/general/wireframe.svg',
            allowDrawingOutsideViewBox: false,
            fit: BoxFit.cover,
          ),
          // Position logo exactly 40px from the top, centered horizontally
          Positioned(
            top: math.max(60.0, MediaQuery.of(context).size.height * 0.12), // Responsive logo positioning: minimum 60px, or 12% of screen height
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/general/white_logo.svg',
                  allowDrawingOutsideViewBox: false,
                  height: math.max(50.0, MediaQuery.of(context).size.height * 0.08), // Responsive logo height: minimum 50px, or 8% of screen height
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}