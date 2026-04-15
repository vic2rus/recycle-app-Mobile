import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/app_dropdown.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/entities/user.dart';
import 'package:recycler_app_mobile/core/utils/validation_utils.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:recycler_app_mobile/features/customer/recycle/presentation/providers/locations_provider.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  static const double _radius = 24.0;

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _referralCodeController = TextEditingController();
  bool _obscurePassword = true;

  String? _firstNameError;
  String? _lastNameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;
  String? _locationError;
  String? _userTypeError;
  bool _isLoading = false;

  // User type selection
  String? _selectedUserType;
  int? _selectedLocationId;

  @override
  void initState() {
    super.initState();
    // Prefetch locations for agent signup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<LocationsProvider>(context, listen: false).prefetchLocations();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _referralCodeController.dispose();
    super.dispose();
  }

  /// Validate email format using shared validation utility.
  String? _validateEmail(String email) {
    return ValidationUtils.validateEmail(email);
  }

  /// Validate password strength requirements.
  String? _validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }

    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)').hasMatch(password)) {
      return 'Password must contain uppercase, lowercase, and number';
    }

    return null;
  }

  /// Validate first name input requirements.
  String? _validateFirstName(String firstName) {
    if (firstName.isEmpty) {
      return 'First name is required';
    }

    if (firstName.trim().length < 2) {
      return 'First name must be at least 2 characters';
    }

    return null;
  }

  /// Validate last name input requirements.
  String? _validateLastName(String lastName) {
    if (lastName.isEmpty) {
      return 'Last name is required';
    }

    if (lastName.trim().length < 2) {
      return 'Last name must be at least 2 characters';
    }

    return null;
  }

  /// Validate phone number format.
  String? _validatePhone(String phone) {
    if (phone.isEmpty) {
      return 'Phone number is required';
    }

    // Remove all non-digit characters for validation
    final digitsOnly = phone.replaceAll(RegExp(r'[^\d]'), '');
    
    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    return null;
  }

  /// Validate user type selection.
  String? _validateUserType(String? userType) {
    if (userType == null || userType.isEmpty) {
      return 'Please select a user type';
    }
    return null;
  }

  /// Check if all form fields are valid for submission.
  bool _isFormValid() {
    final firstNameError = _validateFirstName(_firstNameController.text);
    final lastNameError = _validateLastName(_lastNameController.text);
    final phoneError = _validatePhone(_phoneController.text);
    final emailError = _validateEmail(_emailController.text);
    final userTypeError = _validateUserType(_selectedUserType);
    
    // Password validation only for customers
    String? passwordError;
    if (_selectedUserType == 'customer') {
      passwordError = _validatePassword(_passwordController.text);
    }

    // Location validation only for agents
    String? locationError;
    if (_selectedUserType == 'agent' && _selectedLocationId == null) {
      locationError = 'Location is required for agents';
    }

    setState(() {
      _firstNameError = firstNameError;
      _lastNameError = lastNameError;
      _phoneError = phoneError;
      _emailError = emailError;
      _userTypeError = userTypeError;
      _passwordError = passwordError;
      _locationError = locationError;
    });

    return firstNameError == null && 
           lastNameError == null && 
           phoneError == null && 
           emailError == null && 
           userTypeError == null &&
           passwordError == null &&
           locationError == null;
  }

  /// Handle real-time validation when field values change.
  void _onFieldChanged(String field, String value) {
    setState(() {
      switch (field) {
        case 'firstName':
          _firstNameError = _validateFirstName(value);
          break;
        case 'lastName':
          _lastNameError = _validateLastName(value);
          break;
        case 'phone':
          _phoneError = _validatePhone(value);
          break;
        case 'email':
          _emailError = _validateEmail(value);
          break;
        case 'password':
          _passwordError = _validatePassword(value);
          break;
      }
    });
  }

  /// Handle continue button press with form validation and API sign-up.
  void _onContinuePressed() async {
    FocusScope.of(context).unfocus();
    if (!_isFormValid()) {
      ToastService.showError(context, 'Please fill in all required fields correctly.');
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    setState(() {
      _isLoading = true;
    });

    try {
      bool success;
      
      if (_selectedUserType == 'customer') {
        // Customer signup flow
        success = await authProvider.signUp(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          password: _passwordController.text.trim(),
          passwordConfirmation: _passwordController.text.trim(),
          referralCode: _referralCodeController.text.trim().isEmpty ? null : _referralCodeController.text.trim(),
        );

        if (mounted) {
          setState(() {
            _isLoading = false;
          });

          if (success) {
            ToastService.showSuccess(context, 'Registration successful! Please verify your email.');
            
            final emailToPass = _emailController.text.trim();
            // Navigate to OTP verification page with user email
            AppRoutes.navigateToOtpVerification(
              context,
              email: emailToPass,
              userType: UserType.customer,
              isFromForgotPassword: false,
            );
          } else {
            // Show error from AuthProvider
            final errorMessage = authProvider.errorMessage ?? 'Registration failed. Please try again.';
            ToastService.showError(context, errorMessage);
          }
        }
      } else {
        // Agent signup flow
        success = await authProvider.signUpAgent(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          locationId: _selectedLocationId!,
        );

        if (mounted) {
          setState(() {
            _isLoading = false;
          });

          if (success) {
            ToastService.showInfo(
              context, 
              'Registration successful. Your account has been sent to an admin for approval.',
              duration: const Duration(seconds: 10),
            );
            
            // Navigate to login page
            AppRoutes.navigateToLogin(context);
          } else {
            // Show error from AuthProvider
            final errorMessage = authProvider.errorMessage ?? 'Agent registration failed. Please try again.';
            ToastService.showError(context, errorMessage);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ToastService.showError(context, 'An unexpected error occurred. Please try again.');
      }
    }
  }

  /// Open a bottom sheet with two role cards for user type selection.
  void _showUserTypeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (_, setSheetState) {
            String? pending = _selectedUserType;
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderLightGray,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'I am signing up as a...',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose the account type that best describes you.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.greyText,
                        ),
                  ),
                  const SizedBox(height: 20),
                  StatefulBuilder(
                    builder: (_, setCardState) {
                      return Row(
                        children: [
                          Expanded(
                            child: _UserTypeCard(
                              value: 'customer',
                              label: 'Customer',
                              description: 'Recycle materials\n& earn reward points',
                              icon: Icons.recycling_rounded,
                              isSelected: pending == 'customer',
                              hasError: false,
                              onTap: () {
                                setCardState(() => pending = 'customer');
                                setState(() {
                                  _selectedUserType = 'customer';
                                  _userTypeError = null;
                                  _selectedLocationId = null;
                                  _locationError = null;
                                });
                                Navigator.of(sheetCtx).pop();
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _UserTypeCard(
                              value: 'agent',
                              label: 'Agent',
                              description: 'Collect & process recycling submissions',
                              icon: Icons.local_shipping_rounded,
                              isSelected: pending == 'agent',
                              hasError: false,
                              onTap: () {
                                setCardState(() => pending = 'agent');
                                setState(() {
                                  _selectedUserType = 'agent';
                                  _userTypeError = null;
                                });
                                Navigator.of(sheetCtx).pop();
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// Navigate to login screen when user taps "Login" link.
  void _onLoginPressed() {
    AppRoutes.navigateToLogin(context);
  }

  /// Handle Terms & Conditions link press.
  void _onTermsPressed() {
    // Navigate to Terms & Conditions page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigate to Terms & Conditions page')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.primary,
      body: SizedBox(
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
              child: _buildSignUpCard(context, cs),
            ),
          ],
        ),
      ),
    );
  }

  /// Build the main sign up sheet that overlaps the header and extends to the bottom edge of the screen.
  Widget _buildSignUpCard(BuildContext context, ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        // Round only the top corners so the card is flush with the bottom edge
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(_radius),
          topRight: Radius.circular(_radius),
        ),
        color: AppColors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 30.0, left: 24.0, right: 24.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your details below to register',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),
              const SizedBox(height: 20),

              // First Name field
              MyTextField(
                controller: _firstNameController,
                hintText: 'First Name',
                prefixImage: 'assets/images/auth/profile_circle_icon.svg',
                keyboardType: TextInputType.name,
                errorMessage: _firstNameError,
                onChanged: (value) => _onFieldChanged('firstName', value),
              ),
              const SizedBox(height: 12),

              // Last Name field
              MyTextField(
                controller: _lastNameController,
                hintText: 'Last Name',
                prefixImage: 'assets/images/auth/profile_circle_icon.svg',
                keyboardType: TextInputType.name,
                errorMessage: _lastNameError,
                onChanged: (value) => _onFieldChanged('lastName', value),
              ),
              const SizedBox(height: 12),

              // Phone Number field
              MyTextField(
                controller: _phoneController,
                hintText: 'Phone Number',
                prefixImage: 'assets/images/auth/phone_icon.svg',
                keyboardType: TextInputType.phone,
                errorMessage: _phoneError,
                onChanged: (value) => _onFieldChanged('phone', value),
              ),
              const SizedBox(height: 12),

              // Email field
              MyTextField(
                controller: _emailController,
                hintText: 'Enter email',
                prefixImage: 'assets/images/auth/email_icon.svg',
                keyboardType: TextInputType.emailAddress,
                errorMessage: _emailError,
                onChanged: (value) => _onFieldChanged('email', value),
              ),
              const SizedBox(height: 12),

              // User Type Selection
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => _showUserTypeSheet(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _userTypeError != null
                              ? Theme.of(context).colorScheme.error
                              : AppColors.borderLightGray,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          if (_selectedUserType == null)
                            Text(
                              'Select account type',
                              style: TextStyle(
                                color: AppColors.inputHintText,
                                fontWeight: FontWeight.w400,
                              ),
                            )
                          else ...[
                            Icon(
                              _selectedUserType == 'customer'
                                  ? Icons.recycling_rounded
                                  : Icons.local_shipping_rounded,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _selectedUserType == 'customer' ? 'Customer' : 'Agent',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
                          const Spacer(),
                          SvgPicture.asset(
                            'assets/images/home/arrow_down.svg',
                            width: 20,
                            height: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_userTypeError != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _userTypeError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Location dropdown - only for agents
              if (_selectedUserType == 'agent') ...[
                Consumer<LocationsProvider>(
                  builder: (context, locationsProvider, _) {
                    final locations = locationsProvider.locations;
                    final isLoading = locationsProvider.isLoading;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppDropdown<int>(
                          value: _selectedLocationId,
                          items: locations
                              .map((l) => DropdownMenuItem<int>(
                                    value: l.id,
                                    child: Text(l.name),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedLocationId = value;
                              _locationError = null;
                            });
                          },
                          hint: const Text('Select location'),
                          isLoading: isLoading,
                          primaryGroupBy: (id) {
                            try {
                              final location = locations.firstWhere((loc) => loc.id == id);
                              final name = location.stateName?.trim();
                              return (name == null || name.isEmpty) ? 'Other' : name;
                            } catch (_) {
                              return 'Other';
                            }
                          },
                          secondaryGroupBy: (id) {
                            try {
                              final location = locations.firstWhere((loc) => loc.id == id);
                              final name = location.lgaName?.trim();
                              return (name == null || name.isEmpty) ? 'Other' : name;
                            } catch (_) {
                              return 'Other';
                            }
                          },
                        ),
                        if (_locationError != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _locationError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],

              // Password field - only for customers
              if (_selectedUserType == 'customer') ...[
                MyTextField(
                  controller: _passwordController,
                  hintText: 'Enter password',
                  prefixImage: 'assets/images/auth/lock_icon.svg',
                  obscureText: _obscurePassword,
                  errorMessage: _passwordError,
                  suffixImage: 'assets/images/auth/eye_icon.svg',
                  onSuffixImageTap: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  onChanged: (value) => _onFieldChanged('password', value),
                ),
                const SizedBox(height: 12),

                // Referral Code field (optional) - only for customers
                MyTextField(
                  controller: _referralCodeController,
                  hintText: 'Referral Code (optional)',
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 16),
              ],

              // Add spacing for agents without password/referral fields
              if (_selectedUserType == 'agent')
                const SizedBox(height: 16),

              // Terms & Conditions
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'By proceeding, you agree to the ',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed: _onTermsPressed,
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                      textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Terms & Conditions'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Continue button
              MyButton(
                buttonText: 'Continue',
                onTap: _onContinuePressed,
                isLoading: _isLoading,
                fullWidth: true,
                isDisabled: false, // Enable button since validation happens in _onContinuePressed
              ),
              const SizedBox(height: 20),

              // // Divider with "Or signup with"
              // Row(
              //   children: [
              //     const Flexible(child: Divider(color: AppColors.borderLightGray)),
              //     Padding(
              //       padding: const EdgeInsets.symmetric(horizontal: 16.0),
              //       child: Text(
              //         'Or signup with',
              //         style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              //               color: AppColors.grey600,
              //             ),
              //       ),
              //     ),
              //     const Flexible(child: Divider(color: AppColors.borderLightGray)),
              //   ],
              // ),
              // const SizedBox(height: 20),

              // // Social login buttons
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              //   children: [
              //     _SocialIconButton(
              //       asset: 'assets/images/auth/google_icon.svg',
              //       onPressed: () => _onSocialAuthPressed('Google'),
              //       isLoading: _isSocialLoading,
              //     ),
              //     _SocialIconButton(
              //       asset: 'assets/images/auth/fb_icon.svg',
              //       onPressed: () => _onSocialAuthPressed('Facebook'),
              //       isLoading: _isSocialLoading,
              //     ),
              //     _SocialIconButton(
              //       asset: 'assets/images/auth/apple_icon.svg',
              //       onPressed: () => _onSocialAuthPressed('Apple'),
              //       isLoading: _isSocialLoading,
              //     ),
              //   ],
              // ),
              // const SizedBox(height: 24),

              // Login link
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: _onLoginPressed,
                      style: TextButton.styleFrom(
                        foregroundColor: cs.primary,
                        textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      child: const Text('Login'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 40)
            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable card for selecting a user type (Customer or Agent).
class _UserTypeCard extends StatelessWidget {
  const _UserTypeCard({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.hasError,
    required this.onTap,
  });

  final String value;
  final String label;
  final String description;
  final IconData icon;
  final bool isSelected;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final borderColor = isSelected
        ? cs.primary
        : hasError
            ? cs.error
            : AppColors.borderLightGray;
    final bgColor = isSelected ? cs.primary.withValues(alpha: 0.06) : AppColors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected ? cs.primary.withValues(alpha: 0.12) : AppColors.fillLightGray,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: isSelected ? cs.primary : AppColors.grey600,
                  ),
                ),
                const Spacer(),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? cs.primary : AppColors.borderLightGray,
                      width: isSelected ? 5 : 1.5,
                    ),
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? cs.primary : AppColors.darkText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              description,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? cs.primary.withValues(alpha: 0.75) : AppColors.greyText,
                height: 1.3,
              ),
            ),
          ],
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
