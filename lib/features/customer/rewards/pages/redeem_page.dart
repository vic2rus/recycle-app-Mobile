import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';

/// RedeemPage
///
/// Intent:
/// - Placeholder page for customer redeem/recycle functionality.
/// - Displays recycling-related features and options.
///
/// Inputs: None.
/// Outputs: Redeem page widget.
/// Side effects: None.
class RedeemPage extends StatelessWidget {
  const RedeemPage({super.key});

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
              const AppTopBar(title: 'Redeem', showBack: false),
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.recycling,
                        size: 100,
                        color: AppColors.accent,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Redeem & Recycle',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.black,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Recycle your items and earn rewards!',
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