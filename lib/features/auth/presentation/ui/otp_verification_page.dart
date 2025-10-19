import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/otp_input_field.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import '../providers/auth_provider.dart';
import '../../../../core/routes/app_routes.dart';

class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({
    super.key,
    required this.email,
    this.userType = UserType.customer,
    this.isFromForgotPassword = false,
  });

  final String email;
  final UserType userType;
  final bool isFromForgotPassword;

  static const double _radius = 24.0;

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  String _otpCode = '';
  bool _isResendEnabled = false;
  int _resendCountdown = 60;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    
    // Auto-resend OTP only if not from forgot password flow
    if (!widget.isFromForgotPassword) {
      // Skip auto-resend to prevent duplicate emails
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  /// Start countdown timer for resend OTP functionality.
  void _startResendTimer() {
    setState(() {
      _isResendEnabled = false;
      _resendCountdown = 60;
    });

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        setState(() {
          _isResendEnabled = true;
        });
        timer.cancel();
      }
    });
  }

  /// Handle resend OTP button press and API call.
  Future<void> _handleResendOtp() async {
    try {
      await Provider.of<AuthProvider>(context, listen: false).resendOtp(widget.email);
      
      if (mounted) {
        ToastService.showSuccess(context, 'OTP sent successfully!');
        _startResendTimer();
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(context, 'Failed to send OTP: $e');
      }
    }
  }

  /// Handle OTP verification using AuthProvider with appropriate navigation based on context.
  void _handleVerifyOtp() async {
    if (_otpCode.length != 6) {
      ToastService.showError(context, 'Please enter the complete 6-digit code.');
      return;
    }

    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    try {
      final success = await authProvider.verifyOtp(
        email: widget.email,
        otpCode: _otpCode,
      );

      if (!mounted) return;

      if (success) {
        ToastService.showSuccess(context, 'OTP verified successfully!');
        
        if (widget.isFromForgotPassword) {
          // Navigate to reset password page
          AppRoutes.navigateToResetPassword(context, email: widget.email);
        } else {
          // Complete registration and navigate to appropriate home
          switch (widget.userType) {
            case UserType.customer:
              Navigator.pushReplacementNamed(context, '/customer-home');
              break;
            case UserType.agent:
              Navigator.pushReplacementNamed(context, '/agent-home');
              break;
          }
        }
      } else {
        final errorMessage = authProvider.errorMessage ?? 'Invalid OTP code. Please try again.';
        ToastService.showError(context, errorMessage);
      }
    } catch (e) {
      if (!mounted) return;
      ToastService.showError(context, 'An unexpected error occurred. Please try again.');
    }
  }

  /// Check if OTP is complete to enable/disable verify button.
  bool _isOtpComplete() {
    return _otpCode.length == 6;
  }

  /// Create masked version of email for display (e.g., j***@gmail.com).
  String _getMaskedEmail(String email) {
    if (email.isEmpty) return email;
    
    final parts = email.split('@');
    if (parts.length != 2) return email;
    
    final username = parts[0];
    final domain = parts[1];
    
    if (username.length <= 1) return email;
    
    final maskedUsername = '${username[0]}***';
    return '$maskedUsername@$domain';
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
              height: MediaQuery.of(context).size.height,
              width: double.infinity,
              child: Stack(
                children: [
                  // Header with pattern (full height)
                  _Header(cs: cs),
                  // Main card-like sheet (positioned to overlap header)
                  Positioned(
                    top: math.max(150.0, MediaQuery.of(context).size.height * 0.25),
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: _buildOtpCard(context, cs, authProvider),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build the main OTP verification sheet that overlaps the header.
  Widget _buildOtpCard(BuildContext context, ColorScheme cs, AuthProvider authProvider) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(OtpVerificationPage._radius),
          topRight: Radius.circular(OtpVerificationPage._radius),
        ),
        color: AppColors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 30.0, left: 24.0, right: 24.0),
        child: SingleChildScrollView(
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
                    'Enter OTP code',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'We sent OTP code to ${_getMaskedEmail(widget.email)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),
              const SizedBox(height: 32),

              // OTP Input Field
              OtpInputField(
                onChanged: (value) {
                  setState(() {
                    _otpCode = value;
                  });
                },
                onCompleted: (value) {
                  setState(() {
                    _otpCode = value;
                  });
                },
              ),
              const SizedBox(height: 32),

              // Verify button
              SizedBox(
                width: double.infinity,
                child: MyButton(
                  buttonText: authProvider.isLoading ? 'Verifying...' : 'Continue',
                  onTap: () => _handleVerifyOtp(),
                  isDisabled: !_isOtpComplete() || authProvider.isLoading,
                ),
              ),

              const SizedBox(height: 24),

              // Resend OTP section
              Center(
                child: Column(
                  children: [
                    Text(
                      "Didn't receive the code?",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.grey600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    if (_isResendEnabled)
                      TextButton(
                        onPressed: _handleResendOtp,
                        style: TextButton.styleFrom(
                          foregroundColor: cs.primary,
                          textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        child: const Text('Resend Code'),
                      )
                    else
                      Text(
                        'Resend code in ${_resendCountdown}s',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.grey600,
                            ),
                      ),
                  ],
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
            top: math.max(60.0, MediaQuery.of(context).size.height * 0.12),
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/general/white_logo.svg',
                  height: math.max(50.0, MediaQuery.of(context).size.height * 0.08),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}