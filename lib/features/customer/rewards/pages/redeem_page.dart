import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../presentation/providers/billers_provider.dart';
import '../../history/pages/history_page.dart';
import 'airtime_page.dart';
import 'mobile_data_page.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';

/// RedeemPage
///
/// Updated to match design spec: shows four quick actions
/// (Airtime, Data, Electricity, Television) using icons from
/// assets/images/redemption/, and a Recent Transactions section
/// with an empty state when no history is available.
class RedeemPage extends StatefulWidget {
  const RedeemPage({super.key});

  @override
  State<RedeemPage> createState() => _RedeemPageState();
}

class _RedeemPageState extends State<RedeemPage> {
  @override
  void initState() {
    super.initState();
    // Background fetch of points cap on entering RedeemPage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BillersProvider>().loadPointsCap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppTopBar(title: 'Redeem Points', showBack: false),
              const SizedBox(height: 24),
              _buildQuickActions(context),
              const SizedBox(height: 24),
              _buildRecentTransactionsHeader(context),
              const SizedBox(height: 32),
              _buildEmptyState(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the quick actions grid with Airtime, Data, Electricity, and Television options
  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _QuickActionItem(
            label: 'Airtime',
            iconPath: 'assets/images/redemption/airtime.png',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AirtimePage(),
                ),
              );
            },
          ),
          _QuickActionItem(
            label: 'Data',
            iconPath: 'assets/images/redemption/data.png',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const MobileDataPage(),
                ),
              );
            },
          ),
          _QuickActionItem(
            label: 'Electricity',
            iconPath: 'assets/images/redemption/electricity.png',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.electricity);
            },
          ),
          _QuickActionItem(
            label: 'Television',
            iconPath: 'assets/images/redemption/television.png',
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.television);
            },
          ),
        ],
      ),
    );
  }

  /// Builds the recent transactions header with "See All" navigation
  Widget _buildRecentTransactionsHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Recent Transactions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const HistoryPage(),
                ),
              );
            },
            child: const Text(
              'See All',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.brandGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the empty state for transactions with illustration and "Redeem Now" button
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/images/submissions/empty_Illustrations.svg',
              height: 120,
              width: 120,
            ),
            const SizedBox(height: 12),
            Text(
              'Your recent transaction shows here',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.greyText,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'You do not have any transaction activities yet',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
            MyButton(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 32),
              fontSize: 12,
              buttonText: 'Redeem Now',
              onTap: () {
                debugPrint('Redeem Now tapped');
              },
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.black,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;

  const _QuickActionItem({
    required this.iconPath,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ??
          () {
            debugPrint("Tapped on $label");
          },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.screenBody,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 28,
                  height: 28,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.blackText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
