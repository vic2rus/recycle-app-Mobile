import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:recycler_app_mobile/core/theme/app_colors.dart';
import 'package:recycler_app_mobile/core/components/my_text_field.dart';
import 'package:recycler_app_mobile/core/components/my_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static const double _radius = 24.0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.brandGreen,
      body: SingleChildScrollView(
        child: SizedBox(
          // Use full viewport height so the positioned card can anchor flush to the screen bottom
          height: MediaQuery.of(context).size.height,
          width: double.infinity,
          child: Stack(
            children: [
              // Header with pattern (full height)
              _Header(cs: cs),
              // Main card-like sheet (positioned to overlap header)
              Positioned(
                top: 200, // Position card to overlap header (400 - 80 = 320)
                bottom: 0, // Extend card to the bottom of the viewport
                left: 0,
                right: 0,
                child: _buildLoginCard(context, cs),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// _buildLoginCard
  ///
  /// Intent:
  /// - Build the main login sheet that overlaps the header and extends to the bottom edge of the screen.
  ///
  /// Inputs:
  /// - context: BuildContext for theming and layout.
  /// - cs: ColorScheme to keep colors consistent with the app theme.
  ///
  /// Outputs:
  /// - Returns a Container widget styled as a card/sheet.
  ///
  /// Side effects:
  /// - None. Pure UI composition.
  Widget _buildLoginCard(BuildContext context, ColorScheme cs) {
     return Container(
       decoration: BoxDecoration(
        // Round only the top corners so the card is flush with the bottom edge
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(_radius),
          topRight: Radius.circular(_radius),
        ),
        color: AppColors.white,
      ),
       child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your login details below',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
            const SizedBox(height: 20),

            // Email field
            MyTextField(
              hintText: 'Enter email',
              prefixImage: 'assets/images/auth/email_icon.svg',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            // Password field (UI only, no logic)
            MyTextField(
              hintText: 'Enter password',
              prefixImage: 'assets/images/auth/lock_icon.svg',
              obscureText: true,
            ),
            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () {}, // UI only
                style: TextButton.styleFrom(
                  foregroundColor: cs.primary,
                  textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                child: const Text('Forgot Password?'),
              ),
            ),
            const SizedBox(height: 8),

            // Continue button (disabled look)
            SizedBox(
              width: double.infinity,
              child: MyButton(
                buttonText: 'Continue',
                onTap: () {},
                isDisabled: true,
                backgroundColor: AppColors.brandGreen, // enabled color if used later
                foregroundColor: AppColors.black,
              ),
            ),

            const SizedBox(height: 20),

            // Divider with "Or login with"
            Row(
              children: [
                const Expanded(
                  child: Divider(thickness: 1),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    'Or login with',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.grey600,
                        ),
                  ),
                ),
                const Expanded(
                  child: Divider(thickness: 1),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Social row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                _SocialIconButton(asset: 'assets/images/auth/google_icon.svg'),
                _SocialIconButton(asset: 'assets/images/auth/fb_icon.svg'),
                _SocialIconButton(asset: 'assets/images/auth/apple_icon.svg'),
              ],
            ),

            const SizedBox(height: 24),

            // Get Started link
            Center(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed: () {}, // UI only
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                    ),
                    child: const Text('Get Started'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.cs});
  final ColorScheme cs;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.primary,
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Pattern overlay
          SvgPicture.asset(
            'assets/images/general/wireframe.svg',
            fit: BoxFit.cover,
          ),
          // Position logo exactly 40px from the top, centered horizontally
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/images/general/white_logo.svg',
                  height: 70,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _SocialIconButton extends StatelessWidget {
  const _SocialIconButton({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 56,
      child: OutlinedButton(
        onPressed: () {}, // UI only
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.borderLightGray),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: AppColors.white,
        ),
        child: SvgPicture.asset(asset, width: 24, height: 24),
      ),
    );
  }
}
