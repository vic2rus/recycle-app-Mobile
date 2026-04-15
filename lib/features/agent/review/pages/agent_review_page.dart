import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/material_asset_utils.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/submission_status_utils.dart';
import '../presentation/providers/review_provider.dart';

/// Agent review search page with debounced submission lookup.
class AgentReviewPage extends StatefulWidget {
  const AgentReviewPage({super.key});

  @override
  State<AgentReviewPage> createState() => _AgentReviewPageState();
}

class _AgentReviewPageState extends State<AgentReviewPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Build search result card.
  Widget _buildSearchResult(BuildContext context, ReviewProvider provider) {
    final submission = provider.submission;
    if (submission == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.agentReviewDetail,
          arguments: submission,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowBlack04,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Material icon
            _buildMaterialIcon(submission.items?.first.material.name ?? 'Plastic'),
            const SizedBox(width: 12),
            
            // Customer info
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
                    '#${submission.dropoffId} • ${SubmissionStatusUtils.formatDate(submission.createdAt)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.greyText,
                    ),
                  ),
                ],
              ),
            ),
            
            // Points and status
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${NumberFormatter.formatWithCommas(submission.displayPoints)} pts',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandGreen,
                  ),
                ),
                const SizedBox(height: 4),
                _buildStatusBadge(submission.status),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build material icon with colored background.
  Widget _buildMaterialIcon(String materialName) {
    final assetPath = MaterialAssetUtils.assetFor(materialName);
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.fillLightGray,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: SvgPicture.asset(
        assetPath,
        fit: BoxFit.contain,
      ),
    );
  }

  /// Build status badge.
  Widget _buildStatusBadge(String status) {
    Color badgeColor;
    switch (status.toLowerCase()) {
      case 'pending':
        badgeColor = Colors.orange;
        break;
      case 'approved':
        badgeColor = AppColors.brandGreen;
        break;
      case 'rejected':
        badgeColor = Colors.red;
        break;
      default:
        badgeColor = AppColors.greyText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        SubmissionStatusUtils.formatStatus(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: badgeColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReviewProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.screenBody,
          appBar: AppBar(
            title: const Text('Submissions'),
            backgroundColor: AppColors.white,
            elevation: 0,
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Submission ID label
                const Text(
                  'Submission ID',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Search field
                MyTextField(
                  controller: _searchController,
                  hintText: 'Enter submission ID',
                  onChanged: (value) {
                    provider.searchSubmission(value);
                  },
                ),
                const SizedBox(height: 20),
                
                // Search Result section
                Row(
                  children: [
                    const Text(
                      'Search Result',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Search results or states
                if (provider.isSearching)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (provider.hasSubmission)
                  _buildSearchResult(context, provider)
                else if (provider.errorMessage != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        provider.errorMessage!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        _searchController.text.trim().isEmpty
                            ? 'Enter a submission ID to search'
                            : _searchController.text.trim().length < 5
                                ? 'Enter at least 5 characters to search'
                                : 'Enter a submission ID to search',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.greyText.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

