import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/receipt_capture_helper.dart';
import '../../dashboard/data/models/agent_submission_model.dart';
import '../../dashboard/pages/agent_home_page.dart';
import '../presentation/providers/review_provider.dart';

/// Agent review success page with ticket-style card and Mark as Completed button.
class AgentReviewSuccessPage extends StatefulWidget {
  final AgentSubmissionModel submission;

  const AgentReviewSuccessPage({super.key, required this.submission});

  @override
  State<AgentReviewSuccessPage> createState() => _AgentReviewSuccessPageState();
}

class _AgentReviewSuccessPageState extends State<AgentReviewSuccessPage> {
  /// Stable key for capturing the receipt widget as an image.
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
                  child: _buildDropoffCard(context),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: MyButton(
                  buttonText: 'Mark as Completed',
                  onTap: () {
                    // Clear search state in ReviewProvider
                    context.read<ReviewProvider>().reset();
                    
                    // Determine which history tab to show based on submission type
                    // 0 = Pickups, 1 = Drop-offs
                    final historyTabIndex = widget.submission.type.toLowerCase() == 'pickup' ? 0 : 1;
                    
                    // Navigate to History tab (index 2) with the correct history sub-tab
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AgentHomePage(
                          initialIndex: 2,
                          historyTabIndex: historyTabIndex,
                        ),
                      ),
                      (route) => false,
                    );
                  },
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

  /// Build header with success message.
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
            'Reward Successful 🎉',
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

  /// Build drop-off details card with ticket clipper.
  Widget _buildDropoffCard(BuildContext context) {
    // Measure header text height to align the cutout notch with the dashed divider.
    final TextPainter headerMeasure = TextPainter(
      text: const TextSpan(
        text: 'Drop-off Details',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    // Card padding (top) + header height + spacing above dashed divider
    final double notchCenterY = 30 + headerMeasure.height + 8;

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
                  'Drop-off Details',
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
              
              // Drop-off Center
              const Text(
                'Drop-off Center',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.black,
                ),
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
                child: Text(
                  widget.submission.location?.name ?? 'Collection Center',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 16),
              
              // Name
              _kvRow('Name', widget.submission.customer.fullName),
              const SizedBox(height: 12),

              // Drop-off ID
              _kvRow('Drop-off ID', '#${widget.submission.dropoffId}'),
              const SizedBox(height: 12),

              // Points
              _kvRow(
                'Points',
                '${NumberFormatter.formatWithCommas(widget.submission.displayPoints)} pts',
                valueColor: AppColors.brandGreen,
                boldValue: true,
              ),
              const SizedBox(height: 12),

              // Date
              _kvRow('Date', _formatDate(widget.submission.createdAt)),
              const SizedBox(height: 12),
              
              // Status
              _kvRow(
                'Status',
                'Completed',
                valueColor: AppColors.brandGreen,
                boldValue: true,
              ),
              
              // Items list (if available)
              if (widget.submission.items != null && widget.submission.items!.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text(
                  'Items Reviewed',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 12),
                ...widget.submission.items!.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.fillLightGray,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderLightGray),
                    ),
                    child: Row(
                      children: [
                        // Material name
                        Expanded(
                          child: Text(
                            item.material.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black,
                            ),
                          ),
                        ),
                        // Quantity
                        Text(
                          '${item.quantity}x',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.greyText,
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Points
                        Text(
                          '${NumberFormatter.formatWithCommas(item.pointsPerUnit * item.quantity)} pt',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brandGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
              
              const SizedBox(height: 16),
              
              const Divider(color: AppColors.buttonGray, height: 16),
              
              // Download and Share icons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _circleIcon(
                    'assets/images/submissions/document-download.svg',
                    onTap: () => _onDownloadTap(context),
                  ),
                  const SizedBox(width: 24),
                  _circleIcon(
                    'assets/images/submissions/export.svg',
                    onTap: () => _onExportTap(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build key-value row.
  Widget _kvRow(String key, String value, {Color? valueColor, bool boldValue = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          key,
          style: const TextStyle(fontSize: 14, color: AppColors.black),
        ),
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
      filename: 'agent_review_receipt',
    );
  }

  /// Handle export action - share receipt as image.
  void _onExportTap(BuildContext context) {
    ReceiptCaptureHelper.captureAndShare(
      _receiptKey,
      context,
      filename: 'agent_review_receipt',
      text: 'Submission Receipt',
    );
  }

  /// Format date for display.
  String _formatDate(DateTime date) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final m = months[date.month - 1];
    final d = date.day;
    final y = date.year;
    return '$d $m $y';
  }
}

/// Custom clipper for ticket-style card with notches on sides.
class TicketClipper extends CustomClipper<Path> {
  final double cornerRadius;
  final double notchRadius;
  final double notchCenterY;

  const TicketClipper({
    this.cornerRadius = 16,
    this.notchRadius = 18,
    required this.notchCenterY,
  });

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
    return cornerRadius != oldClipper.cornerRadius ||
        notchRadius != oldClipper.notchRadius ||
        notchCenterY != oldClipper.notchCenterY;
  }
}

/// Custom dashed divider widget.
class DashedDivider extends StatelessWidget {
  final Color color;
  final double thickness;
  final double dashWidth;
  final double dashGap;

  const DashedDivider({
    super.key,
    this.color = Colors.blueGrey,
    this.thickness = 2,
    this.dashWidth = 8,
    this.dashGap = 6,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: thickness,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return CustomPaint(
            size: Size(constraints.maxWidth, thickness),
            painter: _DashedLinePainter(
              color: color,
              thickness: thickness,
              dashWidth: dashWidth,
              dashGap: dashGap,
            ),
          );
        },
      ),
    );
  }
}

/// Custom painter for dashed line.
class _DashedLinePainter extends CustomPainter {
  final Color color;
  final double thickness;
  final double dashWidth;
  final double dashGap;

  _DashedLinePainter({
    required this.color,
    required this.thickness,
    required this.dashWidth,
    required this.dashGap,
  });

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
    return color != oldDelegate.color ||
        thickness != oldDelegate.thickness ||
        dashWidth != oldDelegate.dashWidth ||
        dashGap != oldDelegate.dashGap;
  }
}

