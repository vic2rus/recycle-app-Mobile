import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/app_top_bar.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import '../presentation/providers/agent_history_provider.dart';
import '../data/models/agent_submission_model.dart';

/// Agent history page displaying all submissions with pagination support.
class AgentHistoryPage extends StatefulWidget {
  final int initialTabIndex;
  
  const AgentHistoryPage({super.key, this.initialTabIndex = 0});

  @override
  State<AgentHistoryPage> createState() => AgentHistoryPageState();
}

class AgentHistoryPageState extends State<AgentHistoryPage> {
  late final ScrollController _scrollController;
  int _activeTab = 0; // 0: Pickups, 1: Drop-offs

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTabIndex;
    _scrollController = ScrollController()..addListener(_onScroll);

    // Load initial submissions
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgentHistoryProvider>().loadInitialSubmissions();
    });
  }
  
  /// Public method to set active tab programmatically (for navigation from other screens).
  void setActiveTab(int index) {
    if (mounted && index >= 0 && index <= 1) {
      setState(() {
        _activeTab = index;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Handle scroll events for pagination - load more when near bottom.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      context.read<AgentHistoryProvider>().loadMoreSubmissions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          const AppTopBar(title: 'Submissions History', showBack: false),
          _buildStatCards(),
          _buildFilters(),
          _buildTabs(),
          Expanded(
            child: Consumer<AgentHistoryProvider>(
              builder: (context, provider, _) {
                if (provider.isInitialLoading) {
                  return _buildLoadingState();
                }

                if (provider.errorMessage != null && !provider.hasData) {
                  return _buildErrorState(provider.errorMessage!);
                }

                if (!provider.hasData) {
                  return _buildEmptyState();
                }

                // Filter submissions based on active tab and provider filters
                final filteredSubmissions =
                    provider.filteredSubmissions.where((submission) {
                  if (_activeTab == 0) {
                    return submission.type == 'pickup';
                  } else {
                    return submission.type == 'dropoff';
                  }
                }).toList();

                // Show empty state if filtered list is empty
                if (filteredSubmissions.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: provider.refreshSubmissions,
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 12.0),
                    itemBuilder: (context, index) {
                      if (index >= filteredSubmissions.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: provider.isLoadingMore
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.brandGreen),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        );
                      }
                      return GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.agentSubmissionDetail,
                          arguments: filteredSubmissions[index],
                        ),
                        child: _buildSubmissionItem(filteredSubmissions[index]),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount:
                        filteredSubmissions.length + 1, // extra for loader
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Build stat cards section showing total submissions and total points.
  Widget _buildStatCards() {
    return Consumer<AgentHistoryProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Submissions',
                  value: NumberFormatter.formatWithCommas(provider.totalSubmissions),
                  icon: Icons.assignment_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Total Points',
                  value: NumberFormatter.formatWithCommas(provider.totalPoints),
                  icon: Icons.stars_outlined,
                  valueColor: AppColors.brandGreen,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build individual stat card widget.
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pointsHistoryTabBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLightGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.greyText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.greyText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.black,
            ),
          ),
        ],
      ),
    );
  }

  /// Build filters section with date range and status filters.
  Widget _buildFilters() {
    return Consumer<AgentHistoryProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            children: [
              Expanded(
                child: _buildDateRangeDropdown(provider),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatusDropdown(provider),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build date range dropdown filter.
  Widget _buildDateRangeDropdown(AgentHistoryProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLightGray),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<DateRangeFilter>(
          value: provider.selectedDateRange,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.greyText),
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.black,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            DropdownMenuItem(
              value: DateRangeFilter.today,
              child: Text('Today'),
            ),
            DropdownMenuItem(
              value: DateRangeFilter.thisWeek,
              child: Text('This Week'),
            ),
            DropdownMenuItem(
              value: DateRangeFilter.thisMonth,
              child: Text('This Month'),
            ),
            DropdownMenuItem(
              value: DateRangeFilter.allTime,
              child: Text('All Time'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              provider.setDateRange(value);
            }
          },
        ),
      ),
    );
  }

  /// Build status dropdown filter.
  Widget _buildStatusDropdown(AgentHistoryProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLightGray),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<StatusFilter>(
          value: provider.selectedStatus,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.greyText),
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.black,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            DropdownMenuItem(
              value: StatusFilter.all,
              child: Text('All Status'),
            ),
            DropdownMenuItem(
              value: StatusFilter.approved,
              child: Text('Approved'),
            ),
            DropdownMenuItem(
              value: StatusFilter.rejected,
              child: Text('Rejected'),
            ),
            DropdownMenuItem(
              value: StatusFilter.pending,
              child: Text('Pending'),
            ),
            DropdownMenuItem(
              value: StatusFilter.inReview,
              child: Text('In Review'),
            ),
          ],
          onChanged: (value) {
            if (value != null) {
              provider.setStatusFilter(value);
            }
          },
        ),
      ),
    );
  }

  /// Build loading state for initial data fetch.
  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandGreen),
      ),
    );
  }

  /// Build error state when initial load fails.
  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.greyText.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            const Text(
              'Failed to load submissions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.greyText.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Build empty state when no submissions available.
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
            Text(
              'Submissions will appear here',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.greyText.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Build individual submission item card - matches UI from agent home content.
  Widget _buildSubmissionItem(AgentSubmissionModel submission) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.pointsHistoryTabBgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Submission image or placeholder
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderLightGray),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: submission.imagePath != null &&
                      submission.imagePath!.isNotEmpty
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
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${NumberFormatter.formatWithCommas(submission.itemsCount)} ${submission.itemsCount == 1 ? "item" : "items"}',
                        style: const TextStyle(
                          color: AppColors.brandGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: ' • ${_formatSubmissionDate(submission.createdAt)}',
                        style: const TextStyle(
                          color: AppColors.greyText,
                          fontSize: 12,
                        ),
                      ),
                    ],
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
                '+${NumberFormatter.formatWithCommas(submission.proposedTotalPoints)} pts',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandGreen,
                ),
              ),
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

  /// Build tabs widget for switching between Pickups and Drop-offs.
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
            _buildTabButton('Pickups', 0),
            _buildTabButton('Drop-offs', 1),
          ],
        ),
      ),
    );
  }

  /// Build individual tab button with active/inactive states.
  Widget _buildTabButton(String label, int index) {
    final bool isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activeTab = index;
          });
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
}
