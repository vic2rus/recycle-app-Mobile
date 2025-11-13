import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/utils/number_formatter.dart';
import 'package:recycler_app_mobile/core/utils/string_formatter.dart';
import 'package:recycler_app_mobile/core/utils/receipt_capture_helper.dart';
import 'package:recycler_app_mobile/features/customer/recycle/presentation/providers/locations_provider.dart';
import 'package:recycler_app_mobile/features/customer/home/data/models/recent_submission_model.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';

class SubmissionDetailPage extends StatefulWidget {
  final RecentSubmissionModel submission;
  const SubmissionDetailPage({super.key, required this.submission});

  @override
  State<SubmissionDetailPage> createState() => _SubmissionDetailPageState();
}

class _SubmissionDetailPageState extends State<SubmissionDetailPage> {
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
                      _buildDropoffCard(context),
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
            'Submission',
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

  Widget _buildDropoffCard(BuildContext context) {
    final TextPainter headerMeasure = TextPainter(
      text: const TextSpan(
        text: 'Drop-off Details',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final double notchCenterY = 30 + headerMeasure.height + 8;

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
            const Center(
              child: Text(
                'Drop-off Details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.black),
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
            const Text('Drop-off Center',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.fillLightGray,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderLightGray),
              ),
              child: Consumer<LocationsProvider>(
                builder: (context, provider, _) {
                  // If we don't have a location name and locations haven't been fetched, trigger a prefetch
                  final shouldFetch = (s.locationName == null || s.locationName!.isEmpty) && !provider.hasData && !provider.isLoading;
                  if (shouldFetch) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      provider.prefetchLocations();
                    });
                  }

                  // Try direct locationName from payload first
                  String? name = s.locationName;

                  // If missing, try resolve from provider list
                  if ((name == null || name.isEmpty) && provider.locations.isNotEmpty) {
                    try {
                      final match = provider.locations.firstWhere((l) => l.id == s.locationId);
                      name = match.name;
                    } catch (_) {}
                  }

                  // Fallback to Location #<id>
                  name ??= 'Location #${s.locationId}';

                  return Text(name, style: const TextStyle(fontSize: 16));
                },
              ),
            ),
            const SizedBox(height: 16),
            _kvRow('Drop-off ID', s.dropoffId),
            const SizedBox(height: 12),
            _kvRow(
              'Points',
              '${NumberFormatter.formatWithCommas(s.totalPointsEarned)} pts',
              valueColor: AppColors.brandGreen,
              boldValue: true,
            ),
            const SizedBox(height: 12),
            _kvRow('Date', _formatDate(s.createdAt)),
            const SizedBox(height: 12),
            _kvRow(
              'Status',
              StringFormatter.capitalizeFirstLetter(s.status),
              valueColor: _statusColor(s.status),
              boldValue: true,
            ),
            const SizedBox(height: 12),
            _kvRow('Material', s.items.isNotEmpty ? s.items.first.material.name : '-'),
            const SizedBox(height: 12),
            _kvRow(
              'Quantity', 
              s.items.isNotEmpty 
                ? '${NumberFormatter.formatWithCommas(s.items.first.quantity)} unit(s)'
                : '-'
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
      filename: 'submission_detail_receipt',
    );
  }

  /// Handle export action - shares receipt as image
  void _onExportTap(BuildContext context) {
    ReceiptCaptureHelper.captureAndShare(
      _receiptKey,
      context,
      filename: 'submission_detail_receipt',
      text: 'My Submission Receipt',
    );
  }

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
        return AppColors.darkText;
    }
  }

  String _formatDate(DateTime date) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final m = months[date.month - 1];
    final d = date.day;
    final y = date.year;
    return '$d, $m $y';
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