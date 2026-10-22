import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kBigRadius = 22;
const double _kBigMinHeight = 300;
const double _kSmallMinHeight = 144;

/// Tall blue "Jobs" tile of the Home bento.
class JobsTile extends StatelessWidget {
  const JobsTile({super.key, required this.openRoles, required this.onTap});

  final int openRoles;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final body = AppText.bodyMedium.copyWith(
      fontSize: 12,
      height: 1.45,
      color: AppColors.white,
    );
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(_kBigRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _kBigMinHeight),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.onActionSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const ExcludeSemantics(
                    child: Icon(
                      AppIcons.rocketLaunch,
                      size: 26,
                      color: AppColors.white,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jobs',
                      style: AppText.titleLarge.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '2C Atlas',
                      style: body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Find your dream role. Your 2nd career starts here.',
                      style: body,
                    ),
                    if (openRoles > 0) ...[
                      const SizedBox(height: 14),
                      Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '$openRoles open roles',
                          style: AppText.bodySmall.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact white tile (Learning, Community) of the Home bento.
class SmallTile extends StatelessWidget {
  const SmallTile({
    super.key,
    required this.icon,
    required this.title,
    required this.caption,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String caption;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardRadius,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: AppRadius.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _kSmallMinHeight),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ExcludeSemantics(
                      child: Icon(icon, size: 22, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.titleSmall.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        caption,
                        style: AppText.bodySmall.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.action,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        body,
                        style: AppText.bodyMedium.copyWith(
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
