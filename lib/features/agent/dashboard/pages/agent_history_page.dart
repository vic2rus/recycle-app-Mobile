import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Placeholder page for agent history functionality.
class AgentHistoryPage extends StatelessWidget {
  const AgentHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: AppColors.greyText.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'History',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Submission history coming soon',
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

