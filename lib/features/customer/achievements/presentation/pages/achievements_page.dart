import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:recycler_app_mobile/features/customer/achievements/presentation/providers/achievements_provider.dart';
import 'package:recycler_app_mobile/features/customer/home/presentation/providers/dashboard_provider.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AchievementsProvider>().fetchAchievements();
      // Ensure dashboard data is available for the header stats
      final dashboardProvider = context.read<DashboardProvider>();
      if (!dashboardProvider.hasData && !dashboardProvider.isLoading) {
        dashboardProvider.fetchDashboardData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();
    final achievementsProvider = context.watch<AchievementsProvider>();
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    final points = dashboardProvider.dashboardData?.points.totalBalance ?? 0;
    final unitsRecycled =
        dashboardProvider.dashboardData?.submissions.approvedCount ?? 0;
    final formatter = NumberFormat('#,###');

    return Scaffold(
      backgroundColor: AppColors.screenBody,
      appBar: AppBar(
        backgroundColor: AppColors.screenBody,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/images/general/back_icon.svg',
            colorFilter: const ColorFilter.mode(
              AppColors.black,
              BlendMode.srcIn,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Achievement',
          style: TextStyle(
            color: AppColors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Profile Avatar
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.screenBody,
                backgroundImage: user?.avatarUrl != null
                    ? NetworkImage(user!.avatarUrl!)
                    : const AssetImage('assets/images/settings/avatar_icon.png')
                        as ImageProvider,
              ),
            ),
            const SizedBox(height: 24),

            // Stats Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.amber),
                        ),
                        child: SvgPicture.asset(
                          'assets/images/home/currency_icon.svg',
                          colorFilter: const ColorFilter.mode(
                            Colors.amber,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your Points',
                            style: TextStyle(
                              color: AppColors.greyText,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            formatter.format(points),
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: AppColors.borderLightGray,
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.brandGreen.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.brandGreen),
                        ),
                        child: SvgPicture.asset(
                          'assets/images/home/green_refresh_icon.svg',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Unit Recycled',
                            style: TextStyle(
                              color: AppColors.greyText,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            formatter.format(unitsRecycled),
                            style: const TextStyle(
                              color: AppColors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Achievements Grid
            achievementsProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: achievementsProvider.achievements.length,
                    itemBuilder: (context, index) {
                      final achievement =
                          achievementsProvider.achievements[index];
                      final isUnlocked = achievement.isUnlocked;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/settings/achievement_icon.png',
                              width: 50,
                              height: 50,
                              color: isUnlocked ? null : Colors.grey,
                              colorBlendMode:
                                  isUnlocked ? null : BlendMode.saturation,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              achievement.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isUnlocked ? Colors.black : Colors.grey,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${achievement.submissionsRequired} units',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            if (isUnlocked) ...[
                              const SizedBox(height: 4),
                              const Text(
                                'UNLOCKED',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

