import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/components/app_top_bar.dart';
import '../../../../core/components/my_button.dart';
import '../../../../core/components/my_password_text_field.dart';
import '../../../../core/components/toast_service.dart';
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

  String? _currentError;
  String? _newError;
  String? _confirmError;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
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
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}