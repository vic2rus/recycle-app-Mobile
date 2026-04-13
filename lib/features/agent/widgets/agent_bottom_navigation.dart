import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';

/// Bottom navigation bar for agent users with Home, Pickup, History, and Profile tabs.
class AgentBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AgentBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(bottom: _getBottomPadding(context)),
      height: 110,
      decoration: const BoxDecoration(
        color: AppColors.white,
        
      ),
      child: Padding(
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
            // Pickup tab
            _buildNavItem(
              index: 1,
              iconPath: 'assets/images/bottom_nav/outline/currency.svg',
              activeIconPath: 'assets/images/bottom_nav/filled/currency.svg',
              label: 'Review',
            ),
            // History tab
            _buildNavItem(
              index: 2,
              iconPath: 'assets/images/bottom_nav/outline/history.svg',
              activeIconPath: 'assets/images/bottom_nav/filled/history.svg',
              label: 'History',
            ),
            // Profile tab
            _buildNavItem(
              index: 3,
              iconPath: 'assets/images/bottom_nav/outline/profile.svg',
              activeIconPath: 'assets/images/bottom_nav/filled/profile.svg',
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  /// Determines appropriate bottom padding based on screen size for larger iPhone models.
  double _getBottomPadding(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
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

    return Expanded(
      child: GestureDetector(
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
      ),
    );
  }
}
