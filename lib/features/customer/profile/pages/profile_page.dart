import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// ProfilePage
///
/// Intent:
/// - Placeholder page for customer profile management.
/// - Displays user information, settings, and account options.
///
/// Inputs: None.
/// Outputs: Profile page widget.
/// Side effects: None.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person,
              size: 100,
              color: AppColors.brandGreen,
            ),
            SizedBox(height: 20),
            Text(
              'Profile',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Manage your account and preferences',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyText,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            Text(
              'Features coming soon...',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.greyText,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}