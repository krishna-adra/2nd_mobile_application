import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'completion_ring.dart';
import 'home_button.dart';

/// Web threshold: below this the home suggestion is "complete your profile".
const int kProfileStrongPercent = 60;
const double _kCardPadding = 18;

/// Profile-completion card. Below 60% it asks the user to finish the profile;
/// from 60% it points to learning (web `professional_home_percentage_contents`).
class ProfileCompletionCard extends StatelessWidget {
  const ProfileCompletionCard({
    super.key,
    required this.percent,
    required this.onCompleteProfile,
    required this.onExploreLearning,
    this.onBuildResume,
  });

  final int percent;
  final VoidCallback onCompleteProfile;
  final VoidCallback onExploreLearning;

  /// "Build My Resume" (Navi) under 60%; falls back to [onCompleteProfile].
  final VoidCallback? onBuildResume;

  @override
  Widget build(BuildContext context) {
    final isStrong = percent >= kProfileStrongPercent;
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CompletionRing(
                percent: percent,
                color: isStrong ? AppColors.success : AppColors.action,
                trackColor: isStrong
                    ? AppColors.successTint
                    : AppColors.errorTint,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isStrong
                          ? 'Your profile is looking strong'
                          : 'Your profile is less than 60% complete',
                      style: AppText.titleSmall.copyWith(height: 1.35),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      isStrong ? 'Stay engaged through events and learning.' : 'Finish it to boost your visibility and get discovered by employers.',
                      style: AppText.bodyMedium.copyWith(
                        fontSize: 12,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isStrong) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              '2C Resume Builder helps you to finish your profile in a short chat and builds your resume',
              style: AppText.bodyMedium.copyWith(fontSize: 12, height: 1.55),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          HomeButton(
            label: isStrong ? 'Explore learning' : 'Build My Resume',
            onPressed: isStrong
                ? onExploreLearning
                : (onBuildResume ?? onCompleteProfile),
          ),
          if (!isStrong)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onCompleteProfile,
                child: const Text('Complete profile'),
              ),
            ),
        ],
      ),
    );
  }
}
