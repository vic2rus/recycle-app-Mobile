import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../presentation/providers/agent_dashboard_provider.dart';
import '../data/models/agent_submission_model.dart';
import '../../../customer/home/data/models/top_deal_model.dart';

/// Home content widget displaying agent dashboard data with balance card, top deals, and approved submissions.
class AgentHomeContent extends StatefulWidget {
  final VoidCallback? onNavigateToHistory;
  
  const AgentHomeContent({super.key, this.onNavigateToHistory});

  @override
  AgentHomeContentState createState() => AgentHomeContentState();
}

class AgentHomeContentState extends State<AgentHomeContent>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  bool _isBalanceVisible = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Defer initial data fetch to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Load dashboard data.
  void _loadData() async {
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final dashboardProvider = Provider.of<AgentDashboardProvider>(context, listen: false);
    
    // Check authentication status first to ensure token is valid
    if (!authProvider.isAuthenticated || authProvider.currentUser == null) {
      // If not authenticated, navigate to login immediately
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
      return;
    }
    
    try {
      await dashboardProvider.fetchDashboardData();
    } catch (e) {
      // If dashboard fetch fails due to auth error, the API client will trigger logout
      // No need to handle it here as the interceptor handles it
    }
  }

  /// Toggle balance visibility.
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
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: SafeArea(
          top: false,
          child: Builder(
            builder: (context) {
              return Consumer2<AgentDashboardProvider, AuthProvider>(
                builder: (context, dashboardProvider, authProvider, child) {
                  final double topInset = MediaQuery.of(context).padding.top;
                  return RefreshIndicator(
                    onRefresh: () async {
                      if (authProvider.isAuthenticated && authProvider.currentUser != null) {
                        await Future.wait([
                          dashboardProvider.refreshDashboardData(),
                          authProvider.fetchProfile(),
                        ]);
                      }
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Column(
                            children: [
                              // Header section with green background
                              _buildHeaderSection(context, authProvider, topInset),
                              // Content below header
                              const SizedBox(height: 50),
                              _buildContentSection(dashboardProvider),
                            ],
                          ),
                          // Balance card positioned to overlap header
                          Positioned(
                            top: 90 + topInset,
                            left: 24,
                            right: 24,
                            child: _buildBalanceCard(dashboardProvider),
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

  /// Build header section with green background, SVG pattern, and agent greeting.
  Widget _buildHeaderSection(
      BuildContext context, AuthProvider authProvider, double topInset) {
    final firstName = authProvider.currentUser?.firstName ?? 'Agent';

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
                const Text(
                  'Hello Agent!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  StringFormatter.capitalizeFirstLetter(firstName),
                  style: const TextStyle(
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

  /// Build balance card showing total confirmed points.
  Widget _buildBalanceCard(AgentDashboardProvider dashboardProvider) {
    final totalPoints = dashboardProvider.totalConfirmedPoints;
    final isLoading = dashboardProvider.isLoading;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowBlack04,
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
                        const Text(
                          'Total Confirmed Points',
                          style: TextStyle(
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
                              ? NumberFormatter.formatCurrency(totalPoints)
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
          // Bottom section: Approved submissions info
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
                                  dashboardProvider.approvedSubmissions.length,
                                  'Submission',
                                  'Submissions')
                              : '****** ****',
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const TextSpan(
                      text: ' Approved',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.greyText,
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
  Widget _buildContentSection(AgentDashboardProvider dashboardProvider) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildDealsSection(dashboardProvider),
          const SizedBox(height: 30),
          _buildApprovedSubmissionsSection(dashboardProvider),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// Build deals section with top deals list.
  Widget _buildDealsSection(AgentDashboardProvider dashboardProvider) {
    final topDeals = dashboardProvider.topDeals;
    final isLoading = dashboardProvider.isLoading;

    // Don't show section if no deals available and not loading
    if (!isLoading && topDeals.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Deals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
          ),
          const SizedBox(height: 16),
          if (isLoading)
            _buildDealsLoadingState()
          else
            _buildDealsList(topDeals),
        ],
      ),
    );
  }

  /// Build loading state for deals section.
  Widget _buildDealsLoadingState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandGreen),
        ),
      ),
    );
  }

  /// Build list of deals.
  Widget _buildDealsList(List<TopDealModel> deals) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: deals.length,
        itemBuilder: (context, index) {
          final deal = deals[index];
          return Padding(
            padding: EdgeInsets.only(right: index < deals.length - 1 ? 12 : 0),
            child: _buildDealItem(deal),
          );
        },
      ),
    );
  }

  /// Build individual deal item.
  Widget _buildDealItem(TopDealModel deal) {
    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse(deal.url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        width: 200,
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            deal.image,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: AppColors.greyText.withValues(alpha: 0.1),
                child: const Center(
                  child: Icon(Icons.image_not_supported, color: AppColors.greyText),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Build approved submissions section with list of approved submissions.
  Widget _buildApprovedSubmissionsSection(AgentDashboardProvider dashboardProvider) {
    final allSubmissions = dashboardProvider.allSubmissions;
    final isLoading = dashboardProvider.isLoading;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and "See All" button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'All Handled Submissions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black87,
                ),
              ),
              GestureDetector(
                onTap: widget.onNavigateToHistory,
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
          // Submissions list or loading/empty state
          if (isLoading)
            _buildSubmissionsLoadingState()
          else if (allSubmissions.isEmpty)
            _buildEmptySubmissionsState()
          else
            _buildSubmissionsList(allSubmissions),
        ],
      ),
    );
  }

  /// Build loading state for submissions section.
  Widget _buildSubmissionsLoadingState() {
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
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandGreen),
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
            'No submissions yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Submissions will appear here',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.greyText,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Build list of approved submissions.
  Widget _buildSubmissionsList(List<AgentSubmissionModel> submissions) {
    return Column(
      children: submissions.take(10).map((submission) => 
        Padding(
          padding: EdgeInsets.only(
            bottom: submissions.indexOf(submission) < submissions.length - 1 && submissions.indexOf(submission) < 9 ? 16 : 0
          ),
          child: GestureDetector(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.agentSubmissionDetail,
              arguments: submission,
            ),
            child: _buildSubmissionItem(submission),
          ),
        ),
      ).toList(),
    );
  }

  /// Build individual submission item.
  Widget _buildSubmissionItem(AgentSubmissionModel submission) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Submission image or placeholder
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderLightGray),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: submission.imagePath != null && submission.imagePath!.isNotEmpty
                  ? Image.network(
                      submission.imagePath!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderIcon();
                      },
                    )
                  : _buildPlaceholderIcon(),
            ),
          ),
          const SizedBox(width: 12),
          // Submission details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  submission.customer.fullName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${submission.itemsCount} items • ${_formatSubmissionDate(submission.createdAt)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.greyText,
                  ),
                ),
              ],
            ),
          ),
          // Points and Status
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${NumberFormatter.formatWithCommas(submission.proposedTotalPoints)} pt',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandGreen,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatStatus(submission.status),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _statusColor(submission.status),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build placeholder icon for submissions without images.
  Widget _buildPlaceholderIcon() {
    return Center(
      child: SvgPicture.asset(
        'assets/images/submissions/plastic.svg',
        width: 24,
        height: 24,
        colorFilter: ColorFilter.mode(
          AppColors.greyText.withValues(alpha: 0.5),
          BlendMode.srcIn,
        ),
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

  /// Format status text for display.
  String _formatStatus(String status) {
    return status
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  /// Get color for status text.
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppColors.brandGreen;
      case 'rejected':
        return Colors.red;
      case 'in_review':
      case 'pending':
        return Colors.orange;
      default:
        return AppColors.greyText;
    }
  }
}

