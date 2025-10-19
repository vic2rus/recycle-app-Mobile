import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Placeholder page for customer transaction and recycling history.
/// Inputs: None.
/// Outputs: History page widget.
/// Side effects: None.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 100,
              color: AppColors.brandGreen,
            ),
            SizedBox(height: 20),
            Text(
              'Transaction History',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'View your recycling history and rewards',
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