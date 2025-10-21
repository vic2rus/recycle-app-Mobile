import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';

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
      body: Stack(
        fit: StackFit.expand,
        children: [
          SvgPicture.asset(
            'assets/images/general/wireframe.svg',
            fit: BoxFit.cover,
          ),
          Column(
            children: [
              const AppTopBar(title: 'History', showBack: false),
              const Expanded(
                child: Center(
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
              ),
            ],
          ),
        ],
      ),
    );
  }
}