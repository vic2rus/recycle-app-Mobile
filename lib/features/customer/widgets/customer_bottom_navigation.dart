import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

class CustomerBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomerBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: _getBottomPadding(context)),
      height: 100,
      decoration: const BoxDecoration(
        color: AppColors.white,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Main bottom bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 90,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Home tab
                  _buildNavItem(
                    index: 0,
                    iconPath: 'assets/images/bottom_nav/outline/home.svg',
                    activeIconPath: 'assets/images/bottom_nav/filled/home.svg',
                    label: 'Home',
                  ),
                  // Redeem tab
                  _buildNavItem(
                    index: 1,
                    iconPath: 'assets/images/bottom_nav/outline/currency.svg',
                    activeIconPath:
                        'assets/images/bottom_nav/filled/currency.svg',
                    label: 'Redeem',
                  ),
                  // Spacer for center button
                  const SizedBox(width: 60),
                  // History tab
                  _buildNavItem(
                    index: 3,
                    iconPath: 'assets/images/bottom_nav/outline/history.svg',
                    activeIconPath:
                        'assets/images/bottom_nav/filled/history.svg',
                    label: 'History',
                  ),
                  // Profile tab
                  _buildNavItem(
                    index: 4,
                    iconPath: 'assets/images/bottom_nav/outline/profile.svg',
                    activeIconPath:
                        'assets/images/bottom_nav/filled/profile.svg',
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          ),
          // Elevated center recycle button
          Positioned(
            top: -40,
            left: MediaQuery.of(context).size.width / 2 - 60,
            child: GestureDetector(
              onTap: () => onTap(2), // Recycle tab
              child: SvgPicture.asset(
                'assets/images/bottom_nav/recycle_icon.svg',
                width: 120,
                height: 120,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Determines appropriate bottom padding based on screen size for larger iPhone models.
  double _getBottomPadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // iPhone 12 Pro: 390px, iPhone 12 Pro Max: 428px
    // Use larger padding for wider screens (iPhone 12 Pro and Pro Max)
    return screenWidth >= 390 ? 20.0 : 0.0;
  }

  /// Build individual navigation tab item with icon and label, handling active/inactive states.
  Widget _buildNavItem({
    required int index,
    required String iconPath,
    required String activeIconPath,
    required String label,
  }) {
    final bool isActive = currentIndex == index;

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              isActive ? activeIconPath : iconPath,
              width: 24,
              height: 24,
              colorFilter: ColorFilter.mode(
                isActive ? AppColors.brandGreen : AppColors.greyText,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.brandGreen : AppColors.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
