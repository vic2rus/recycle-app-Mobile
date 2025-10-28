import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/features/customer/history/data/models/redemption_transaction.dart';
import 'package:recycler_app_mobile/features/customer/history/pages/submission_detail_page.dart';

class RedemptionDetailPage extends StatelessWidget {
  final RedemptionTransaction tx;
  const RedemptionDetailPage({super.key, required this.tx});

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
    final String purchaseTitle = RedemptionTransaction.purchaseTitleForType(tx.type);
    final TextPainter headerMeasure = TextPainter(
      text: TextSpan(
        text: purchaseTitle,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final double notchCenterY = 30 + headerMeasure.height + 8;

    final isSvg = tx.logoAsset.toLowerCase().endsWith('.svg');
    final logo = isSvg
        ? SvgPicture.asset(tx.logoAsset, width: 28, height: 28)
        : Image.asset(tx.logoAsset, width: 28, height: 28);

    final String title = StringFormatter.titleCase(tx.itemName);
    final String amountText = '₦${NumberFormatter.formatCurrency(tx.amount)}';
    final String pointsText = '-${NumberFormatter.formatWithCommas(tx.points)} pts';
    final String dateText = RedemptionTransaction.formatLongDate(tx.date);

    final String? codeLabel =
        RedemptionTransaction.codeLabelForType(tx.type) ??
        RedemptionTransaction.inferCodeLabelFromItem(tx.itemName);
    final String codeValue = tx.code?.isNotEmpty == true ? tx.code! : '-';

    return ClipPath(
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
                _kvRow('Account Number', tx.code!),
              ],
              if (_hasAccountName()) ...[
                const SizedBox(height: 12),
                _kvRow('Account Name', tx.accountName!),
              ],
            ],
            
            const SizedBox(height: 12),
            _kvRow('Status', StringFormatter.titleCase(tx.status ?? 'Unknown'), valueColor: _statusColor(tx.status)),
          ],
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

  // Helper methods for bank transfer detection and data extraction
  bool _isBankTransfer() {
    return tx.type?.toLowerCase() == 'transfer' || 
           tx.itemName.toLowerCase().contains('bank transfer');
  }

  String _getBankName() {
    if (tx.bankName?.isNotEmpty == true) {
      return tx.bankName!;
    }
    // Fallback: extract from itemName if it contains ' - '
    if (tx.itemName.contains(' - ')) {
      return tx.itemName.split(' - ').last;
    }
    return tx.itemName;
  }

  bool _hasAccountNumber() {
    return tx.code?.isNotEmpty == true;
  }

  bool _hasAccountName() {
    return tx.accountName?.isNotEmpty == true;
  }
}