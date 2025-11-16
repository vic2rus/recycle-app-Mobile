import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../../core/components/app_top_bar.dart';
import '../../../../core/components/my_text_field.dart';
import '../../../../core/components/my_button.dart';
import '../../../../core/entities/user.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/components/toast_service.dart';

/// Agent profile edit page for editing agent personal information.
class AgentProfileEditPage extends StatefulWidget {
  const AgentProfileEditPage({super.key});

  @override
  State<AgentProfileEditPage> createState() => _AgentProfileEditPageState();
}

class _AgentProfileEditPageState extends State<AgentProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  String? _gender; // 'male' or 'female'
  String? _avatarBase64;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _firstNameController = TextEditingController(text: user?.firstName ?? '');
    _lastNameController = TextEditingController(text: user?.lastName ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _gender = user?.gender;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Pick avatar image from gallery.
  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    final b64 = base64Encode(bytes);

    // Infer MIME type from extension
    String mime = 'image/jpeg';
    final name = picked.name.toLowerCase();
    if (name.endsWith('.png')) mime = 'image/png';
    if (name.endsWith('.jpg') || name.endsWith('.jpeg')) mime = 'image/jpeg';

    setState(() {
      _avatarBase64 = 'data:$mime;base64,$b64';
    });
  }

  /// Save profile changes.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phone: _phoneController.text.trim(),
      avatarBase64: _avatarBase64,
      gender: _gender,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      ToastService.showSuccess(context, 'Profile updated successfully');
      // Navigate back to profile screen
      if (mounted) {
        Navigator.pop(context);
        // Fetch fresh profile data from server
        auth.fetchProfile();
      }
    } else {
      final err = auth.errorMessage ?? 'Failed to update profile';
      ToastService.showError(context, err);
    }
  }

  /// Build avatar display and picker.
  Widget _buildAvatar(User? user) {
    final ImageProvider? provider = (_avatarBase64 != null)
        ? MemoryImage(base64Decode(_avatarBase64!.split(',').last))
        : (user?.avatarUrl != null && user!.avatarUrl!.isNotEmpty)
            ? NetworkImage(user.avatarUrl!)
            : null;

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 52,
            backgroundColor: AppColors.screenBody,
            backgroundImage: provider,
            child: provider == null
                ? const Icon(
                    Icons.person,
                    color: AppColors.black,
                    size: 52,
                  )
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickAvatar,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.brandGreen,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.white,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: AppColors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build gender selector radio buttons.
  Widget _buildGenderSelector() {
    Widget buildOption(String value, String label) {
      return Expanded(
        child: InkWell(
          onTap: () => setState(() => _gender = value),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.screenBody,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Radio<String>(
                  value: value,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.blackText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Gender',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.blackText,
          ),
        ),
        const SizedBox(height: 12),
        RadioGroup<String>(
          groupValue: _gender,
          onChanged: (val) => setState(() => _gender = val),
          child: Row(
            children: [
              buildOption('male', 'Male'),
              const SizedBox(width: 16),
              buildOption('female', 'Female'),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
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
          const AppTopBar(title: 'Personal Information', showBack: true),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildAvatar(user),
                      const SizedBox(height: 24),
                      MyTextField(
                        controller: _firstNameController,
                        topLabelText: 'First Name',
                        hintText: 'First name',
                        isRequired: true,
                        onChanged: (_) {},
                      ),
                      const SizedBox(height: 16),
                      MyTextField(
                        controller: _lastNameController,
                        topLabelText: 'Last Name',
                        hintText: 'Last name',
                        isRequired: true,
                        onChanged: (_) {},
                      ),
                      const SizedBox(height: 16),
                      MyTextField(
                        controller: _emailController,
                        topLabelText: 'Email Address',
                        hintText: 'Email',
                        isDisabled: true,
                      ),
                      const SizedBox(height: 16),
                      MyTextField(
                        controller: _phoneController,
                        topLabelText: 'Phone Number',
                        hintText: 'Phone',
                        keyboardType: TextInputType.phone,
                        isRequired: true,
                        onChanged: (_) {},
                      ),
                      const SizedBox(height: 16),
                      _buildGenderSelector(),
                      const SizedBox(height: 24),
                      MyButton(
                        buttonText: 'Save Changes',
                        onTap: _save,
                        isLoading: _isSaving,
                        isDisabled: _isSaving,
                        fullWidth: true,
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.black,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

