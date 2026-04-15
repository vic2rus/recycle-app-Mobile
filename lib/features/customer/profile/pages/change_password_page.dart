import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/components/app_top_bar.dart';
import '../../../../core/components/my_button.dart';
import '../../../../core/components/my_password_text_field.dart';
import '../../../../core/components/toast_service.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  final _deletePasswordController = TextEditingController();

  String? _currentError;
  String? _newError;
  String? _confirmError;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    _deletePasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _currentError = null;
      _newError = null;
      _confirmError = null;
    });

    final current = _currentController.text.trim();
    final password = _newController.text.trim();
    final confirm = _confirmController.text.trim();

    // Basic validation rules
    if (current.isEmpty) {
      setState(() => _currentError = 'Current password is required');
      ToastService.showError(context, 'Current password is required');
      return;
    }
    if (password.isEmpty) {
      setState(() => _newError = 'New password is required');
      ToastService.showError(context, 'New password is required');
      return;
    }
    if (password.length < 6) {
      setState(() => _newError = 'Password must be at least 6 characters');
      ToastService.showError(context, 'Password must be at least 6 characters');
      return;
    }
    
    // Check for uppercase letter
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      setState(() => _newError = 'Password must contain at least one uppercase letter');
      ToastService.showError(context, 'Password must contain at least one uppercase letter');
      return;
    }
    
    // Check for number
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      setState(() => _newError = 'Password must contain at least one number');
      ToastService.showError(context, 'Password must contain at least one number');
      return;
    }
    
    // Check for symbol/special character
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      setState(() => _newError = 'Password must contain at least one symbol');
      ToastService.showError(context, 'Password must contain at least one symbol');
      return;
    }
    if (current == password) {
      setState(() => _newError = 'New password must be different from current password');
      ToastService.showError(context, 'New password must be different from current password');
      return;
    }
    if (confirm.isEmpty) {
      setState(() => _confirmError = 'Please confirm your password');
      ToastService.showError(context, 'Please confirm your password');
      return;
    }
    if (password != confirm) {
      setState(() => _confirmError = 'Passwords do not match');
      ToastService.showError(context, 'Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final ok = await authProvider.changePassword(
      currentPassword: current,
      password: password,
      passwordConfirmation: confirm,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (ok) {
      ToastService.showSuccess(context, 'Password changed successfully');
      // Stay on page; optionally clear fields
      _currentController.clear();
      _newController.clear();
      _confirmController.clear();
    } else {
      final msg = authProvider.errorMessage ?? 'Failed to change password';
      ToastService.showError(context, msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Column(
        children: [
          const AppTopBar(title: 'Security', showBack: true),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Change Password',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.black),
                  ),
                  const SizedBox(height: 10),
                  Divider(),
                  const SizedBox(height: 16),
                  MyPasswordTextField(
                    controller: _currentController,
                    labelText: 'Current Password',
                    hintText: 'Enter current password',
                    isRequired: true,
                    errorMessage: _currentError,
                    onChanged: (_) => setState(() => _currentError = null),
                  ),
                  const SizedBox(height: 16),
                  MyPasswordTextField(
                    controller: _newController,
                    labelText: 'New Password',
                    hintText: 'Enter new password',
                    isRequired: true,
                    errorMessage: _newError,
                    onChanged: (_) => setState(() => _newError = null),
                  ),
                  const SizedBox(height: 16),
                  MyPasswordTextField(
                    controller: _confirmController,
                    labelText: 'Confirm Password',
                    hintText: 'Confirm new password',
                    isRequired: true,
                    errorMessage: _confirmError,
                    onChanged: (_) => setState(() => _confirmError = null),
                  ),
                  const SizedBox(height: 100),
                  MyButton(
                    buttonText: 'Change Password',
                    isLoading: _isLoading,
                    fullWidth: true,
                    isDisabled: _isLoading,
                    onTap: () {
                      _handleSubmit();
                    },
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 8),
                  _deleteAccountTile(context),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  /// Success sheet shown after deletion is scheduled — user taps OK to log out.
  void _showDeletionSuccessSheet(
    BuildContext context,
    DateTime deletionDate,
    NavigatorState navigator,
  ) {
    final formattedDate = DateFormat('dd MMM yyyy').format(deletionDate);

    showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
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
                child: const Icon(Icons.check_circle_outline, color: Color(0xFFEB5757), size: 30),
              ),
              const SizedBox(height: 20),
              const Text(
                'Account Deletion Scheduled',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.black),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Your account will be deleted on $formattedDate. '
                'You can log back in and cancel this request before that date.',
                style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.darkText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
                  },
                  child: const Text('OK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Tappable "Delete Account" row shown below the Change Password form.
  Widget _deleteAccountTile(BuildContext context) {
    return InkWell(
      onTap: () => _showDeleteAccountSheet(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          children: const [
            Icon(Icons.delete_outline, color: Color(0xFFEB5757), size: 22),
            SizedBox(width: 12),
            Text(
              'Delete Account',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFFEB5757),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom sheet that collects the user's password and schedules account deletion.
  void _showDeleteAccountSheet(BuildContext context) {
    _deletePasswordController.clear();

    // Compute the expected deletion date client-side for immediate display.
    final scheduledDate = DateTime.now().add(const Duration(days: 30));
    final formattedDate = DateFormat('dd MMM yyyy').format(scheduledDate);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return _DeleteAccountSheet(
          formattedDate: formattedDate,
          passwordController: _deletePasswordController,
          onConfirm: (sheetSetState, setError) async {
            final password = _deletePasswordController.text.trim();
            if (password.isEmpty) {
              setError('Please enter your password.');
              return;
            }

            final auth = context.read<AuthProvider>();
            final navigator = Navigator.of(context);

            final deletionDate = await auth.scheduleAccountDeletion(
              password: password,
            );

            if (!mounted) return;

            if (deletionDate != null) {
              // Close the password sheet and show the success/confirmation sheet.
              Navigator.of(sheetContext).pop();
              if (mounted) {
                _showDeletionSuccessSheet(context, deletionDate, navigator);
              }
            } else {
              final msg = auth.errorMessage ?? 'Incorrect password. Please try again.';
              setError(msg);
            }
          },
        );
      },
    );
  }
}

/// Stateful inner widget for the delete account bottom sheet.
/// Kept separate so it can manage its own loading/error state without
/// triggering a rebuild of the parent ChangePasswordPage.
class _DeleteAccountSheet extends StatefulWidget {
  const _DeleteAccountSheet({
    required this.formattedDate,
    required this.passwordController,
    required this.onConfirm,
  });

  final String formattedDate;
  final TextEditingController passwordController;
  final Future<void> Function(
    StateSetter sheetSetState,
    void Function(String) setError,
  ) onConfirm;

  @override
  State<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends State<_DeleteAccountSheet> {
  bool _isLoading = false;
  String? _errorMessage;

  void _setError(String msg) {
    if (mounted) setState(() => _errorMessage = msg);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        // Push content above the keyboard when it appears
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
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
          const Text(
            'Delete Account',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.black,
            ),
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.darkText,
              ),
              children: [
                const TextSpan(
                  text: 'Your account will be permanently deleted on ',
                ),
                TextSpan(
                  text: widget.formattedDate,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(
                  text: '. You will be logged out immediately.\n\n'
                      'You have 30 days to log back in and cancel this request.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          MyPasswordTextField(
            controller: widget.passwordController,
            labelText: 'Confirm your password',
            hintText: 'Enter your password',
            isRequired: true,
            errorMessage: _errorMessage,
            onChanged: (_) {
              if (_errorMessage != null) setState(() => _errorMessage = null);
            },
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEB5757),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: _isLoading
                  ? null
                  : () async {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _isLoading = true;
                        _errorMessage = null;
                      });
                      await widget.onConfirm(setState, _setError);
                      if (mounted) setState(() => _isLoading = false);
                    },
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Delete Account',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.greyText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}