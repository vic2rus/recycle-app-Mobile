import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../../core/components/app_top_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/number_formatter.dart';
import '../../../../core/utils/string_formatter.dart';
import '../../home/presentation/providers/dashboard_provider.dart';
import '../presentation/providers/referrals_provider.dart';
import '../../history/data/models/redemption_transaction.dart';
import '../presentation/providers/referral_transactions_provider.dart';
import '../../../../core/routes/app_routes.dart';

/// Referral List Page
///
/// Displays referral wallet card at the top, and two tabs: Collection and Redemption.
/// Lists are currently stubbed with empty states, matching the History page visuals.
class ReferralListPage extends StatefulWidget {
  final int initialTab; // 0: Collection, 1: Redemption
  const ReferralListPage({super.key, this.initialTab = 0});

  @override
  State<ReferralListPage> createState() => _ReferralListPageState();
}

class _ReferralListPageState extends State<ReferralListPage> {
  int _activeTab = 0;
  final ScrollController _scrollController = ScrollController();
  late final ScrollController _redemptionsController;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _redemptionsController = ScrollController()..addListener(_onRedemptionsScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_activeTab == 0) {
        context.read<ReferralsProvider>().fetchCollectionsInitial();
      } else {
        context.read<ReferralTransactionsProvider>().loadInitial();
      }
    });
  }

  void _setActiveTab(int index) {
    if (_activeTab == index) return;
    setState(() => _activeTab = index);
    if (index == 0) {
      context.read<ReferralsProvider>().fetchCollectionsInitial();
    } else if (index == 1) {
      context.read<ReferralTransactionsProvider>().loadInitial();
    }
  }

  void _onRedemptionsScroll() {
    if (_activeTab != 1) return;
    if (!_redemptionsController.hasClients) return;
    final position = _redemptionsController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      context.read<ReferralTransactionsProvider>().loadMore();
    }
  }

  /// Unified refresh method for Collection tab
  Future<void> _refreshCollections() async {
    if (!mounted) return;
    
    // Refresh both collections and dashboard data (wallet balance)
    await Future.wait([
      context.read<ReferralsProvider>().fetchCollectionsInitial(),
      context.read<DashboardProvider>().refreshDashboardData(),
    ]);
  }

  /// Unified refresh method for Redemption tab
  Future<void> _refreshRedemptions() async {
    if (!mounted) return;
    
    // Refresh both redemption transactions and dashboard data (wallet balance)
    await Future.wait([
      context.read<ReferralTransactionsProvider>().refresh(),
      context.read<DashboardProvider>().refreshDashboardData(),
    ]);
  }

  @override
  void dispose() {
    _redemptionsController.removeListener(_onRedemptionsScroll);
    _redemptionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();
    final int referralBalance =
        dashboardProvider.dashboardData?.points.referralBalance ?? 0;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const AppTopBar(title: 'Referrals', showBack: true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: _buildWalletReferralCard(referralBalance),
          ),
          _buildTabs(),
          Expanded(
            child: _activeTab == 0
                ? _buildCollectionList()
                : _buildRedemptionList(),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletReferralCard(num referralBalance) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        image: const DecorationImage(
          image: AssetImage('assets/images/redemption/bg_wireframe.png'),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadowBlack04,
              blurRadius: 24.0,
              offset: Offset(0.0, 2.0),
              spreadRadius: 0.0),
        ],
      ),
      child: Row(
        children: [
          SvgPicture.asset('assets/images/home/currency_icon.svg',
              width: 44.0, height: 44.0),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Referral Bonus',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.white,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 6.0),
                Text(NumberFormatter.formatCurrency(referralBalance),
                    style: const TextStyle(
                        fontSize: 24,
                        color: AppColors.white,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.pointsHistoryTabBgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _buildTabButton('Collection', 0),
            _buildTabButton('Redemption', 1),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final bool isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _setActiveTab(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isActive ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.brandGreen : AppColors.greyTextTwo,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCollectionList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Referral Collection',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black87,
                ),
              ),
              SvgPicture.asset(
                'assets/images/history/filter.svg',
                width: 28,
                height: 28,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshCollections,
              child: Consumer<ReferralsProvider>(
                builder: (context, prov, _) {
                  if (prov.isCollectionsLoading && prov.collections.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    );
                  }
                  if (prov.collectionsError != null && prov.collections.isEmpty) {
                    return Center(
                      child: Text(
                        prov.collectionsError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (prov.collections.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      children: const [
                        _EmptyState(
                          subtitleText: 'Your recent referral collections show here',
                          titleText:
                              'You do not have any referral collection activities yet',
                        ),
                      ],
                    );
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent - 24 &&
                          !prov.isLoadingMore &&
                          prov.hasMoreCollections) {
                        prov.loadMoreCollections();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      itemBuilder: (ctx, idx) {
                        if (idx == prov.collections.length) {
                          if (prov.isLoadingMore) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            );
                          }

                          return const SizedBox.shrink();
                        }
                        final item = prov.collections[idx];
                        return _ReferralCollectionTile(item: item);
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemCount: prov.collections.length + 1,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRedemptionList() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
      child: Consumer<ReferralTransactionsProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isLoading && provider.transactions.isEmpty;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Referral Redemption',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black87,
                    ),
                  ),
                  SvgPicture.asset(
                    'assets/images/history/filter.svg',
                    width: 28,
                    height: 28,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshRedemptions,
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : provider.transactions.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(vertical: 12.0),
                              children: const [
                                _EmptyState(
                                  subtitleText: 'Your recent referral redemptions show here',
                                  titleText: 'You do not have any referral redemption activities yet',
                                ),
                              ],
                            )
                          : ListView.separated(
                              controller: _redemptionsController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(vertical: 12.0),
                              itemBuilder: (context, index) {
                                if (index >= provider.transactions.length) {
                                  // Load-more indicator
                                  if (provider.hasMore) {
                                    return const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 16.0),
                                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                }
                                final tx = provider.transactions[index];
                                return _buildRedemptionItem(tx);
                              },
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemCount: provider.transactions.length + 1,
                            ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRedemptionItem(RedemptionTransaction tx) {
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
}

/// Shared empty state widget matching History page visuals
class _EmptyState extends StatelessWidget {
  final String subtitleText;
  final String titleText;
  const _EmptyState({required this.subtitleText, required this.titleText});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            subtitleText,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.greyText,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              titleText,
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
    );
  }
}

class _ReferralCollectionTile extends StatelessWidget {
  final dynamic
      item; // use ReferralItem without importing here in widget signature
  const _ReferralCollectionTile({required this.item});

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final m = months[date.month - 1];
    final d = date.day;
    final y = date.year;
    return '$m $d, $y';
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    final local = parts[0];
    final domain = parts[1];
    final keep = local.length >= 2 ? 2 : (local.isNotEmpty ? 1 : 0);
    final prefix = local.substring(0, keep);
    return '$prefix****@$domain';
  }

  @override
  Widget build(BuildContext context) {
    final DateTime date = item.qualifiedAt ?? item.createdAt ?? DateTime.now();
    final String maskedEmail = _maskEmail(item.inviteeEmail);
    final String pointsText =
        '+${NumberFormatter.formatWithCommas(item.awardedPoints)} pts';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.screenBody,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLightGray)),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              'assets/images/referrals/user_avatar.png',
              width: 24,
              height: 24,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (item.inviteeName?.isNotEmpty ?? false)
                      ? item.inviteeName
                      : item.inviteeMasked,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                Text(
                  maskedEmail,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _formatDate(date),
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.greyTextTwo,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            pointsText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.brandGreen,
            ),
          ),
        ],
      ),
    );
  }
}
