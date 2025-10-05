import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import '../../domain/entities/user.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  static const double _radius = 24.0;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// _handleLogin
  ///
  /// Intent:
  /// - Handle login form submission with validation and authentication.
  /// - Shows loading state and error handling.
  /// - User type is determined from API response and used for navigation.
  ///
  /// Inputs: None (uses form controllers).
  /// Outputs: None.
  /// Side effects: Triggers authentication and navigation on success.
  void _handleLogin() async {
    if (!_isFormValid()) {
      ToastService.showError(context, 'Please fill in all required fields.');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Try customer login first, then agent if that fails
    bool loginSuccess = await authProvider.login(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      userType: UserType.customer,
    );

    // If customer login fails, try agent login
    if (!loginSuccess && mounted) {
      loginSuccess = await authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        userType: UserType.agent,
      );
    }

    if (authProvider.isAuthenticated && mounted) {
      // Show success toast
      ToastService.showSuccess(context, 'Login successful! Welcome back.');
      
      // Navigate based on user type from API response
      final userType = authProvider.currentUser?.userType;
      switch (userType) {
        case UserType.customer:
          Navigator.pushReplacementNamed(context, '/customer-home');
          break;
        case UserType.agent:
          Navigator.pushReplacementNamed(context, '/agent-home');
          break;
        case UserType.admin:
          Navigator.pushReplacementNamed(context, '/admin-home');
          break;
        case null:
          // Handle case where user type is not available
          break;
      }
    } else if (!loginSuccess && mounted && authProvider.errorMessage != null) {
      // Check if this is an unverified email error
      final authProviderInstance = Provider.of<AuthProvider>(context, listen: false);
      if (authProviderInstance.state == AuthState.error) {
        // Check if the error message indicates unverified email
        final errorMessage = authProvider.errorMessage!;
        if (errorMessage.toLowerCase().contains('verify your email') || 
            errorMessage.toLowerCase().contains('email not verified')) {
          _showEmailNotVerifiedDialog();
        } else {
          // Show regular error toast for other login failures
          ToastService.showError(context, errorMessage);
        }
      } else {
        // Show regular error toast for other login failures
        ToastService.showError(context, authProvider.errorMessage!);
      }
    }
  }

  /// _isFormValid
  ///
  /// Intent:
  /// - Check if form has valid input to enable/disable login button.
  ///
  /// Inputs: None (uses form controllers).
  /// Outputs: bool indicating form validity.
  /// Side effects: None.
  bool _isFormValid() {
    return _emailController.text.trim().isNotEmpty &&
           _passwordController.text.isNotEmpty;
  }
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.brandGreen,
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return SingleChildScrollView(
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
                    child: _buildLoginCard(context, cs, authProvider),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// _buildLoginCard
  ///
  /// Intent:
  /// - Build the main login sheet that overlaps the header and extends to the bottom edge of the screen.
  ///
  /// Inputs:
  /// - context: BuildContext for theming and layout.
  /// - cs: ColorScheme to keep colors consistent with the app theme.
  /// - authProvider: AuthProvider for state management.
  ///
  /// Outputs:
  /// - Returns a Container widget styled as a card/sheet.
  ///
  /// Side effects:
  /// - None. Pure UI composition.
  Widget _buildLoginCard(BuildContext context, ColorScheme cs, AuthProvider authProvider) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(LoginPage._radius),
          topRight: Radius.circular(LoginPage._radius),
        ),
        color: AppColors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 30.0, left: 24.0, right: 24.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter your login details below',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey600,
                      ),
                ),
                const SizedBox(height: 20),

                // Email field
                MyTextField(
                  controller: _emailController,
                  hintText: 'Enter email',
                  prefixImage: 'assets/images/auth/email_icon.svg',
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (value) => setState(() {}), // Trigger rebuild for button state
                ),
                const SizedBox(height: 12),

                // Password field
                MyTextField(
                  controller: _passwordController,
                  hintText: 'Enter password',
                  prefixImage: 'assets/images/auth/lock_icon.svg',
                  obscureText: true,
                  onChanged: (value) => setState(() {}), // Trigger rebuild for button state
                ),
                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => AppRoutes.navigateToForgotPassword(context),
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                      textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    child: const Text('Forgot Password?'),
                  ),
                ),
                const SizedBox(height: 8),

                // Continue button
                SizedBox(
                  width: double.infinity,
                  child: MyButton(
                    buttonText: authProvider.isLoading ? 'Signing in...' : 'Continue',
                    onTap: () => _handleLogin(),
                    isDisabled: !_isFormValid() || authProvider.isLoading,
                  ),
                ),

                const SizedBox(height: 20),

                // Divider with "Or login with"
                Row(
                  children: [
                    const Expanded(child: Divider(thickness: 1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Text(
                        'Or login with',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                    ),
                    const Expanded(child: Divider(thickness: 1)),
                  ],
                ),

                const SizedBox(height: 16),

                // Social row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    _SocialIconButton(asset: 'assets/images/auth/google_icon.svg'),
                    _SocialIconButton(asset: 'assets/images/auth/fb_icon.svg'),
                    _SocialIconButton(asset: 'assets/images/auth/apple_icon.svg'),
                  ],
                ),

                const SizedBox(height: 24),

                // Get Started link
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => AppRoutes.navigateToSignUp(context),
                        style: TextButton.styleFrom(
                          foregroundColor: cs.primary,
                          textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        child: const Text('Get Started'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// _showEmailNotVerifiedDialog
  ///
  /// Intent:
  /// - Shows a dialog when user tries to login with an unverified email.
  /// - Provides options to resend OTP or cancel.
  ///
  /// Inputs: None.
  /// Outputs: None.
  /// Side effects: Shows dialog and potentially navigates to OTP verification.
  void _showEmailNotVerifiedDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Email Not Verified'),
          content: const Text(
            'Please verify your email before logging in. Would you like us to resend the verification code?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to OTP verification with the email from login form
                 AppRoutes.navigateToOtpVerification(
                   context,
                   email: _emailController.text.trim(),
                   userType: UserType.customer, // Default user type
                   isFromForgotPassword: false,
                 );
              },
              child: const Text('Resend OTP'),
            ),
          ],
        );
      },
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

class _SocialIconButton extends StatelessWidget {
  const _SocialIconButton({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 56,
      child: OutlinedButton(
        onPressed: () {}, // UI only
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.borderLightGray),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: AppColors.white,
        ),
        child: SvgPicture.asset(asset, width: 24, height: 24),
      ),
    );
  }
}
