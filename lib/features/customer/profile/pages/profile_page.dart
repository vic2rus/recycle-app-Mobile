import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _pushEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Divider(
                  color: AppColors.borderLightGray,
                ),
              ),
              // Settings items
              _settingsItem(
                context,
                label: 'Bank Accounts',
                leadingAsset: 'assets/images/settings/bank_accounts.svg',
                onTap: () {
                  AppRoutes.navigateToBankAccounts(context);
                },
              ),
              const SizedBox(height: 12),
              _settingsItem(
                context,
                label: 'Referrals',
                leadingAsset: 'assets/images/settings/referrals.svg',
                onTap: () {
                  AppRoutes.navigateToReferralsList(context);
                },
              ),
              const SizedBox(height: 12),
              _settingsItem(
                context,
                label: 'Achievement',
                leadingAsset: 'assets/images/settings/achievement.svg',
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _settingsItem(
                context,
                label: 'Security',
                leadingAsset: 'assets/images/settings/security.svg',
                onTap: () {
                  AppRoutes.navigateToChangePassword(context);
                },
              ),
              const SizedBox(height: 12),
              _settingsItem(
                context,
                label: 'FAQs',
                leadingAsset: 'assets/images/settings/faq.svg',
                onTap: () {},
              ),
              const SizedBox(height: 12),
              _pushTile(context),
              const SizedBox(height: 12),

              const SizedBox(height: 20),
              _logoutItem(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    final greeting = 'Hi ${user.firstName!}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.screenBody,
          backgroundImage: user.avatarUrl != null
              ? CachedNetworkImageProvider(user.avatarUrl!)
              : null,
          child: user.avatarUrl == null
              ? const Icon(
                  Icons.person,
                  color: AppColors.black,
                  size: 24,
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Have a nice day!',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.greyText,
                ),
              ),
            ],
          ),
        ),
        _editIcon(context),
      ],
    );
  }

  Widget _editIcon(BuildContext context) {
    return InkWell(
      onTap: () => AppRoutes.navigateToProfileEdit(context),
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SvgPicture.asset(
          'assets/images/settings/edit.svg',
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(AppColors.black, BlendMode.srcIn),
        ),
      ),
    );
  }

  Widget _settingsItem(
    BuildContext context, {
    required String label,
    required String leadingAsset,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.screenBody,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SvgPicture.asset(
              leadingAsset,
              width: 24,
              height: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.darkText,
                ),
              ),
            ),
            SvgPicture.asset(
              'assets/images/settings/arrow_right.svg',
              width: 24,
              height: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _pushTile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.screenBody,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            'assets/images/settings/push_notification.svg',
            width: 24,
            height: 24,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Push Notification',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.darkText,
              ),
            ),
          ),
          Switch.adaptive(
            value: _pushEnabled,
            activeThumbColor: AppColors.brandGreen,
            onChanged: (v) => setState(() => _pushEnabled = v),
          ),
        ],
      ),
    );
  }

  Widget _logoutItem(BuildContext context) {
    return InkWell(
      onTap: () async {
        final auth = context.read<AuthProvider>();
        final navigator = Navigator.of(context);
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Log out'),
            content: const Text('Are you sure you want to log out?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Log out'),
              ),
            ],
          ),
        );

        if (confirm == true) {
          await auth.logout();
          navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/images/settings/logout.svg',
              width: 24,
              height: 24,
              colorFilter:
                  const ColorFilter.mode(Color(0xFFEB5757), BlendMode.srcIn),
            ),
            const SizedBox(width: 12),
            const Text(
              'Log out',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFFEB5757),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
