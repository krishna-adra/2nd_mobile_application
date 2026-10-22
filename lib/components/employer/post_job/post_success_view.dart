import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';
import '../../professional/jobs/job_action_button.dart';
import 'post_share_card.dart';

const double _kBadgeSize = 104;

/// The "Your job is live" page (board App-Emp-PostSuccess): confirmation, the
/// share link when the backend sent one, and where to go next.
class PostSuccessView extends StatelessWidget {
  const PostSuccessView({
    super.key,
    required this.title,
    required this.isUpdate,
    required this.hasNotifications,
    required this.onViewApplicants,
    required this.onPostAnother,
    required this.onHome,
    this.shareLink = '',
  });

  final String title;
  final bool isUpdate;
  final bool hasNotifications;
  final String shareLink;
  final VoidCallback onViewApplicants;
  final VoidCallback onPostAnother;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              90,
              AppSpacing.gutter,
              AppSpacing.md,
            ),
            children: [
              Center(
                child: Container(
                  width: _kBadgeSize,
                  height: _kBadgeSize,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.check,
                    size: 56,
                    color: AppColors.white,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  isUpdate ? 'Your job is updated' : 'Your job is live',
                  textAlign: TextAlign.center,
                  style: AppText.hero.copyWith(fontSize: 26),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isUpdate
                    ? '$title has been updated.'
                    : '$title is now open for applications.',
                textAlign: TextAlign.center,
                style: AppText.bodyMedium.copyWith(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: AppSpacing.section),
              if (shareLink.isNotEmpty) ...[
                PostShareCard(link: shareLink),
                const SizedBox(height: 14),
              ],
              if (hasNotifications) const _NotificationNote(),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            AppSpacing.md,
            AppSpacing.gutter,
            MediaQuery.paddingOf(context).bottom + AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccentButton(
                label: 'View applicants',
                onPressed: onViewApplicants,
              ),
              const SizedBox(height: 10),
              JobActionButton(
                label: 'Post another job',
                style: JobActionStyle.outline,
                height: 60,
                onPressed: onPostAnother,
              ),
              TextButton(
                onPressed: onHome,
                child: Text(
                  'Back to home',
                  style: AppText.labelLarge.copyWith(
                    fontSize: 13,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotificationNote extends StatelessWidget {
  const _NotificationNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: AppRadius.cardRadius,
      ),
      child: Row(
        children: [
          const Icon(
            AppIcons.postNotifyActive,
            size: 22,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'We will email you for each new application. Change this any time from the job card.',
              style: AppText.bodySmall.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: AppColors.heading,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
