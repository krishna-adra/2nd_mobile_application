import 'package:flutter/material.dart';

import '../../../models/employer/invited_applicant.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';

const double _kTile = 48;

/// One professional the employer invited to apply: public id, latest role, an
/// "Invite sent" or "Applied" pill, how they were invited and when.
class InvitedApplicantCard extends StatelessWidget {
  const InvitedApplicantCard({
    super.key,
    required this.applicant,
    required this.onOpen,
  });

  final InvitedApplicant applicant;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final fromBestFit = applicant.isFromBestFit;
    return Semantics(
      button: true,
      label: 'View full profile of ${applicant.professionalId}',
      excludeSemantics: true,
      child: SurfaceCard(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: _kTile,
                  height: _kTile,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: AppRadius.controlRadius,
                  ),
                  child: const Icon(AppIcons.person, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        applicant.professionalId,
                        style: AppText.titleSmall.copyWith(height: 1.35),
                      ),
                      if (applicant.headline.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            applicant.headline,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.labelLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.subtle,
                              height: 1.3,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                applicant.hasApplied
                    ? const MetaPill(
                        label: 'Applied',
                        icon: AppIcons.check,
                        background: AppColors.successTint,
                        foreground: AppColors.success,
                      )
                    : const MetaPill(
                        label: 'Invite sent',
                        icon: AppIcons.mail,
                        background: AppColors.primaryTint,
                        foreground: AppColors.primaryDark,
                      ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                MetaPill(
                  label: fromBestFit
                      ? 'Invited from Best fit'
                      : 'Invited from pool page',
                  icon: fromBestFit
                      ? AppIcons.autoAwesome
                      : AppIcons.travelExplore,
                ),
                const Spacer(),
                if (applicant.invitedOn.isNotEmpty)
                  Text(
                    'Invited ${applicant.invitedOn}',
                    style: AppText.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
