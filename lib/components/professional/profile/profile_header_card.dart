import 'package:flutter/material.dart';

import '../../../models/professional/professional_plan.dart';
import '../../../models/professional/profile_data.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../pricing/plan_status_chip.dart';
import 'profile_avatar.dart';
import 'profile_stats_row.dart';

const double _kBannerHeight = 96;
const double _kAvatarSize = 92;
const double _kAvatarOverlap = 46;
const double _kEditHeight = 40;
const double _kMarkWidth = 220;
const double _kMarkAlpha = 0.18;

/// Top card of the Me tab: blue banner, photo, name, headline, plan with an
/// Upgrade link, an "Edit profile" button and the profile/applied/saved counters.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.profile,
    required this.onChangePhoto,
    required this.onUpgrade,
    required this.onEditProfile,
    this.plan,
    this.appliedCount,
    this.savedCount,
  });

  final ProfileData profile;

  /// The account's plan and state; without it the profile's own plan name is
  /// shown as active.
  final ProfessionalPlan? plan;
  final VoidCallback onChangePhoto;
  final VoidCallback onUpgrade;
  final VoidCallback onEditProfile;
  final int? appliedCount;
  final int? savedCount;

  String get _headline {
    final title = profile.experience.isEmpty
        ? ''
        : profile.experience.first.jobTitle;
    return [title, profile.location].where((p) => p.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final current =
        plan ??
        ProfessionalPlan(
          name: profile.pricingCategory,
          state: profile.pricingCategory.isEmpty
              ? ProfessionalPlanState.none
              : ProfessionalPlanState.active,
        );
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Banner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: _kAvatarOverlap,
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minHeight: _kAvatarSize,
                    maxHeight: _kAvatarSize,
                    child: Transform.translate(
                      offset: const Offset(0, -_kAvatarOverlap),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ProfileAvatar(
                            profile: profile,
                            onChangePhoto: onChangePhoto,
                          ),
                          _EditButton(onPressed: onEditProfile),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  profile.fullName,
                  style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
                ),
                if (_headline.isNotEmpty)
                  Text(
                    _headline,
                    style: AppText.bodyMedium.copyWith(height: 1.4),
                  ),
                if (current.hasPlan) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Flexible(child: PlanStatusChip(plan: current)),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: onUpgrade,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Upgrade',
                            style: AppText.labelLarge.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.action,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          ProfileStatsRow(
            percent: profile.profilePercentage,
            applied: appliedCount,
            saved: savedCount,
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _kBannerHeight,
      child: ColoredBox(
        color: AppColors.primary,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              right: -30,
              top: -20,
              width: _kMarkWidth,
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: _kMarkAlpha,
                  child: Image.asset(
                    AppImages.brandMark,
                    color: AppColors.white,
                    colorBlendMode: BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditButton extends StatelessWidget {
  const _EditButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, _kEditHeight),
        foregroundColor: AppColors.ink,
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
      ),
      child: Text(
        'Edit profile',
        style: AppText.bodyLarge.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
