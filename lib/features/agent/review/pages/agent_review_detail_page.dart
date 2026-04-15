import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:recycler_app_mobile/features/auth/presentation/providers/auth_provider.dart';
import '../../dashboard/data/models/agent_submission_model.dart';
import '../presentation/providers/review_provider.dart';
import 'widgets/agent_item_edit_bottom_sheet.dart';

/// Agent review detail page with editable quantities and confirm button.
class AgentReviewDetailPage extends StatefulWidget {
  final AgentSubmissionModel submission;

  const AgentReviewDetailPage({super.key, required this.submission});

  @override
  State<AgentReviewDetailPage> createState() => _AgentReviewDetailPageState();
}

class _AgentReviewDetailPageState extends State<AgentReviewDetailPage> {
  /// Local flag to prevent multiple button clicks during async operations.
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    // Initialize provider with this submission if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Provider already has the submission from search
    });
  }

  /// Handle accept submission button tap.
  void _onAcceptSubmission() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<ReviewProvider>();
      final success = await provider.acceptSubmission();
      
      if (!mounted) return;
      
      if (success) {
        ToastService.showSuccess(context, 'Submission accepted successfully');
        // UI will automatically update to show "Confirm Submission" button
      } else {
        ToastService.showError(
          context,
          provider.errorMessage ?? 'Failed to accept submission',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// Handle hijack submission button tap.
  void _onHijackSubmission() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<ReviewProvider>();
      final success = await provider.hijackSubmission();
      
      if (!mounted) return;
      
      if (success) {
        ToastService.showSuccess(context, 'Submission hijacked successfully');
        // Reload submission with full details including items
        provider.searchSubmission(widget.submission.dropoffId);
        // UI will automatically update with refreshed data
      } else {
        ToastService.showError(
          context,
          provider.errorMessage ?? 'Failed to hijack submission',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// Handle reject submission button tap.
  void _onRejectSubmission() {
    if (_isProcessing) return;

    // Show dialog to collect rejection reason
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Submission'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Please provide a reason for rejecting this submission:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              maxLength: 1000,
              decoration: const InputDecoration(
                hintText: 'Enter rejection reason (min 3 characters)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final reason = reasonController.text.trim();
              if (reason.length < 3) {
                ToastService.showError(ctx, 'Reason must be at least 3 characters');
                return;
              }

              Navigator.pop(ctx);

              setState(() => _isProcessing = true);
              final provider = context.read<ReviewProvider>();
              provider.rejectSubmission(reason).then((success) {
                if (!mounted) return;
                if (success) {
                  ToastService.showSuccess(context, 'Submission rejected successfully');
                  Navigator.pop(context);
                } else {
                  ToastService.showError(
                    context,
                    provider.errorMessage ?? 'Failed to reject submission',
                  );
                }
              }).whenComplete(() {
                if (mounted) setState(() => _isProcessing = false);
              });
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  /// Handle approve submission button tap (generates OTP and navigates to OTP page).
  void _onApproveSubmission() async {
    if (_isProcessing) return;
    
    setState(() => _isProcessing = true);
    
    try {
      final provider = context.read<ReviewProvider>();
      final success = await provider.confirmSubmission();
      
      if (!mounted) return;
      
      if (success) {
        ToastService.showSuccess(context, 'OTP sent to customer');
        // Navigate to OTP page
        Navigator.pushNamed(
          context,
          AppRoutes.agentReviewOtp,
          arguments: {
            'submissionId': widget.submission.id,
          },
        );
      } else {
        ToastService.showError(
          context,
          provider.errorMessage ?? 'Failed to generate OTP',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  

  /// Open maps app with customer address coordinates.
  Future<void> _openMapsWithAddress(String? latitude, String? longitude) async {
    if (latitude == null || longitude == null) {
      ToastService.showError(context, 'Location coordinates not available');
      return;
    }

    final lat = latitude.toString();
    final lng = longitude.toString();
    
    // Use Google Maps URL that works on both iOS and Android
    final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ToastService.showError(context, 'Could not open maps');
      }
    } catch (e) {
      if (!mounted) return;
      ToastService.showError(context, 'Failed to open maps');
    }
  }

  /// Open bottom sheet to edit item quantity.
  void _openEditItemSheet(SubmissionItem item) {
    // Get current submission status and agent assignment
    final provider = context.read<ReviewProvider>();
    final authProvider = context.read<AuthProvider>();
    final currentSubmission = provider.submission ?? widget.submission;
    final currentAgentId = authProvider.currentUser?.id;
    final assignedAgentId = currentSubmission.assignedAgentId;
    
    // Only allow editing if submission is in_review (already accepted)
    if (currentSubmission.status.toLowerCase() != 'in_review') {
      ToastService.showError(
        context,
        'Please accept the submission first before editing quantities',
      );
      return;
    }
    
    // Check if submission is assigned to another agent
    final isAssignedToOtherAgent = assignedAgentId != null && 
        currentAgentId != null && 
        assignedAgentId.toString() != currentAgentId;
    
    if (isAssignedToOtherAgent) {
      ToastService.showError(
        context,
        'Cannot edit. This submission is assigned to another agent. Please hijack it first.',
      );
      return;
    }
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return AgentItemEditBottomSheet(
          item: item,
          onSaved: () {
            // Refresh UI to show updated quantities
            setState(() {});
          },
        );
      },
    );
  }

  /// Build main detail content with items list.
  Widget _buildDetailCard() {
    return Consumer2<ReviewProvider, AuthProvider>(
      builder: (context, provider, authProvider, _) {
        final s = provider.submission ?? widget.submission;
        final currentAgentId = authProvider.currentUser?.id;
        final assignedAgentId = s.assignedAgentId;
        
        // Check if submission is assigned to another agent
        final isAssignedToOtherAgent = assignedAgentId != null && 
            currentAgentId != null && 
            assignedAgentId.toString() != currentAgentId;
        final canEdit = s.status.toLowerCase() == 'in_review' && !isAssignedToOtherAgent;
        // Fallbacks for pickup fields because API transformer may pack them under pickup_location
        final bool isPickup = (s.type).toLowerCase() == 'pickup';
        final String addressLine = s.pickupAddressLine ??
            s.pickupLocation?.addressLine ??
            s.pickupLocation?.address ??
            '';
        final String? latitude = s.pickupLatitude ?? s.pickupLocation?.latitude;
        final String? longitude = s.pickupLongitude ?? s.pickupLocation?.longitude;
        final String? pickupNotes = s.pickupNotes ?? s.pickupLocation?.notes;
        
        if (s.items == null || s.items!.isEmpty) {
          return const Center(child: Text('No items found'));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        // Customer Name
        const Text(
          'Name',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.fillLightGray,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            s.customer.fullName,
            style: const TextStyle(fontSize: 16, color: AppColors.black),
          ),
        ),
        const SizedBox(height: 20),
        
        // Customer Address (if pickup type and address available)
        if (isPickup && addressLine.isNotEmpty) ...[
          const Text(
            'Customer Address',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _openMapsWithAddress(latitude, longitude),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.fillLightGray,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.brandGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      addressLine,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.brandGreen,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.location_on,
                    color: AppColors.brandGreen,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
        
        // Pickup Notes (if available)
        if (isPickup && pickupNotes != null && pickupNotes.isNotEmpty) ...[
          const Text(
            'Pickup Notes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.darkText,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.fillLightGray,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              pickupNotes,
              style: const TextStyle(fontSize: 16, color: AppColors.black),
            ),
          ),
          const SizedBox(height: 20),
        ],
        
        // Items list section
        const Text(
          'Items',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 12),
        
        // Items list (matches customer styling)
        Column(
          children: [
            for (final item in s.items!) ...[
                  GestureDetector(
                    onTap: canEdit ? () => _openEditItemSheet(item) : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.borderLightGray),
                        ),
                      ),
                      child: Row(
                        children: [
                          // 44x44 thumbnail
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: AppColors.borderLightGray.withValues(alpha: 0.2),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                                  ? Image.network(
                                      item.imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(Icons.image, color: AppColors.black87);
                                      },
                                    )
                                  : const Icon(Icons.image, color: AppColors.black87),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Item name and quantity
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  StringFormatter.capitalizeFirstLetter(item.material.name),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.black,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${NumberFormatter.formatWithCommas(provider.getQuantity(item.id))} unit${provider.getQuantity(item.id) == 1 ? '' : 's'}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Points
                          Text(
                            '${NumberFormatter.formatWithCommas(item.pointsPerUnit * provider.getQuantity(item.id))} pt',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brandGreen,
                            ),
                          ),
                          // Edit icon (disabled if not editable)
                          IconButton(
                            icon: Icon(
                              Icons.edit_outlined,
                              color: canEdit 
                                  ? null 
                                  : AppColors.greyText,
                            ),
                            onPressed: canEdit ? () => _openEditItemSheet(item) : null,
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
          ],
        ),
        const SizedBox(height: 24),
        
        // Total Points section - already have provider from outer Consumer
        Builder(
          builder: (context) {
            // Calculate total points from all items
            int totalPoints = 0;
            for (final item in s.items!) {
              final quantity = provider.getQuantity(item.id);
              totalPoints += item.pointsPerUnit * quantity;
            }
            
            return Container(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Points',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    NumberFormatter.formatWithCommas(totalPoints),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandGreen,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final materialName = widget.submission.items?.first.material.name ?? 'Recycle';
    
    return Consumer<ReviewProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBar(
            backgroundColor: AppColors.white,
            elevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: AppColors.black),
            ),
            title: Text(
              '$materialName Recycle',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: _buildDetailCard(),
                ),
              ),
              
              // Button shows based on submission status
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Consumer2<ReviewProvider, AuthProvider>(
                  builder: (context, provider, authProvider, _) {
                    final currentSubmission = provider.submission ?? widget.submission;
                    final isPending = currentSubmission.status.toLowerCase() == 'pending';
                    final isInReview = currentSubmission.status.toLowerCase() == 'in_review';
                    final currentAgentId = authProvider.currentUser?.id;
                    final reviewedByAgentId = currentSubmission.assignedAgentId;
                    final reviewedByAgentIdStr = reviewedByAgentId?.toString();
                    final currentAgentIdStr = currentAgentId;
                    
                    // Check if assigned to an agent
                    final isAssignedToAgent = reviewedByAgentId != null;
                    final isAssignedToCurrentAgent = isAssignedToAgent && 
                        currentAgentIdStr != null && 
                        reviewedByAgentIdStr == currentAgentIdStr;
                    final isAssignedToOtherAgent = isAssignedToAgent && 
                        currentAgentIdStr != null && 
                        reviewedByAgentIdStr != currentAgentIdStr;
                    
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Show reviewer info if in_review and assigned to another agent
                        if (isInReview && isAssignedToOtherAgent && currentSubmission.assignedAgentName != null) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              'This submission is in review by ${currentSubmission.assignedAgentName}',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.greyText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        
                        // Buttons based on status
                        if (isPending) ...[
                          // Pending = not assigned to any agent, show Accept button
                          MyButton(
                            buttonText: 'Accept Submission',
                            onTap: _onAcceptSubmission,
                            backgroundColor: AppColors.brandGreen,
                            foregroundColor: AppColors.white,
                            fullWidth: true,
                            isLoading: provider.isAccepting || _isProcessing,
                            isDisabled: provider.isAccepting || _isProcessing,
                          ),
                        ] else if (isInReview) ...[
                          if (isAssignedToCurrentAgent) ...[
                            // Show Reject and Approve buttons side by side if assigned to current agent
                            Row(
                              children: [
                                Expanded(
                                  child: MyButton(
                                    buttonText: 'Cancel',
                                    onTap: _onRejectSubmission,
                                    backgroundColor: Colors.red,
                                    foregroundColor: AppColors.white,
                                    fullWidth: true,
                                    isLoading: provider.isRejecting,
                                    isDisabled: provider.isRejecting || provider.isApproving || _isProcessing,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: MyButton(
                                    buttonText: 'Approve',
                                    onTap: _onApproveSubmission,
                                    backgroundColor: AppColors.brandGreen,
                                    foregroundColor: AppColors.white,
                                    fullWidth: true,
                                    isLoading: provider.isApproving || (provider.isGeneratingOtp && _isProcessing),
                                    isDisabled: provider.isRejecting || provider.isApproving || _isProcessing,
                                  ),
                                ),
                              ],
                            ),
                          ] else if (isAssignedToOtherAgent) ...[
                            // Show Hijack button if assigned to another agent
                            MyButton(
                              buttonText: 'Hijack?',
                              onTap: _onHijackSubmission,
                              backgroundColor: AppColors.brandGreen,
                              foregroundColor: AppColors.white,
                              fullWidth: true,
                              isLoading: provider.isHijacking || _isProcessing,
                              isDisabled: provider.isHijacking || _isProcessing,
                            ),
                          ],
                        ] else ...[
                          // For other statuses (approved, rejected), show disabled state
                          MyButton(
                            buttonText: 'Submission ${currentSubmission.status}',
                            onTap: () {},
                            backgroundColor: AppColors.buttonGray,
                            foregroundColor: AppColors.greyText,
                            fullWidth: true,
                            isDisabled: true,
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),

              SizedBox(height: 24)
            ],
          ),
        );
      },
    );
  }
}

