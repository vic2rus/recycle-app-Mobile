import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/utils/receipt_capture_helper.dart';
import 'package:recycler_app_mobile/features/customer/history/data/models/redemption_transaction.dart';
import 'package:recycler_app_mobile/features/customer/home/presentation/providers/dashboard_provider.dart';
import 'package:recycler_app_mobile/features/customer/history/presentation/providers/transactions_provider.dart';

/// Success page displayed after successful bank withdrawal/transfer.
/// Side effects: Triggers background refresh of dashboard and transactions.
class WithdrawSuccessPage extends StatefulWidget {
  final RedemptionTransaction summary;
  const WithdrawSuccessPage({super.key, required this.summary});

  @override
  State<WithdrawSuccessPage> createState() => _WithdrawSuccessPageState();
}

class _WithdrawSuccessPageState extends State<WithdrawSuccessPage> {
  // GlobalKey for capturing the receipt widget
  final GlobalKey _receiptKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Refresh dashboard and transactions in background so data is ready when user navigates back
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshDataInBackground();
    });
  }

  /// Triggers background refresh of points balance and transactions.
  void _refreshDataInBackground() {
    context.read<DashboardProvider>().silentRefreshDashboardData();
    context.read<TransactionsProvider>().refresh();
  }

  RedemptionTransaction get summary => widget.summary;

  String _formatAmount(num amt) => '₦${_formatWithCommas(amt.toInt())}';
  String _formatDate(DateTime dt) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final m = months[dt.month - 1];
    final d = dt.day;
    final y = dt.year;
    return '$d, $m $y';
  }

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
              SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: MyButton(
                  buttonText: 'Redeem Another',
                  fullWidth: true,
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.black,
                  onTap: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.customerHome,
                      (route) => false,
                      arguments: {
                        'initialIndex': 1, // Redeem tab
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: 24)
            ],
          ),
        ),
      ),
    );
  }

  static String _formatWithCommas(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idx = s.length - i;
      buffer.write(s[i]);
      if ((idx - 1) % 3 == 0 && i != s.length - 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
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
            'Transaction Details',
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
      boxShadow: const [
        BoxShadow(
          color: AppColors.shadowBlack04,
          blurRadius: 24,
          offset: Offset(0, 2),
          spreadRadius: 0,
        ),
      ],
    );
  }

  Widget _buildRedemptionCard(BuildContext context) {
    final TextPainter headerMeasure = TextPainter(
      text: TextSpan(
        text: 'Redemption Breakdddown',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final double notchCenterY = 30 + headerMeasure.height + 12;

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
            const Center(
              child: Text(
                'Redemption Breakdown',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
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
            const Text(
              'Withdrawal',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.fillLightGray,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLightGray),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/images/home/withdraw.svg',
                        width: 18,
                        height: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      summary.itemName,
                      style: const TextStyle(fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Amount', style: TextStyle(fontSize: 14, color: AppColors.black)),
                Text(
                  _formatAmount(summary.amount),
                  style: const TextStyle(fontSize: 14, color: AppColors.darkText, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Points', style: TextStyle(fontSize: 14, color: AppColors.black)),
                Text(
                  '${summary.points} pts',
                  style: const TextStyle(fontSize: 14, color: AppColors.brandGreen, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Date', style: TextStyle(fontSize: 14, color: AppColors.black)),
                Text(
                  _formatDate(summary.date),
                  style: const TextStyle(fontSize: 14, color: AppColors.darkText, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Bank Name', style: TextStyle(fontSize: 14, color: AppColors.black)),
                Flexible(
                  child: Text(
                    (summary.bankName ?? (summary.itemName.contains(' - ') ? summary.itemName.split(' - ').last : summary.itemName)),
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: AppColors.darkText, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            if ((summary.code ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Account Number',
                      style: TextStyle(fontSize: 14, color: AppColors.black)),
                  Flexible(
                    child: Text(
                      summary.code!,
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.darkText,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Account Name',
                    style: TextStyle(fontSize: 14, color: AppColors.black)),
                Flexible(
                  child: Text(
                    (summary.accountName ?? '-'),
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.darkText,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Status', style: TextStyle(fontSize: 14, color: AppColors.black)),
                Flexible(
                  child: Text(
                    "Processing",
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: AppColors.darkText, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            
            const Divider(color: AppColors.buttonGray, height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _circleIcon('assets/images/submissions/document-download.svg', onTap: () => _onDownloadTap(context)),
                const SizedBox(width: 24),
                _circleIcon('assets/images/submissions/export.svg', onTap: () => _onExportTap(context)),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _circleIcon(String asset, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowBlack04,
              blurRadius: 24,
              offset: Offset(0, 2),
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
      filename: 'withdrawal_receipt',
    );
  }

  /// Handle export action - shares receipt as image
  void _onExportTap(BuildContext context) {
    ReceiptCaptureHelper.captureAndShare(
      _receiptKey,
      context,
      filename: 'withdrawal_receipt',
      text: 'My Withdrawal Receipt',
    );
  }
}

class TicketClipper extends CustomClipper<Path> {
  final double cornerRadius;
  final double notchRadius;
  final double notchCenterY;

  const TicketClipper({this.cornerRadius = 16, this.notchRadius = 18, required this.notchCenterY});

  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    final double r = cornerRadius;
    final double n = notchRadius;
    final double y = notchCenterY.clamp(n + 1, h - n - 1);

    final Path path = Path();

    path.moveTo(r, 0);
    path.lineTo(w - r, 0);
    path.quadraticBezierTo(w, 0, w, r);

    path.lineTo(w, y - n);
    path.arcToPoint(Offset(w, y + n), radius: Radius.circular(n), clockwise: false);

    path.lineTo(w, h - r);
    path.quadraticBezierTo(w, h, w - r, h);

    path.lineTo(r, h);
    path.quadraticBezierTo(0, h, 0, h - r);

    path.lineTo(0, y + n);
    path.arcToPoint(Offset(0, y - n), radius: Radius.circular(n), clockwise: false);

    path.lineTo(0, r);
    path.quadraticBezierTo(0, 0, r, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(TicketClipper oldClipper) {
    return cornerRadius != oldClipper.cornerRadius || notchRadius != oldClipper.notchRadius || notchCenterY != oldClipper.notchCenterY;
  }
}

class DashedDivider extends StatelessWidget {
  final Color color;
  final double thickness;
  final double dashWidth;
  final double dashGap;

  const DashedDivider({super.key, this.color = Colors.blueGrey, this.thickness = 2, this.dashWidth = 8, this.dashGap = 6});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: thickness,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, thickness),
            painter: _DashedLinePainter(color: color, thickness: thickness, dashWidth: dashWidth, dashGap: dashGap),
          );
        },
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dashWidth;
  final double dashGap;

  _DashedLinePainter({required this.color, required this.thickness, required this.dashWidth, required this.dashGap});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    double x = 0;
    final double y = size.height / 2;
    while (x < size.width) {
      final double x2 = (x + dashWidth).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, y), Offset(x2, y), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) {
    return color != oldDelegate.color || thickness != oldDelegate.thickness || dashWidth != oldDelegate.dashWidth || dashGap != oldDelegate.dashGap;
  }
}