import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

/// The card at the top of the Applicants tab naming the job being viewed.
/// Tapping it opens the role picker.
class ApplicantsRoleCard extends StatelessWidget {
  const ApplicantsRoleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isLoading = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// Shows placeholder lines while the first jobs load.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Change job role, currently $title',
      excludeSemantics: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.controlRadius,
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: AppRadius.controlRadius,
          ),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md - 2,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: isLoading
                      ? const _RoleSkeleton()
                      : _RoleText(title: title, subtitle: subtitle),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Icon(
                  AppIcons.unfoldMore,
                  size: 22,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleText extends StatelessWidget {
  const _RoleText({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Role',
          style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.titleSmall.copyWith(fontWeight: FontWeight.w800),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(subtitle, style: AppText.bodySmall),
        ],
      ],
    );
  }
}

class _RoleSkeleton extends StatelessWidget {
  const _RoleSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      label: 'Loading role',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 40, height: 12),
          SizedBox(height: 8),
          SkeletonBox(width: 180, height: 16),
          SizedBox(height: 8),
          SkeletonBox(width: 130, height: 12),
        ],
      ),
    );
  }
}
