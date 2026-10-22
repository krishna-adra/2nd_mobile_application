import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/common/avatar_source.dart';
import '../../../models/employer/employer_avatar.dart';
import '../../../models/employer/employer_org_profile.dart';
import '../../../public/app_icons.dart';
import '../../../store/common/user_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../professional/home/cdn_image.dart';

const double _kLogoSize = 96;
const double _kLogoRadius = 21;
const double _kCameraSize = 44;
const double _kCameraOffset = -10;
const double _kBadgeHeight = 28;

/// The logo card at the top of the Me tab (board App-Emp-Profile): the logo or
/// the organisation's initials, a camera button to change it (owners and
/// admins only), the name and the plan badge.
class OrgLogoCard extends StatelessWidget {
  const OrgLogoCard({
    super.key,
    required this.profile,
    required this.canEditLogo,
    required this.onChangeLogo,
  });

  final EmployerOrgProfile profile;
  final bool canEditLogo;
  final VoidCallback onChangeLogo;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xxs),
            Stack(
              clipBehavior: Clip.none,
              children: [
                OrgLogoTile(profile: profile, size: _kLogoSize),
                if (canEditLogo)
                  Positioned(
                    right: _kCameraOffset,
                    bottom: _kCameraOffset,
                    child: Semantics(
                      button: true,
                      label: 'Update organisation logo',
                      excludeSemantics: true,
                      child: Material(
                        color: AppColors.primary,
                        shape: const CircleBorder(
                          side: BorderSide(color: AppColors.white, width: 3),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onChangeLogo,
                          child: const SizedBox(
                            width: _kCameraSize,
                            height: _kCameraSize,
                            child: Icon(
                              AppIcons.camera,
                              size: 20,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              header: true,
              child: Text(
                profile.companyName,
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(
                  fontSize: 18,
                  letterSpacing: 0,
                ),
              ),
            ),
            if (profile.planLabel.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _PlanBadge(label: profile.planLabel),
            ],
            const SizedBox(height: AppSpacing.xxs),
          ],
        ),
      ),
    );
  }
}

/// The organisation logo, or its initials on a blue tint when there is none.
class OrgLogoTile extends StatelessWidget {
  const OrgLogoTile({super.key, required this.profile, required this.size});

  final EmployerOrgProfile profile;
  final double size;

  /// Same source as the navbar and side menu (`employerAvatarPath`).
  String _path(BuildContext context) {
    final store = context.watch<UserStore?>();
    return store == null
        ? AvatarSource.resolve(profile.logo)
        : employerAvatarPath(store, profile);
  }

  @override
  Widget build(BuildContext context) {
    final radius = size * _kLogoRadius / _kLogoSize;
    final initials = Center(
      child: Text(
        profile.initials,
        style: AppText.hero.copyWith(
          fontSize: size * 0.36,
          letterSpacing: 0,
          color: AppColors.primaryDark,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: CdnImage(
        path: _path(context),
        width: size,
        height: size,
        fallback: initials,
      ),
    );
  }
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kBadgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.errorTint,
        borderRadius: BorderRadius.circular(_kBadgeHeight / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.workspace, size: 16, color: AppColors.actionDark),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.actionDark,
            ),
          ),
        ],
      ),
    );
  }
}
