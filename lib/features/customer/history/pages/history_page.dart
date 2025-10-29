import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/features/customer/home/domain/repositories/submissions_repository.dart';
import 'package:recycler_app_mobile/features/customer/home/data/models/recent_submission_model.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/features/customer/history/presentation/providers/transactions_provider.dart';
import 'package:recycler_app_mobile/features/customer/history/data/models/redemption_transaction.dart';

/// Customer history screen with two tabs: Collection and Redemption.
/// Implements paginated infinite scroll for the Collection tab.
class HistoryPage extends StatefulWidget {
  final int initialTab;
  const HistoryPage({super.key, this.initialTab = 0});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _activeTab = 0; // 0: Collection, 1: Redemption
  late final ScrollController _scrollController;
  late final ScrollController _redemptionsController;

  final List<RecentSubmissionModel> _submissions = [];
  bool _isInitialLoading = false;
  bool _isLoadingMore = false;
  bool _isRefreshing = false;
  bool _hasMore = true;
  int _page = 1;
  static const int _perPage = 15;

  // Allow external callers (e.g., bottom nav host) to switch tabs
  void setActiveTab(int index) {
    if (_activeTab == index) return;
    setState(() => _activeTab = index);
    if (index == 1) {
      // Ensure redemptions are loaded
      context.read<TransactionsProvider>().loadInitial();
    } else if (index == 0 && _submissions.isEmpty) {
      // Ensure submissions list loads when first switching to the tab
      _fetchNextPage(initial: true);
    }
  }

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _scrollController = ScrollController()..addListener(_onScroll);
    _redemptionsController = ScrollController()..addListener(_onRedemptionsScroll);
    if (_activeTab == 0) {
      _fetchNextPage(initial: true);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<TransactionsProvider>().loadInitial();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _redemptionsController.removeListener(_onRedemptionsScroll);
    _redemptionsController.dispose();
    super.dispose();
  }

  void _onRedemptionsScroll() {
    if (_activeTab != 1) return;
    if (!_redemptionsController.hasClients) return;
    final position = _redemptionsController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      context.read<TransactionsProvider>().loadMore();
    }
  }

  void _onScroll() {
    if (_activeTab != 0) return; // Only paginate on Collection
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      _fetchNextPage();
    }
  }

  Future<void> _fetchNextPage({bool initial = false}) async {
    if (_isLoadingMore || _isInitialLoading || !_hasMore) return;
    setState(() {
      if (initial) {
        _isInitialLoading = true;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final repo = context.read<SubmissionsRepository>();
      final items = await repo.getRecentSubmissions(
        perPage: _perPage,
        page: _page,
        includeItems: true,
      );

      if (!mounted) return;

      setState(() {
        if (_page == 1) _submissions.clear();
        _submissions.addAll(items);
        _hasMore = items.length == _perPage;
        if (_hasMore) _page += 1;
      });
    } catch (_) {
      if (!mounted) return;
      // On error, stop pagination but keep current list
      setState(() {
        _hasMore = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isInitialLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
      _page = 1;
      _hasMore = true;
    });
    await _fetchNextPage(initial: true);
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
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
        body: Column(
        children: [
          const AppTopBar(title: 'Point History', showBack: false),
          _buildTabs(),
          Expanded(
            child: _activeTab == 0
                ? _buildCollectionList()
                : _buildRedemptionList(),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
      child: Container(
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.pointsHistoryTabBgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            _buildTabButton('Submissions', 0),
            _buildTabButton('Redemptions', 1),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final bool isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setActiveTab(index);
        },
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
                'Point Collection',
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
              onRefresh: _onRefresh,
              child: _isInitialLoading && _submissions.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _submissions.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          children: [
                            _buildEmptyState(
                              subtitleText: 'Your recent submission shows here',
                              titleText:
                                  'You do not have any submission activities yet',
                            ),
                          ],
                        )
                      : ListView.separated(
                          controller: _scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          itemBuilder: (context, index) {
                            if (index >= _submissions.length) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16.0),
                                child: _isLoadingMore
                                    ? const Center(
                                        child: CircularProgressIndicator())
                                    : const SizedBox.shrink(),
                              );
                            }
                            return GestureDetector(
                              onTap: () => Navigator.pushNamed(
                                context,
                                AppRoutes.submissionDetail,
                                arguments: _submissions[index],
                              ),
                              child: _buildSubmissionItem(_submissions[index]),
                            );
                          },
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemCount: _submissions.length + 1, // extra for loader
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
      child: Consumer<TransactionsProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isLoading && provider.transactions.isEmpty;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Point Redemption',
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
                  onRefresh: provider.refresh,
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : provider.transactions.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12.0),
                              children: [
                                _buildEmptyState(
                                  subtitleText:
                                      'Your recent transaction shows here',
                                  titleText:
                                      'You do not have any transaction activities yet',
                                ),
                              ],
                            )
                          : ListView.separated(
                              controller: _redemptionsController,
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12.0),
                              itemBuilder: (context, index) {
                                if (index >= provider.transactions.length) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16.0),
                                    child: provider.isLoading && provider.hasMore
                                        ? const Center(
                                            child: CircularProgressIndicator())
                                        : const SizedBox.shrink(),
                                  );
                                }
                                final tx = provider.transactions[index];
                                return _buildRedemptionItem(tx);
                              },
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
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

  /// Shared empty state widget used by both submissions and redemptions tabs
  Widget _buildEmptyState({
    required String subtitleText,
    required String titleText,
  }) {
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

  Widget _buildSubmissionItem(RecentSubmissionModel submission) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pointsHistoryTabBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderLightGray),
            ),
            child: SvgPicture.asset(
              submission.iconPath,
              width: 28,
              height: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  submission.displayName,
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
                        text: '${NumberFormatter.formatWithCommas(submission.totalUnits)} units',
                        style: TextStyle(color: AppColors.brandGreen, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      TextSpan(
                        text: ' - ${_formatSubmissionDate(submission.createdAt)}',
                        style: TextStyle(color: AppColors.greyText, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+${NumberFormatter.formatWithCommas(submission.totalPointsEarned)} pts',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.brandGreen,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSubmissionDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
