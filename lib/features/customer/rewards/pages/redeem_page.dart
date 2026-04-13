import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../presentation/providers/billers_provider.dart';
import '../../history/pages/history_page.dart';
import 'airtime_page.dart';
import 'mobile_data_page.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/features/customer/history/presentation/providers/transactions_provider.dart';
import 'package:recycler_app_mobile/features/customer/history/data/models/redemption_transaction.dart';

/// RedeemPage
///
/// Updated to match design spec: shows four quick actions
/// (Airtime, Data, Electricity, Television) using icons from
/// assets/images/redemption/, and a Recent Transactions section
/// with an empty state when no history is available.
class RedeemPage extends StatefulWidget {
  final void Function(int tabIndex)? onNavigateToHistoryTab;
  const RedeemPage({super.key, this.onNavigateToHistoryTab});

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
      // Load initial transactions for recent redemptions list
      context.read<TransactionsProvider>().loadInitial();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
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
              _buildRecentRedemptions(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// Builds the quick actions grid with Airtime, Data, Electricity, and Television options
  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 360;
          final double iconSize = isCompact ? 22 : 28;
          final EdgeInsets outerPadding = isCompact
              ? const EdgeInsets.all(12)
              : const EdgeInsets.all(16);
          final EdgeInsets tilePadding = isCompact
              ? const EdgeInsets.all(8)
              : const EdgeInsets.all(12);
          final double labelFontSize = isCompact ? 11 : 14;
          final double spacing = isCompact ? 6 : 8;

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: _QuickActionItem(
                  label: 'Airtime',
                  iconPath: 'assets/images/redemption/airtime.png',
                  iconSize: iconSize,
                  outerPadding: outerPadding,
                  tilePadding: tilePadding,
                  labelFontSize: labelFontSize,
                  spacing: spacing,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AirtimePage(),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: _QuickActionItem(
                  label: 'Data',
                  iconPath: 'assets/images/redemption/data.png',
                  iconSize: iconSize,
                  outerPadding: outerPadding,
                  tilePadding: tilePadding,
                  labelFontSize: labelFontSize,
                  spacing: spacing,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MobileDataPage(),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: _QuickActionItem(
                  label: 'Electricity',
                  iconPath: 'assets/images/redemption/electricity.png',
                  iconSize: iconSize,
                  outerPadding: outerPadding,
                  tilePadding: tilePadding,
                  labelFontSize: labelFontSize,
                  spacing: spacing,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.electricity);
                  },
                ),
              ),
              Expanded(
                child: _QuickActionItem(
                  label: 'Television',
                  iconPath: 'assets/images/redemption/television.png',
                  iconSize: iconSize,
                  outerPadding: outerPadding,
                  tilePadding: tilePadding,
                  labelFontSize: labelFontSize,
                  spacing: spacing,
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.television);
                  },
                ),
              ),
            ],
          );
        },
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
              // Prefer switching bottom-nav to History and activating Redemptions tab
              final cb = widget.onNavigateToHistoryTab;
              if (cb != null) {
                cb(1);
              } else {
                // Fallback: push standalone HistoryPage if callback unavailable
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const HistoryPage(initialTab: 1),
                  ),
                );
              }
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

  /// Builds the recent redemptions list or empty/loading state
  Widget _buildRecentRedemptions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Consumer<TransactionsProvider>(
        builder: (context, provider, _) {
          final list = provider.transactions;
          final isLoading = provider.isLoading && list.isEmpty;
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          // Filter out bank withdrawal transactions
          final filtered = list.where((tx) => !_isBankWithdrawal(tx)).toList();
          if (filtered.isEmpty) {
            return _buildEmptyState();
          }
          final sorted = [...filtered]..sort((a, b) => b.date.compareTo(a.date));
          final recent = sorted.take(5).toList();
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recent.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildCompactRedemptionItem(recent[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildCompactRedemptionItem(RedemptionTransaction tx) {
    final isSvg = tx.logoAsset.toLowerCase().endsWith('.svg');
    final iconWidget = isSvg
        ? SvgPicture.asset(tx.logoAsset, width: 32, height: 32)
        : Image.asset(tx.logoAsset, width: 32, height: 32);

    return InkWell(
      onTap: () => Navigator.pushNamed(context, AppRoutes.redemptionDetail, arguments: tx),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.pointsHistoryTabBgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLightGray),
              ),
              child: iconWidget,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StringFormatter.titleCase(tx.itemName),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '₦${NumberFormatter.formatCurrency(tx.amount)}',
                          style: TextStyle(color: AppColors.black, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: ' - ${RedemptionTransaction.formatLongDate(tx.date)}',
                          style: TextStyle(color: AppColors.greyText, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '-${NumberFormatter.formatWithCommas(tx.points)} pts',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.red,
              ),
            ),
          ],
        ),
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
          ],
        ),
      ),
    );
  }

  /// Helper method to identify bank withdrawal transactions
  bool _isBankWithdrawal(RedemptionTransaction tx) {
    return tx.type?.toLowerCase() == 'transfer' || 
           tx.itemName.toLowerCase().contains('bank transfer');
  }
}

class _QuickActionItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;
  final double? iconSize;
  final EdgeInsets? outerPadding;
  final EdgeInsets? tilePadding;
  final double? labelFontSize;
  final double? spacing;

  const _QuickActionItem({
    required this.iconPath,
    required this.label,
    this.onTap,
    this.iconSize,
    this.outerPadding,
    this.tilePadding,
    this.labelFontSize,
    this.spacing,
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
        padding: outerPadding ?? const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: tilePadding ?? const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.screenBody,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: iconSize ?? 28,
                  height: iconSize ?? 28,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: spacing ?? 8),
            Text(
              label,
              style: TextStyle(
                fontSize: labelFontSize ?? 14,
                color: AppColors.blackText,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              softWrap: false,
            ),
          ],
        ),
      ),
    );
  }
}
