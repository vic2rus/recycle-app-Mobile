import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:app_settings/app_settings.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:recycler_app_mobile/core/services/push_notifications_service.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _pushEnabled = true;
  bool _isTogglingPush = false;
  String? _appVersion;

  @override
  void initState() {
    super.initState();
    // Initialize push toggle from persisted state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = context.read<PushNotificationsService>();
      final enabled = service.isEnabled;
      if (mounted) {
        setState(() => _pushEnabled = enabled);
      }
    });
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _appVersion = '${info.version}+${info.buildNumber}';
    });
  }

  /// Shows a dialog informing the user that notification permission is permanently denied
  /// and guides them to device settings.
  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Notification Permission Required',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        content: Text(
          'To receive push notifications, you need to enable notification permissions in your device settings.\n\n'
          'Go to Settings > ${Platform.isIOS ? 'Notifications > Recycler App' : 'Apps > Recycler App > Permissions > Notifications'} and enable notifications.',
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.darkText,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.greyText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(ctx);
              navigator.pop();
              // Open app settings
              try {
                await AppSettings.openAppSettings(type: AppSettingsType.notification);
              } catch (_) {
                // Fallback: try opening general app settings
                try {
                  await AppSettings.openAppSettings();
                } catch (_) {
                  // Silently fail - user can manually open settings
                }
              }
            },
            child: const Text(
              'Open Settings',
              style: TextStyle(
                color: AppColors.brandGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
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
              _logoutItem(context),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Version ${_appVersion ?? '...'}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.greyText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final auth = context.watch<AuthProvider?>();
    final user = auth?.currentUser;
    final displayName = (user?.firstName?.trim().isNotEmpty ?? false)
        ? user!.firstName!
        : (user?.email ?? 'there');
    final greeting = 'Hi $displayName';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.screenBody,
          backgroundImage: (user?.avatarUrl != null && user!.avatarUrl!.isNotEmpty)
              ? CachedNetworkImageProvider(user.avatarUrl!)
              : null,
          child: (user?.avatarUrl == null || (user!.avatarUrl?.isEmpty ?? true))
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
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Switch.adaptive(
                value: _pushEnabled,
                activeThumbColor: AppColors.brandGreen,
                onChanged: _isTogglingPush
                    ? null
                    : (v) async {
                        final service = context.read<PushNotificationsService>();
                        
                        // If turning ON, check permission status first
                        if (v) {
                          setState(() {
                            _isTogglingPush = true;
                          });

                          final status = await service.requestPermissionWithStatusCheck();

                          if (!mounted) return;

                          if (status == PushPermissionStatus.permanentlyDenied) {
                            // Show dialog to guide user to settings
                            setState(() {
                              _isTogglingPush = false;
                            });
                            _showPermissionDeniedDialog();
                            return;
                          } else if (status == PushPermissionStatus.granted || 
                                     status == PushPermissionStatus.provisional) {
                            // Permission granted, update UI
                            final enabled = service.isEnabled;
                            setState(() {
                              _pushEnabled = enabled;
                              _isTogglingPush = false;
                            });
                          } else {
                            // Permission denied but not permanently
                            setState(() {
                              _pushEnabled = false;
                              _isTogglingPush = false;
                            });
                            // Show error message inline without using BuildContext after async
                            debugPrint('ProfilePage: Notification permission is required but was denied');
                          }
                        } else {
                          // Turning OFF
                          setState(() {
                            _pushEnabled = v;
                            _isTogglingPush = false;
                          });

                          await service.setEnabled(v);

                          if (!mounted) return;
                          final enabled = service.isEnabled;

                          if (mounted) {
                            setState(() {
                              _pushEnabled = enabled;
                              _isTogglingPush = false;
                            });
                          }
                        }
                      },
              ),
              const SizedBox(width: 8),
              if (_isTogglingPush)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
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
          // Navigate first to prevent transient rebuilds from crashing on null user
          navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
          await auth.logout();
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
