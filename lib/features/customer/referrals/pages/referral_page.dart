import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:recycler_app_mobile/features/customer/referrals/presentation/providers/referrals_provider.dart';

import '../../../../core/components/my_button.dart';
import '../../../../core/components/my_text_field.dart';
import '../../../../core/theme/app_colors.dart';

/// Static Referral Page
///
/// Presents referral details using existing components, brand green background,
/// and the provided wireframe image for texture.
class ReferralPage extends StatefulWidget {
  const ReferralPage({super.key});

  @override
  State<ReferralPage> createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage> {
  final TextEditingController referralController = TextEditingController();
  final GlobalKey _inviteButtonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Trigger load once after first build to avoid context sync issues
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReferralsProvider>().loadIfNeeded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final referralsProvider = context.watch<ReferralsProvider>();
    final String code = referralsProvider.referralCode ?? '';
    final String link = referralsProvider.referralLink ?? '';

    if (code.isNotEmpty && referralController.text != code) {
      referralController.text = code;
    }

    return Scaffold(
      backgroundColor: AppColors.brandGreen,
      body: Stack(
        children: [
          // Decorative wireframe background
          Positioned.fill(
            child: Opacity(
              opacity: 0.2,
              child: Image.asset(
                'assets/images/submissions/wireframe.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Content
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Close icon
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, top: 8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                      child: SvgPicture.asset(
                        'assets/images/referrals/close.svg',
                        width: 24,
                        height: 24,
                        colorFilter: const ColorFilter.mode(
                          AppColors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Main card
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                          decoration: BoxDecoration(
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
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Title
                              const Text(
                                'Share Referral Code',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.blackText,
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Illustration
                              Image.asset(
                                'assets/images/referrals/referral_image.png',
                                width: 120,
                                height: 120,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 16),
                              // Headline
                              const Text(
                                'Get 100 pt for each friend you invite, they get 100 pt too',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.black,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'You will receive the points once they register via your referral code or link',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.greyText,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Referral code field with copy action
                              Row(
                                children: [
                                  Expanded(
                                    child: MyTextField(
                                      controller: referralController,
                                      isDisabled: true,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () {
                                      final text =
                                          referralController.text.trim();
                                      if (text.isEmpty) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Referral code not available yet')),
                                        );
                                        return;
                                      }
                                      Clipboard.setData(
                                          ClipboardData(text: text));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content:
                                                Text('Referral code copied')),
                                      );
                                    },
                                    child: Image.asset(
                                      'assets/images/referrals/copy.png',
                                      width: 28,
                                      height: 28,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // Invite Friends button
                              MyButton(
                                key: _inviteButtonKey,
                                buttonText: 'Invite Friends',
                                fullWidth: true,
                                backgroundColor: AppColors.accent,
                                foregroundColor: AppColors.black,
                                isDisabled: code.isEmpty,
                                onTap: () {
                                  final String shareText =
                                      _buildInviteText(code: code, link: link);
                                  try {
                                    final BuildContext ctx =
                                        _inviteButtonKey.currentContext ??
                                            context;
                                    final RenderBox? box =
                                        ctx.findRenderObject() as RenderBox?;
                                    final RenderBox? overlayBox =
                                        Overlay.of(ctx)
                                            .context
                                            .findRenderObject() as RenderBox?;
                                    Rect origin;
                                    if (box != null && overlayBox != null) {
                                      origin = box.localToGlobal(Offset.zero,
                                              ancestor: overlayBox) &
                                          box.size;
                                    } else if (box != null) {
                                      origin = box.localToGlobal(Offset.zero) &
                                          box.size;
                                    } else {
                                      final size = MediaQuery.of(ctx).size;
                                      origin = Rect.fromLTWH(
                                          0, 0, size.width, size.height);
                                    }
                                    Share.share(shareText,
                                        sharePositionOrigin: origin);
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Unable to open share sheet: $e')),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // How Referral Works section
                        const Text(
                          'How Referral Works',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _HowItWorksItem(
                          number: 1,
                          title: 'Invite your friends',
                          text:
                              'Share your referral code to family or friends.',
                        ),
                        const SizedBox(height: 12),
                        _HowItWorksItem(
                          number: 2,
                          title: 'Fulfill the terms & conditions',
                          text:
                              'Remind your referrals to complete their registration using the referral code and verify their account via email.',
                        ),
                        const SizedBox(height: 12),
                        _HowItWorksItem(
                          number: 3,
                          title: 'Get rewards',
                          text: 'Earn points when they successfully register.',
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _buildInviteText({required String code, required String link}) {
    final String msg =
        'Hey! Use my referral code $code to sign up for Recycler Rewards.';
    if (link.isNotEmpty) {
      return '$msg\nJoin using this link: $link';
    }
    return msg;
  }
}

class _HowItWorksItem extends StatelessWidget {
  final int number;
  final String title;
  final String text;

  const _HowItWorksItem({
    required this.number,
    required this.title,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.brandGreen,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
