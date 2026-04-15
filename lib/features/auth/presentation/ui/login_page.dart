import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/core/utils/validation_utils.dart';
import 'package:recycler_app_mobile/core/navigation/navigator_key.dart';
import '../providers/auth_provider.dart';
import 'package:recycler_app_mobile/core/services/biometric_service.dart';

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
  bool _obscurePassword = true;
  AuthProvider? _authProviderRef;
  bool _reactivationSheetShown = false;

  @override
  void initState() {
    super.initState();
    // Listen for pendingDeletionDate changes so the sheet appears whether
    // LoginPage was mounted fresh or is being reused by AuthWrapper.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _authProviderRef = Provider.of<AuthProvider>(context, listen: false);
      _authProviderRef!.addListener(_onAuthProviderChanged);
      _onAuthProviderChanged();
    });
  }

  void _onAuthProviderChanged() {
    if (!mounted || _reactivationSheetShown) return;
    final provider = _authProviderRef;
    if (provider == null) return;
    final pending = provider.pendingDeletionDate;
    if (pending != null) {
      // Do NOT consume — AuthWrapper must keep seeing it to block home routing
      // until the user actually cancels via API.
      _reactivationSheetShown = true;
      _showReactivationSheet(context, provider, pending);
    }
  }

  @override
  void dispose() {
    _authProviderRef?.removeListener(_onAuthProviderChanged);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!_isFormValid()) {
      ToastService.showError(context, 'Please fill in all required fields.');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Try customer login first
    bool loginSuccess = await authProvider.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      userType: UserType.customer,
    );

    // Handle customer login result
    if (loginSuccess && authProvider.isAuthenticated && mounted) {
      _handleSuccessfulLogin();
      return;
    } else if (!loginSuccess && mounted && authProvider.errorMessage != null) {
      // Store the customer login error message
      final customerError = authProvider.errorMessage!;
      debugPrint('Customer login error: $customerError');

      // Check if this is an unverified email error - show dialog and return
      if (customerError.toLowerCase().contains('verify your email') ||
          customerError.toLowerCase().contains('email not verified')) {
        _showEmailNotVerifiedDialog();
        return;
      }

      // For other customer login errors, try agent login
      loginSuccess = await authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        userType: UserType.agent,
      );

      // Handle agent login result
      if (loginSuccess && authProvider.isAuthenticated && mounted) {
        _handleSuccessfulLogin();
        return;
      } else if (!loginSuccess && mounted) {
        // Both login attempts failed - show the customer error (first attempt)
        // since that's usually more relevant to the user
        final errorToShow = customerError;

        // Clear any prior toasts and show error with local context
        if (!mounted) return;
        ToastService.dismissAll();
        debugPrint('LoginPage: Showing error toast -> $errorToShow');
        ToastService.showError(context, errorToShow);
      }
    }
  }

  /// Handle biometric login
  Future<void> _handleBiometricLogin() async {
    FocusScope.of(context).unfocus();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Attempt biometric login
    final success = await authProvider.loginWithBiometric();

    if (!mounted) return;

    if (success && authProvider.isAuthenticated) {
      _handleSuccessfulLogin();
    } else {
      // Check if error message indicates user needs to login with password first
      final errorMsg = authProvider.errorMessage;
      if (errorMsg != null && errorMsg.contains('login with password')) {
        ToastService.showError(
          context,
          'Please login with your password first to enable biometric authentication.',
        );
      } else {
        ToastService.showError(
          context,
          'Biometric authentication failed. Please use password to login.',
        );
      }
    }
  }

  /// Handle successful login navigation and toast.
  /// If deletion is pending, AuthWrapper will re-render LoginPage which shows
  /// the reactivation sheet via initState. Otherwise navigate to home.
  void _handleSuccessfulLogin() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Deletion pending — AuthWrapper handles showing LoginPage + reactivation sheet.
    if (authProvider.pendingDeletionDate != null) return;

    // Normal login — show toast and navigate to home.
    final navCtx = navigatorKey.currentContext;
    if (navCtx == null) return;
    ToastService.showSuccess(navCtx, 'Login successful! Welcome back.');
    _navigateToHome(navCtx, authProvider);
  }

  void _navigateToHome(BuildContext ctx, AuthProvider authProvider) {
    final userType = authProvider.currentUser?.userType;
    switch (userType) {
      case UserType.customer:
        Navigator.pushNamedAndRemoveUntil(ctx, AppRoutes.customerHome, (route) => false);
        break;
      case UserType.agent:
        Navigator.pushNamedAndRemoveUntil(ctx, AppRoutes.agentHome, (route) => false);
        break;
      case null:
        break;
    }
  }

  /// Bottom sheet shown when a user logs in with a pending account deletion.
  void _showReactivationSheet(
    BuildContext ctx,
    AuthProvider authProvider,
    DateTime deletionDate,
  ) {
    final daysLeft = deletionDate.difference(DateTime.now()).inDays.clamp(0, 30);
    final formattedDate = DateFormat('dd MMM yyyy').format(deletionDate);

    showModalBottomSheet<void>(
      context: ctx,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return _ReactivationSheet(
          daysLeft: daysLeft,
          formattedDate: formattedDate,
          onCancel: () async {
            final sheetNavigator = Navigator.of(sheetCtx);
            final ok = await authProvider.cancelAccountDeletion();
            sheetNavigator.pop();
            if (ok) {
              // AuthWrapper will reactively swap to the home screen now that
              // pendingDeletionDate has been cleared on the provider.
              final rootCtx = navigatorKey.currentContext;
              if (rootCtx != null) {
                ToastService.showSuccess(rootCtx, 'Account deletion cancelled. Welcome back!');
              }
            } else {
              // Allow retry if cancel failed
              _reactivationSheetShown = false;
            }
          },
          onDismiss: () {
            // User tapped "Cancel" — close sheet, stay on login page (deletion still pending)
            Navigator.of(sheetCtx).pop();
            // Allow the sheet to be re-shown on the next login attempt
            _reactivationSheetShown = false;
          },
        );
      },
    );
  }

  bool _isFormValid() {
    return ValidationUtils.isValidEmail(_emailController.text.trim()) &&
        _passwordController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.brandGreen,
      body: Selector<AuthProvider, AuthState>(
        selector: (context, authProvider) => authProvider.state,
        shouldRebuild: (previous, next) {
          // Only rebuild if transitioning to/from authenticated
          return previous != next &&
              (next == AuthState.authenticated ||
                  previous == AuthState.authenticated);
        },
        builder: (context, state, child) {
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
                    top: math.max(
                        150.0,
                        MediaQuery.of(context).size.height *
                            0.25), // Responsive positioning: minimum 150px, or 25% of screen height
                    bottom: 0, // Extend card to the bottom of the viewport
                    left: 0,
                    right: 0,
                    child: _buildLoginCard(context, cs),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginCard(BuildContext context, ColorScheme cs) {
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
                  onChanged: (value) =>
                      setState(() {}), // Trigger rebuild for button state
                ),
                const SizedBox(height: 12),

                // Password field
                MyTextField(
                  controller: _passwordController,
                  hintText: 'Enter password',
                  prefixImage: 'assets/images/auth/lock_icon.svg',
                  obscureText: _obscurePassword,
                  suffixImage: 'assets/images/auth/eye_icon.svg',
                  onSuffixImageTap: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  onChanged: (value) =>
                      setState(() {}), // Trigger rebuild for button state
                ),
                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () =>
                        AppRoutes.navigateToForgotPassword(context),
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                      textStyle:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                    ),
                    child: const Text('Forgot Password?'),
                  ),
                ),
                const SizedBox(height: 8),

                // Login button row with biometric option
                Selector<AuthProvider, bool>(
                  selector: (context, p) => p.isLoading,
                  builder: (context, isLoading, _) {
                    final biometricService = context.read<BiometricService>();

                    return FutureBuilder<
                        ({
                          String? email,
                          UserType? userType,
                          String? refreshToken
                        })?>(
                      future: biometricService.getStoredCredentials(),
                      builder: (context, credentialsSnapshot) {
                        // Show biometric only if enabled AND credentials exist
                        final showBiometric = biometricService.isEnabled() &&
                            credentialsSnapshot.hasData &&
                            credentialsSnapshot.data != null;

                        if (!showBiometric) {
                          // No biometric - show full-width login button
                          return SizedBox(
                            width: double.infinity,
                            child: MyButton(
                              buttonText:
                                  isLoading ? 'Signing in...' : 'Continue',
                              onTap: () => _handleLogin(),
                              isDisabled: !_isFormValid() || isLoading,
                              isLoading: isLoading,
                            ),
                          );
                        }

                        // Biometric enabled - show row with both buttons
                        return Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: MyButton(
                                buttonText:
                                    isLoading ? 'Signing in...' : 'Continue',
                                onTap: () => _handleLogin(),
                                isDisabled: !_isFormValid() || isLoading,
                                isLoading: isLoading,
                              ),
                            ),
                            const SizedBox(width: 12),
                            FutureBuilder<bool>(
                              future: biometricService.hasFaceId(),
                              builder: (context, snapshot) {
                                final hasFaceId = snapshot.data ?? false;
                                final icon = hasFaceId
                                    ? 'assets/images/auth/face_id_icon.svg'
                                    : 'assets/images/auth/fingerprint.svg';

                                return Material(
                                  color: AppColors.brandGreen,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: isLoading
                                        ? null
                                        : () => _handleBiometricLogin(),
                                    child: Container(
                                      width: 67,
                                      height: 67,
                                      padding: const EdgeInsets.all(16),
                                      child: SvgPicture.asset(
                                        icon,
                                        colorFilter: const ColorFilter.mode(
                                          Colors.white,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),

                // const SizedBox(height: 20),

                // // Divider with "Or login with"
                // Row(
                //   children: [
                //     const Expanded(child: Divider(thickness: 1)),
                //     Padding(
                //       padding: const EdgeInsets.symmetric(horizontal: 12.0),
                //       child: Text(
                //         'Or login with',
                //         style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                //               color: AppColors.grey600,
                //             ),
                //       ),
                //     ),
                //     const Expanded(child: Divider(thickness: 1)),
                //   ],
                // ),

                // const SizedBox(height: 16),

                // // Social row
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                //   children: const [
                //     _SocialIconButton(
                //         asset: 'assets/images/auth/google_icon.svg'),
                //     _SocialIconButton(asset: 'assets/images/auth/fb_icon.svg'),
                //     _SocialIconButton(
                //         asset: 'assets/images/auth/apple_icon.svg'),
                //   ],
                // ),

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
                          textStyle:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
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

  void _showEmailNotVerifiedDialog() {
    final ctx = navigatorKey.currentContext;
    if (ctx != null) {
      showDialog(
        context: ctx,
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
          RepaintBoundary(
            child: SvgPicture.asset(
              'assets/images/general/wireframe.svg',
              allowDrawingOutsideViewBox: false,
              fit: BoxFit.cover,
            ),
          ),
          // Position logo exactly 40px from the top, centered horizontally
          Positioned(
            top: math.max(
                60.0,
                MediaQuery.of(context).size.height *
                    0.12), // Responsive logo positioning: minimum 60px, or 12% of screen height
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RepaintBoundary(
                  child: SvgPicture.asset(
                    'assets/images/general/white_logo.svg',
                    allowDrawingOutsideViewBox: false,
                    height: math.max(
                        50.0,
                        MediaQuery.of(context).size.height *
                            0.08), // Responsive logo height: minimum 50px, or 8% of screen height
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet shown when a user with a pending account deletion logs in.
/// Gives them the choice to cancel the deletion or proceed to home with it still active.
class _ReactivationSheet extends StatefulWidget {
  const _ReactivationSheet({
    required this.daysLeft,
    required this.formattedDate,
    required this.onCancel,
    required this.onDismiss,
  });

  final int daysLeft;
  final String formattedDate;
  final Future<void> Function() onCancel;
  final VoidCallback onDismiss;

  @override
  State<_ReactivationSheet> createState() => _ReactivationSheetState();
}

class _ReactivationSheetState extends State<_ReactivationSheet> {
  bool _isLoading = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF3F3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFEB5757), size: 30),
          ),
          const SizedBox(height: 20),
          const Text(
            'Account Deletion Pending',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.black),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'You recently scheduled your account for deletion. '
            'It will be permanently deleted on ${widget.formattedDate} '
            '(${widget.daysLeft} ${widget.daysLeft == 1 ? 'day' : 'days'} from now).\n\n'
            'Would you like to cancel this request and keep your account?',
            style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.darkText),
            textAlign: TextAlign.center,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Color(0xFFEB5757), fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              onPressed: _isLoading
                  ? null
                  : () async {
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      try {
                        await widget.onCancel();
                      } catch (_) {
                        // no-op — onCancel handles errors internally
                      } finally {
                        if (mounted) setState(() => _isLoading = false);
                      }
                    },
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'Cancel Deletion',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: _isLoading ? null : widget.onDismiss,
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.greyText, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
