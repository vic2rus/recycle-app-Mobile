import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycler_app_mobile/core/components/otp_input_field.dart';
import 'package:recycler_app_mobile/core/components/toast_service.dart';
import 'package:recycler_app_mobile/core/routes/app_routes.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import '../presentation/providers/review_provider.dart';

/// Agent review OTP verification page.
class AgentReviewOtpPage extends StatefulWidget {
  final int submissionId;

  const AgentReviewOtpPage({super.key, required this.submissionId});

  @override
  State<AgentReviewOtpPage> createState() => _AgentReviewOtpPageState();
}

class _AgentReviewOtpPageState extends State<AgentReviewOtpPage> {
  /// Handle OTP completion - automatically verify.
  Future<void> _onOtpCompleted(String otp) async {
    final provider = context.read<ReviewProvider>();
    final approvedSubmission = await provider.verifyOtpAndComplete(otp);

    if (!mounted) return;

    if (approvedSubmission != null) {
      // Navigate to success page
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.agentReviewSuccess,
        arguments: approvedSubmission,
      );
    } else {
      // Show error
      ToastService.showError(
        context,
        provider.errorMessage ?? 'Invalid OTP. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
            title: const Text(
              'Submissions',
              style: TextStyle(color: AppColors.black),
            ),
            centerTitle: true,
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              children: [
                // Title
                const Text(
                  'Enter OTP code',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 8),

                // Subtitle
                const Text(
                  'An OTP has been sent to the user',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.greyText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // OTP Input
                OtpInputField(
                  onCompleted: _onOtpCompleted,
                  isLoading: provider.isVerifyingOtp,
                ),
                const SizedBox(height: 32),

                // Loading indicator or verification status
                if (provider.isVerifyingOtp)
                  Column(
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(
                        'Verifying OTP...',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.greyText.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
