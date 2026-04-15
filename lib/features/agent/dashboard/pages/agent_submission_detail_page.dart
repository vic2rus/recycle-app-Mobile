import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/material_asset_utils.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/receipt_capture_helper.dart';
import 'package:recycler_app_mobile/core/utils/submission_status_utils.dart';
import 'package:recycler_app_mobile/core/widgets/ticket_card.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import '../data/models/agent_submission_model.dart';

/// Agent submission detail page showing customer info, location, and all items.
class AgentSubmissionDetailPage extends StatefulWidget {
  final AgentSubmissionModel submission;
  const AgentSubmissionDetailPage({super.key, required this.submission});

  @override
  State<AgentSubmissionDetailPage> createState() => _AgentSubmissionDetailPageState();
}

class _AgentSubmissionDetailPageState extends State<AgentSubmissionDetailPage> {
  final GlobalKey _receiptKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandGreen,
      body: Container(
        decoration: const BoxDecoration(
          color: AppColors.brandGreen,
          image: DecorationImage(
            image: AssetImage('assets/images/submissions/wireframe.png'),
            fit: BoxFit.cover,
            opacity: 0.4,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 24),
              _buildHeader(),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    children: [
                      _buildDetailsCard(context),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: MyButton(
                  buttonText: 'Back to history',
                  onTap: () => Navigator.pop(context),
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.black,
                  fullWidth: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build page header with title.
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.brandGreen,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF9CF3FF).withValues(alpha: 0.5)),
        ),
        child: const Center(
          child: Text(
            'Submission Details',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ),
      ),
    );
  }

  /// Build card decoration with shadow.
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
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
    );
  }

  /// Build main details card with customer info, location, and items.
  Widget _buildDetailsCard(BuildContext context) {
    final TextPainter headerMeasure = TextPainter(
      text: const TextSpan(
        text: 'Submission Information',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final double notchCenterY = 30 + headerMeasure.height + 12;

    final s = widget.submission;

    return RepaintBoundary(
      key: _receiptKey,
      child: ClipPath(
        clipper: TicketClipper(
          cornerRadius: 16,
          notchRadius: 20,
          notchCenterY: notchCenterY,
        ),
        child: Container(
          decoration: _cardDecoration(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  widget.submission.type == 'pickup' ? 'Pickup Information' : 'Drop-off Information',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.black),
                ),
              ),
              const SizedBox(height: 18),
              const DashedDivider(
                color: Color(0xFF124E9D),
                thickness: 2,
                dashWidth: 8,
                dashGap: 12,
              ),
              const SizedBox(height: 28),
              
              // Customer information
              _kvRow('Customer', s.customer.fullName),
              const SizedBox(height: 12),
              
              // Location information - Agent Center and Customer Location for pickups
              _kvRow('Agent Center', s.location?.name ?? 'Location not available'),
              const SizedBox(height: 12),
              
              // Show customer pickup location if type is pickup
              if (s.type == 'pickup' && s.pickupLocation != null) ...[
                _kvRow('Customer Location', s.pickupLocation!.address),
                const SizedBox(height: 12),
                if (s.pickupLocation!.notes != null && s.pickupLocation!.notes!.isNotEmpty) ...[
                  _kvRow('Pickup Notes', s.pickupLocation!.notes!),
                  const SizedBox(height: 12),
                ],
              ],
              
              _kvRow('Submission ID', s.dropoffId),
              const SizedBox(height: 12),
              _kvRow('Date', SubmissionStatusUtils.formatDate(s.createdAt)),
              const SizedBox(height: 12),
              _kvRow(
                'Status',
                SubmissionStatusUtils.formatStatus(s.status),
                valueColor: SubmissionStatusUtils.statusColor(s.status),
                boldValue: true,
              ),
              const SizedBox(height: 16),
              
              // Items section
              const Divider(color: AppColors.buttonGray, height: 16),
              const SizedBox(height: 16),
              const Text('Items',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black)),
              const SizedBox(height: 12),
              
              if (s.items != null && s.items!.isNotEmpty)
                ...s.items!.map((item) => _buildItemCard(item))
              else
                _infoBox('No items available'),
              
              const SizedBox(height: 16),
              const Divider(color: AppColors.buttonGray, height: 16),
              const SizedBox(height: 16),
              
              // Total points
              _kvRow(
                'Total Points',
                '${NumberFormatter.formatWithCommas(s.displayPoints)} pts',
                valueColor: AppColors.brandGreen,
                boldValue: true,
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.buttonGray, height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _circleIcon('assets/images/submissions/document-download.svg',
                      onTap: () => _onDownloadTap(context)),
                  const SizedBox(width: 24),
                  _circleIcon('assets/images/submissions/export.svg',
                      onTap: () => _onExportTap(context)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build individual item card showing material, quantity, and points.
  Widget _buildItemCard(SubmissionItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.fillLightGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLightGray),
      ),
      child: Row(
        children: [
          // Item image or placeholder
          if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.imageUrl!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildMaterialImage(item.material.name);
                },
              ),
            )
          else
            _buildMaterialImage(item.material.name),
          const SizedBox(width: 12),
          
          // Item details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.material.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Qty: ${NumberFormatter.formatWithCommas(item.quantity)} unit(s)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.greyText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${NumberFormatter.formatWithCommas(item.pointsPerUnit)} pts/unit',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.greyText,
                  ),
                ),
              ],
            ),
          ),
          
          // Points earned
          Text(
            '${NumberFormatter.formatWithCommas(item.computedPoints)} pts',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.brandGreen,
            ),
          ),
        ],
      ),
    );
  }

  /// Build material image based on material name.
  Widget _buildMaterialImage(String materialName) {
    final assetPath = MaterialAssetUtils.assetFor(materialName);
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.greyText.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SvgPicture.asset(
          assetPath,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  /// Build info box for displaying text.
  Widget _infoBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.fillLightGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLightGray),
      ),
      child: Text(text, style: const TextStyle(fontSize: 16)),
    );
  }

  /// Build key-value row for displaying information.
  Widget _kvRow(String key, String value, {Color? valueColor, bool boldValue = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            key,
            style: const TextStyle(fontSize: 14, color: AppColors.black),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: valueColor ?? AppColors.darkText,
              fontWeight: boldValue ? FontWeight.w700 : FontWeight.w500,
            ),
            textAlign: TextAlign.right,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Create circular icon button with shadow.
  Widget _circleIcon(String asset, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowBlack04,
              blurRadius: 24,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: SvgPicture.asset(asset, width: 24, height: 24),
        ),
      ),
    );
  }

  /// Handle download action - save receipt to gallery.
  void _onDownloadTap(BuildContext context) {
    ReceiptCaptureHelper.captureAndSave(
      _receiptKey,
      context,
      filename: 'agent_submission_detail_receipt',
    );
  }

  /// Handle export action - share receipt as image.
  void _onExportTap(BuildContext context) {
    ReceiptCaptureHelper.captureAndShare(
      _receiptKey,
      context,
      filename: 'agent_submission_detail_receipt',
      text: 'Submission Receipt',
    );
  }

}
