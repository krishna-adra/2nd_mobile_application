import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kBarHeight = 44;
const double _kWordmarkHeight = 28;

/// Top of the Me tab: wordmark with a round settings button (opens the account
/// menu) and the "Profile" heading below.
class ProfileTopBar extends StatelessWidget {
  const ProfileTopBar({super.key, required this.onSettings});

  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gutter,
        AppSpacing.xs,
        AppSpacing.gutter,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: _kBarHeight,
            child: Row(
              children: [
                Image.asset(
                  AppImages.brandWordmark,
                  height: _kWordmarkHeight,
                  semanticLabel: '2nd Careers',
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Settings',
                  onPressed: onSettings,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.white,
                    side: const BorderSide(color: AppColors.border),
                    fixedSize: const Size(_kBarHeight, _kBarHeight),
                  ),
                  icon: const Icon(
                    AppIcons.settings,
                    size: 22,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              'Profile',
              style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
            ),
          ),
        ],
      ),
    );
  }
}
