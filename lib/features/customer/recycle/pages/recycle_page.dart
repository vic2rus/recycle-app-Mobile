import 'package:flutter/material.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// - Main recycle page for customers to manage recycling activities.
/// - Provides interface for recycling items and tracking recycling progress.
class RecyclePage extends StatefulWidget {
  const RecyclePage({super.key});

  @override
  State<RecyclePage> createState() => _RecyclePageState();
}

class _RecyclePageState extends State<RecyclePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.recycling,
              size: 80,
              color: AppColors.brandGreen,
            ),
            SizedBox(height: 20),
            Text(
              'Recycle Items',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.brandGreen,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Start your recycling journey here',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}