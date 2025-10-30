import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/core/utils/receipt_capture_helper.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/features/customer/history/data/models/redemption_transaction.dart';
import 'package:recycler_app_mobile/features/customer/history/pages/submission_detail_page.dart';

class RedemptionDetailPage extends StatefulWidget {
  final RedemptionTransaction tx;
  const RedemptionDetailPage({super.key, required this.tx});

  @override
  State<RedemptionDetailPage> createState() => _RedemptionDetailPageState();
}

class _RedemptionDetailPageState extends State<RedemptionDetailPage> {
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
              const SizedBox(height: 44),
              _buildHeader(),
              const SizedBox(height: 40),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    children: [
                      _buildRedemptionCard(context),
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
            'Redemption',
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

  Widget _buildRedemptionCard(BuildContext context) {
    final String purchaseTitle = RedemptionTransaction.purchaseTitleForType(widget.tx.type);
    final TextPainter headerMeasure = TextPainter(
      text: TextSpan(
        text: purchaseTitle,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final double notchCenterY = 30 + headerMeasure.height + 8;

    final isSvg = widget.tx.logoAsset.toLowerCase().endsWith('.svg');
    final logo = isSvg
        ? SvgPicture.asset(widget.tx.logoAsset, width: 28, height: 28)
        : Image.asset(widget.tx.logoAsset, width: 28, height: 28);

    final String title = StringFormatter.titleCase(widget.tx.itemName);
    final String amountText = '₦${NumberFormatter.formatCurrency(widget.tx.amount)}';
    final String pointsText = '-${NumberFormatter.formatWithCommas(widget.tx.points)} pts';
    final String dateText = RedemptionTransaction.formatLongDate(widget.tx.date);

    final String? codeLabel =
        RedemptionTransaction.codeLabelForType(widget.tx.type) ??
        RedemptionTransaction.inferCodeLabelFromItem(widget.tx.itemName);
    final String codeValue = widget.tx.code?.isNotEmpty == true ? widget.tx.code! : '-';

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
                purchaseTitle,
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

            const Text('Service', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.fillLightGray,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLightGray),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderLightGray),
                    ),
                    child: logo,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            if (codeLabel != null) _kvRow(codeLabel, codeValue),
            const SizedBox(height: 12),
            _kvRow('Amount', amountText, boldValue: true),
            const SizedBox(height: 12),
            _kvRow('Points', pointsText, valueColor: Colors.red, boldValue: true),
            const SizedBox(height: 12),
            _kvRow('Date', dateText),
            
            // Bank transfer specific details
            if (_isBankTransfer()) ...[
              const SizedBox(height: 12),
              _kvRow('Bank Name', _getBankName()),
              if (_hasAccountNumber()) ...[
                const SizedBox(height: 12),
                _kvRow('Account Number', widget.tx.code!),
              ],
              if (_hasAccountName()) ...[
                const SizedBox(height: 12),
                _kvRow('Account Name', widget.tx.accountName!),
              ],
            ],
            
            const SizedBox(height: 12),
            _kvRow('Status', StringFormatter.titleCase(widget.tx.status ?? 'Unknown'), valueColor: _statusColor(widget.tx.status)),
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

  Color _statusColor(String? status) {
    final s = status?.toLowerCase() ?? '';
    if (s.contains('success')) return Colors.green;
    if (s.contains('fail') || s.contains('error')) return Colors.red;
    return AppColors.greyText;
  }

  Widget _kvRow(String key, String value, {Color? valueColor, bool boldValue = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(key, style: const TextStyle(fontSize: 14, color: AppColors.black)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: valueColor ?? AppColors.darkText,
            fontWeight: boldValue ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Creates a circular icon button with shadow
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

  /// Handle download action - saves receipt to gallery
  void _onDownloadTap(BuildContext context) {
    ReceiptCaptureHelper.captureAndSave(
      _receiptKey,
      context,
      filename: 'redemption_detail_receipt',
    );
  }

  /// Handle export action - shares receipt as image
  void _onExportTap(BuildContext context) {
    ReceiptCaptureHelper.captureAndShare(
      _receiptKey,
      context,
      filename: 'redemption_detail_receipt',
      text: 'My Redemption Receipt',
    );
  }

  // Helper methods for bank transfer detection and data extraction
  bool _isBankTransfer() {
    return widget.tx.type?.toLowerCase() == 'transfer' || 
           widget.tx.itemName.toLowerCase().contains('bank transfer');
  }

  String _getBankName() {
    if (widget.tx.bankName?.isNotEmpty == true) {
      return widget.tx.bankName!;
    }
    // Fallback: extract from itemName if it contains ' - '
    if (widget.tx.itemName.contains(' - ')) {
      return widget.tx.itemName.split(' - ').last;
    }
    return widget.tx.itemName;
  }

  bool _hasAccountNumber() {
    return widget.tx.code?.isNotEmpty == true;
  }

  bool _hasAccountName() {
    return widget.tx.accountName?.isNotEmpty == true;
  }
}