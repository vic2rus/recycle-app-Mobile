import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/network/network_exceptions.dart';
import '../providers/auth_provider.dart';
import '../../../../core/routes/app_routes.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  static const double _radius = 24.0;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  String? _emailError;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  /// _validateEmail
  ///
  /// Intent:
  /// - Validate email format using standard regex pattern.
  ///
  /// Inputs:
  /// - email: String to validate.
  ///
  /// Outputs:
  /// - Returns null if valid, error message string if invalid.
  ///
  /// Side effects:
  /// - None. Pure validation function.
  String? _validateEmail(String email) {
    if (email.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// _isFormValid
  ///
  /// Intent:
  /// - Check if the email field is valid for submission.
  ///
  /// Inputs:
  /// - None. Uses current form state.
  ///
  /// Outputs:
  /// - Returns true if form is valid, false otherwise.
  ///
  /// Side effects:
  /// - Updates email error state.
  bool _isFormValid() {
    final emailError = _validateEmail(_emailController.text);

    setState(() {
      _emailError = emailError;
    });

    return emailError == null;
  }

  /// _onFieldChanged
  ///
  /// Intent:
  /// - Handle real-time validation when email field value changes.
  ///
  /// Inputs:
  /// - value: String current value of the email field.
  ///
  /// Outputs:
  /// - None. Updates error state.
  ///
  /// Side effects:
  /// - Updates email error state.
  void _onFieldChanged(String value) {
    setState(() {
      _emailError = _validateEmail(value);
    });
  }

  /// _handleResetPassword
  ///
  /// Intent:
  /// - Handle forgot password request by calling the API.
  /// - Navigate to OTP verification page on success.
  /// - Show error messages on failure.
  /// - Handle EMAIL_ALREADY_VERIFIED error without navigating to OTP.
  ///
  /// Inputs:
  /// - None (uses form state and email controller).
  ///
  /// Outputs:
  /// - None (side effects only).
  ///
  /// Side effects:
  /// - Calls forgot password API.
  /// - Shows loading state and error messages.
  /// - Navigates to OTP verification on success only.
  Future<void> _handleResetPassword() async {
    if (!_isFormValid()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    setState(() {
      _isLoading = true;
    });
    
    try {
       await authProvider.forgotPassword(_emailController.text.trim(), 'customer');
       
       if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Navigate to reset password page directly
        await AppRoutes.navigateToResetPassword(
          context,
          email: _emailController.text.trim(),
        );
      }
    } on NetworkException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Handle EMAIL_ALREADY_VERIFIED error specifically
        if (e.errorCode == 'EMAIL_ALREADY_VERIFIED' || 
            e.message.toLowerCase().contains('already verified')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Your email is already verified. You can proceed to login with your existing password.'),
              backgroundColor: Colors.orange,
              action: SnackBarAction(
                label: 'Login',
                textColor: Colors.white,
                onPressed: () {
                  Navigator.of(context).pop(); // Go back to login
                },
              ),
            ),
          );
        } else {
          // Show other network errors with user-friendly message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to send reset code: ${e.message}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('An unexpected error occurred. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// _showSuccessDialog
  ///
  /// Intent:
  /// - Display success dialog after password reset request.
  /// - Inform user that OTP has been sent to their email.
  ///
  /// Inputs: None.
  /// Outputs: None.
  /// Side effects: Shows dialog with success message.
  // void _showSuccessDialog() {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       return AlertDialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(16),
  //         ),
  //         title: const Text(
  //           'Check Your Email',
  //           style: TextStyle(
  //             fontWeight: FontWeight.bold,
  //           ),
  //         ),
  //         content: Text(
  //           'We have sent an OTP to ${_emailController.text}. Please check your email and enter the code to reset your password.',
  //           style: const TextStyle(
  //             fontSize: 14,
  //           ),
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () {
  //               Navigator.of(context).pop();
  //               Navigator.of(context).pop(); // Go back to login
  //             },
  //             child: const Text('OK'),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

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
                child: _buildForgotPasswordCard(context, cs),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// _buildForgotPasswordCard
  ///
  /// Intent:
  /// - Build the main forgot password sheet that overlaps the header and extends to the bottom edge of the screen.
  ///
  /// Inputs:
  /// - context: BuildContext for theming and layout.
  /// - cs: ColorScheme to keep colors consistent with the app theme.
  ///
  /// Outputs:
  /// - Returns a Container widget styled as a card/sheet.
  ///
  /// Side effects:
  /// - None. Pure UI composition.
  Widget _buildForgotPasswordCard(BuildContext context, ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(ForgotPasswordPage._radius),
          topRight: Radius.circular(ForgotPasswordPage._radius),
        ),
        color: AppColors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 30.0, left: 24.0, right: 24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back button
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
                    'Forgot Password?',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const SizedBox(height: 8),
              Text(
                'Enter your email address and we\'ll send you a mail to reset your password',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),
              const SizedBox(height: 32),

              // Email field
              MyTextField(
                controller: _emailController,
                hintText: 'Enter email',
                prefixImage: 'assets/images/auth/email_icon.svg',
                keyboardType: TextInputType.emailAddress,
                errorMessage: _emailError,
                onChanged: _onFieldChanged,
              ),
              const SizedBox(height: 24),

              // Send Reset Link button
              SizedBox(
                width: double.infinity,
                child: MyButton(
                  buttonText: _isLoading ? 'Sending...' : 'Request Password Reset',
                  onTap: _handleResetPassword,
                  isDisabled: _isLoading || _emailError != null || _emailController.text.isEmpty,
                ),
              ),

              const SizedBox(height: 24),

              // Back to login link
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: cs.primary,
                    textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  child: const Text('Back to Login'),
                ),
              ),

              const SizedBox(height: 40),
            ],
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
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Pattern overlay
          SvgPicture.asset(
            'assets/images/general/wireframe.svg',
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
