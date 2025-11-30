import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../recycle/presentation/providers/materials_provider.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../presentation/providers/dashboard_provider.dart';
import '../data/models/top_deal_model.dart';
import '../data/models/recent_submission_model.dart';
import '../../history/pages/history_page.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/services/push_notifications_service.dart';

/// Home content widget displaying dashboard data with balance cards, quick actions, and achievements.
class CustomerHomeContent extends StatefulWidget {
  final VoidCallback? onNavigateToRecycle;
  final VoidCallback? onNavigateToHistory;
  final VoidCallback? onNavigateToRedeem;
  const CustomerHomeContent({super.key, this.onNavigateToRecycle, this.onNavigateToHistory, this.onNavigateToRedeem});

  @override
  CustomerHomeContentState createState() => CustomerHomeContentState();
}

class CustomerHomeContentState extends State<CustomerHomeContent>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  late PageController _pageController;
  bool _isBalanceVisible = true;
  bool _isVisible = false;
  int _currentPageIndex = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.9);
    _isVisible = true; // Home content is visible by default (initial tab)
    WidgetsBinding.instance.addObserver(this);

    // Defer initial data fetch to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDataWithCache();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    super.dispose();
  }

  /// Load dashboard data with cache-first strategy for instant UI feedback
  void _loadDataWithCache() {
    if (mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final dashboardProvider =
          Provider.of<DashboardProvider>(context, listen: false);
      final materialsProvider =
          Provider.of<MaterialsProvider>(context, listen: false);
      
      // Only fetch data if user is authenticated
      if (authProvider.isAuthenticated && authProvider.currentUser != null) {
        // Load cached data immediately, then refresh in background
        dashboardProvider.loadCachedDataThenRefresh();
        // Prefetch recyclable materials in the background
        materialsProvider.prefetchMaterials();
        // Sync push status from backend profile silently
        try {
          final pushService = context.read<PushNotificationsService>();
          pushService.syncPushStatusFromProfile();
        } catch (_) {}
      }
    }
  }

  /// Fetch dashboard data if the widget is visible
  void _fetchDataIfVisible() {
    if (mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final dashboardProvider =
          Provider.of<DashboardProvider>(context, listen: false);
      final materialsProvider =
          Provider.of<MaterialsProvider>(context, listen: false);
      
      // Only fetch data if user is authenticated
      if (authProvider.isAuthenticated && authProvider.currentUser != null) {
        // Fetch real dashboard data from API
        dashboardProvider.fetchDashboardData();
        // Prefetch recyclable materials in the background
        materialsProvider.prefetchMaterials();
        // Sync push status from backend profile silently
        try {
          final pushService = context.read<PushNotificationsService>();
          pushService.syncPushStatusFromProfile();
        } catch (_) {}
      }
    }
  }

  /// Silently refresh dashboard data if the widget is visible (without loading state)
  void _silentRefreshDataIfVisible() {
    if (mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final dashboardProvider =
          Provider.of<DashboardProvider>(context, listen: false);
      
      // Only refresh data if user is authenticated
      if (authProvider.isAuthenticated && authProvider.currentUser != null) {
        // Silently refresh dashboard data without showing loading state
        dashboardProvider.silentRefreshDashboardData();
      }
    }
  }

  /// Called when the visibility state of this widget changes.
  void onVisibilityChanged(bool isVisible) {
    if (_isVisible != isVisible) {
      _isVisible = isVisible;
      if (isVisible && mounted) {
        _fetchDataIfVisible();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isVisible) {
      _silentRefreshDataIfVisible();
    }
  }

  @override
  void reassemble() {
    super.reassemble();
    if (mounted && _isVisible) {
      _fetchDataIfVisible();
    }
  }

  /// Toggle balance visibility for privacy.
  void _toggleBalanceVisibility() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.screenBody,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: AppColors.brandGreen,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: SafeArea(
          top: false,
          child: Builder(
            builder: (context) {
              return Consumer2<DashboardProvider, AuthProvider>(
                builder: (context, dashboardProvider, authProvider, child) {
                  final double topInset = MediaQuery.of(context).padding.top;
                  return RefreshIndicator(
                    onRefresh: () async {
                      // Only refresh if user is authenticated
                      if (authProvider.isAuthenticated && authProvider.currentUser != null) {
                        await dashboardProvider.refreshDashboardData();
                      }
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Column(
                            children: [
                              // Header section with green background and SVG pattern
                              _buildHeaderSection(
                                  context, authProvider, topInset),
                              // Content below header
                              SizedBox(height: 50),
                              _buildContentSection(dashboardProvider),
                            ],
                          ),
                          // Balance cards positioned to overlap header
                          Positioned(
                            top: 90 + topInset,
                            left: 24,
                            right: 0,
                            child: _buildBalanceCards(dashboardProvider),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// Build header section with green background, SVG pattern, and user greeting.
  Widget _buildHeaderSection(
      BuildContext context, AuthProvider authProvider, double topInset) {
    final firstName = authProvider.currentUser?.firstName ?? 'User';

    return Container(
      height: 180 + topInset,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.brandGreen,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // SVG pattern overlay
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/images/home/login_visual_pattern.svg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 15 + topInset,
            left: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  StringFormatter.capitalizeFirstLetter(firstName),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build balance cards section with swipeable PageView.
  Widget _buildBalanceCards(DashboardProvider dashboardProvider) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView(
            padEnds: false,
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPageIndex = index;
              });
            },
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _buildPointsCard(dashboardProvider),
              ),
              _buildReferralsCard(dashboardProvider),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildPageIndicator(),
      ],
    );
  }

  /// Display user's points balance with toggle visibility.
  Widget _buildPointsCard(DashboardProvider dashboardProvider) {
    final points = dashboardProvider.dashboardData?.points;
    final submissions = dashboardProvider.dashboardData?.submissions;
    final isLoading = dashboardProvider.isLoading;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowBlack04, // Black with 4% opacity
            blurRadius: 24,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section: Currency icon, title, and amount
          Row(
            children: [
              // Currency icon
              Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/images/home/currency_icon.svg',
                  width: 55,
                  height: 55,
                ),
              ),
              const SizedBox(width: 16),
              // Points content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Points',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.greyText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        GestureDetector(
                          onTap: _toggleBalanceVisibility,
                          child: SvgPicture.asset(
                            'assets/images/home/view.svg',
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      isLoading
                          ? 'Loading...'
                          : _isBalanceVisible
                              ? NumberFormatter.formatCurrency(
                                  points?.submissionBalance ?? 0)
                              : '******',
                      style: const TextStyle(
                        fontSize: 24,
                        color: AppColors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Horizontal divider line
          Divider(color: AppColors.greyText.withValues(alpha: 0.3), height: 8),
          const SizedBox(height: 16),
          // Bottom section: Recycled waste info
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/home/green_refresh_icon.svg',
                width: 24,
                height: 24,
              ),
              const SizedBox(width: 8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: isLoading
                          ? 'Loading...'
                          : _isBalanceVisible
                              ? NumberFormatter.formatCountWithUnit(
                                  submissions?.totalCount ?? 0, 'Unit', 'Units')
                              : '****** ****',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.black, // Bold and black part
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: ' Waste Recycled',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.greyText, // Rest remains grey
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build content section below the header.
  Widget _buildContentSection(DashboardProvider dashboardProvider) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Quick Actions section placeholder
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildQuickActionItem(
                      iconAsset: 'assets/images/home/withdraw.svg',
                      label: 'Withdraw',
                      onTap: () => AppRoutes.navigateToWithdraw(context),
                    ),
                    _buildQuickActionItem(
                      iconAsset: 'assets/images/home/redeem.svg',
                      label: 'Redeem',
                      onTap: widget.onNavigateToRedeem ?? () {},
                    ),
                    _buildQuickActionItem(
                      iconAsset: 'assets/images/home/referral.svg',
                      label: 'Referral',
                      onTap: () => AppRoutes.navigateToReferrals(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          _buildAchievementSection(dashboardProvider),
          const SizedBox(height: 30),
          _buildDealsSection(dashboardProvider),
          const SizedBox(height: 30),
          _buildRecentSubmissionsSection(dashboardProvider),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// Build achievement section with user's current achievement status.
  Widget _buildAchievementSection(DashboardProvider dashboardProvider) {
    final currentAchievement = dashboardProvider.dashboardData?.currentAchievement?.name;
    final isLoading = dashboardProvider.isLoading;

    // Don't show section if no achievement is available (similar to deals section)
    if (!isLoading && currentAchievement == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, AppRoutes.achievements),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.achievementBgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.accent),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/images/home/chart.svg',
                width: 40,
                height: 40,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Achievement',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.greyText,
                      ),
                    ),
                    Text(
                      isLoading ? 'Loading...' : currentAchievement!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),
              SvgPicture.asset(
                'assets/images/home/arrow_right.svg',
                width: 24,
                height: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build quick action item with icon and label.
  Widget _buildQuickActionItem({
    required String iconAsset,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgPicture.asset(
              iconAsset,
              width: 32,
              height: 32,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.greyTextTwo,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Display referral bonus amount and users referred count.
  Widget _buildReferralsCard(DashboardProvider dashboardProvider) {
    final points = dashboardProvider.dashboardData?.points;
    final referrals = dashboardProvider.dashboardData?.referrals;
    final isLoading = dashboardProvider.isLoading;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D), // Dark background
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowBlack04, // Black with 4% opacity
            blurRadius: 24,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section: Currency icon, title, and amount
          Row(
            children: [
              // Currency icon (matching points card)
              Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/images/home/currency_icon.svg',
                  width: 55,
                  height: 55,
                ),
              ),
              const SizedBox(width: 16),
              // Referral content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Referral Bonus',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors
                                .white, // Changed to white for dark theme
                            fontWeight:
                                FontWeight.w500, // Match points card weight
                          ),
                        ),
                        GestureDetector(
                          onTap: _toggleBalanceVisibility,
                          child: SvgPicture.asset(
                            'assets/images/home/dark_view.svg',
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      isLoading
                          ? 'Loading...'
                          : _isBalanceVisible
                              ? '${points?.referralBalance ?? 0}'
                              : '******',
                      style: const TextStyle(
                        fontSize: 24,
                        color:
                            AppColors.white, // Changed to white for dark theme
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Horizontal divider line
          Divider(color: AppColors.greyText.withValues(alpha: 0.3), height: 8),
          const SizedBox(height: 16),
          // Bottom section: Users referred info
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/home/orange_refresh_icon.svg',
                width: 24,
                height: 24,
              ),
              const SizedBox(width: 8),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: isLoading
                          ? 'Loading...'
                          : _isBalanceVisible
                              ? '${referrals?.totalCount ?? 0} Users'
                              : '** *****',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors
                            .white, // Bold and white part for dark theme
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: ' Referred',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.greyText, // Rest remains grey
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Display dots to indicate current active card using provided SVG assets.
  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(2, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: SvgPicture.asset(
            _currentPageIndex == index
                ? 'assets/images/home/indicator-1.svg'
                : 'assets/images/home/indicator-2.svg',
            width: _currentPageIndex == index ? 20 : 6,
            height: 6,
          ),
        );
      }),
    );
  }

  /// Build deals section with horizontal scrolling list of deal cards.
  Widget _buildDealsSection(DashboardProvider dashboardProvider) {
    final deals = dashboardProvider.dashboardData?.topDeals ?? [];

    if (deals.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'Top Deals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: deals.length,
            itemBuilder: (context, index) {
              return Padding(
                padding:
                    EdgeInsets.only(right: index < deals.length - 1 ? 16 : 0),
                child: _buildDealCard(deals[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Build individual deal card with image, fallback background, and tap handling.
  Widget _buildDealCard(TopDealModel deal) {
    return GestureDetector(
      onTap: () => _launchDealUrl(deal.url, deal.name),
      child: Container(
        width: 250,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.transparent,
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Background SVG (fallback)
              Positioned.fill(
                child: Container(
                  color: AppColors.dealsBgColor,
                  child: SvgPicture.asset(
                    'assets/images/home/deal_bg_1.svg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // Deal image (overlay)
              Positioned.fill(
                child: Image.network(
                  deal.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Return transparent container to show SVG background
                    return Container(color: Colors.transparent);
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(color: Colors.transparent);
                  },
                ),
              ),
              // Deal name overlay
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Text(
                    StringFormatter.capitalizeFirstLetter(deal.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Launch deal URL in device browser.
  Future<void> _launchDealUrl(String url, String title) async {
    try {
      // Ensure URL has proper scheme
      String processedUrl = url.trim();
      if (!processedUrl.startsWith('http://') && !processedUrl.startsWith('https://')) {
        processedUrl = 'https://$processedUrl';
      }
      
      final Uri uri = Uri.parse(processedUrl);
      
      // Try to launch the URL
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open this deal. Please try again later.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open this deal. Please check your internet connection.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Build recent submissions section with list of user's latest recycling activities.
  Widget _buildRecentSubmissionsSection(DashboardProvider dashboardProvider) {
    final recentSubmissions = dashboardProvider.dashboardData?.recentSubmissions ?? [];
    final isLoading = dashboardProvider.isLoading;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and "See All" button - positioned outside the card
          Row(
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
                  if (widget.onNavigateToHistory != null) {
                    widget.onNavigateToHistory!.call();
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HistoryPage(),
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
          const SizedBox(height: 16),
          // Submissions list or loading/empty state (no background container)
          if (isLoading)
            _buildSubmissionsLoadingState()
          else if (recentSubmissions.isEmpty)
            _buildEmptySubmissionsState()
          else
            _buildSubmissionsList(recentSubmissions),
         ],
       ),
     );
  }

  /// Build loading state for submissions section.
  Widget _buildSubmissionsLoadingState() {
    return Column(
      children: List.generate(5, (index) => 
        Padding(
          padding: EdgeInsets.only(bottom: index < 4 ? 16 : 0),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.greyText.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 16,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.greyText.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(
                        color: AppColors.greyText.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 16,
                width: 60,
                decoration: BoxDecoration(
                  color: AppColors.greyText.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build empty state for submissions section.
  Widget _buildEmptySubmissionsState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowBlack04,
            blurRadius: 8,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            'assets/images/submissions/empty_Illustrations.svg',
            width: 120,
            height: 120,
          ),
          const SizedBox(height: 24),
          const Text(
            'Your recent submission shows here',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'You do not have any submission activities yet',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.greyText,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: MyButton(
              buttonText: 'Recycle Now',
              onTap: () {
                widget.onNavigateToRecycle?.call();
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build list of recent submissions.
  Widget _buildSubmissionsList(List<RecentSubmissionModel> submissions) {
    return Column(
      children: submissions.take(5).map((submission) => 
        Padding(
          padding: EdgeInsets.only(
            bottom: submissions.indexOf(submission) < submissions.length - 1 && submissions.indexOf(submission) < 4 ? 16 : 0
          ),
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.submissionDetail,
              arguments: submission,
            ),
            child: _buildSubmissionItem(submission),
          ),
        ),
      ).toList(),
    );
  }

  /// Build individual submission item.
  Widget _buildSubmissionItem(RecentSubmissionModel submission) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Submission type icon
          Container(
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderLightGray),
            ),
            child: SvgPicture.asset(
              submission.iconPath,
              width: 24,
              height: 24,
            ),
          ),
          const SizedBox(width: 12),
          // Submission details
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
                Text(
                  '${NumberFormatter.formatWithCommas(submission.totalUnits)} units • ${_formatSubmissionDate(submission.createdAt)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.greyText,
                  ),
                ),
              ],
            ),
          ),
          // Points earned
          Text(
            '+${NumberFormatter.formatWithCommas(submission.totalPointsEarned)} pt',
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

  /// Format submission date for display.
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
