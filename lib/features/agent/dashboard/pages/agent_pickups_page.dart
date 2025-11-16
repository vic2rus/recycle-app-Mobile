import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Placeholder page for agent pickups functionality.
class AgentPickupsPage extends StatelessWidget {
  const AgentPickupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBody,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_shipping_outlined,
              size: 80,
              color: AppColors.greyText.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'Pickups',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pickup management coming soon',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyText.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

