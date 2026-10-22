import 'package:flutter/material.dart';

import '../../../models/employer/best_fit_candidate.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import '../../professional/jobs/job_action_button.dart';
import 'best_fit_vote_button.dart';

const double _kRankSize = 28;
const double _kButtonHeight = 44;
const double _kGap = 10;
const double _kGreyedOpacity = 0.6;
const int _kAboutLimit = 250;

/// One AI-recommended professional: rank, public id, latest role and company,
/// a short About, the match buttons, and View full profile / Invite to apply.
class BestFitCard extends StatelessWidget {
  const BestFitCard({
    super.key,
    required this.candidate,
    required this.rank,
    required this.onStrongMatch,
    required this.onNotAMatch,
    required this.onViewProfile,
    required this.onInvite,
  });

  final BestFitCandidate candidate;
  final int rank;
  final VoidCallback onStrongMatch;
  final VoidCallback onNotAMatch;
  final VoidCallback onViewProfile;
  final VoidCallback onInvite;

  String get _about => candidate.about.length > _kAboutLimit
      ? '${candidate.about.substring(0, _kAboutLimit)}...'
      : candidate.about;

  @override
  Widget build(BuildContext context) {
    final job = candidate.latestExperience;
    final isGreyed = candidate.isGreyedOut;
    return Opacity(
      opacity: isGreyed ? _kGreyedOpacity : 1,
      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _RankBadge(rank: rank),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'USER ID ', style: AppText.eyebrow),
                        TextSpan(
                          text: candidate.professionalId,
                          style: AppText.eyebrow.copyWith(
                            color: AppColors.subtle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const MetaPill(
                  label: 'Best fit',
                  icon: AppIcons.autoAwesome,
                  background: AppColors.primaryTint,
                  foreground: AppColors.primaryDark,
                ),
              ],
            ),
            if (job != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                job.jobTitle,
                style: AppText.titleSmall.copyWith(fontWeight: FontWeight.w800),
              ),
              if (candidate.experienceLine.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    candidate.experienceLine,
                    style: AppText.bodyLarge.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.subtle,
                    ),
                  ),
                ),
            ],
            if (_about.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(_about, style: AppText.bodyMedium),
              ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: BestFitVoteButton(
                    isStrongMatch: true,
                    isActive: candidate.isStrongMatch,
                    onPressed: onStrongMatch,
                  ),
                ),
                const SizedBox(width: _kGap),
                Expanded(
                  child: BestFitVoteButton(
                    isStrongMatch: false,
                    isActive: isGreyed,
                    onPressed: isGreyed ? null : onNotAMatch,
                  ),
                ),
              ],
            ),
            const SizedBox(height: _kGap),
            Row(
              children: [
                Expanded(
                  child: JobActionButton(
                    label: 'View full profile',
                    style: JobActionStyle.outline,
                    height: _kButtonHeight,
                    horizontalPadding: AppSpacing.xs,
                    onPressed: onViewProfile,
                  ),
                ),
                const SizedBox(width: _kGap),
                Expanded(
                  child: _InviteButton(
                    isInvited: candidate.isInvited,
                    onInvite: onInvite,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Rank $rank',
      excludeSemantics: true,
      child: Container(
        width: _kRankSize,
        height: _kRankSize,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: Text(
          '$rank',
          style: AppText.labelLarge.copyWith(color: AppColors.white),
        ),
      ),
    );
  }
}

class _InviteButton extends StatelessWidget {
  const _InviteButton({required this.isInvited, required this.onInvite});

  final bool isInvited;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    return isInvited
        ? const JobActionButton(
            label: 'Invited',
            icon: AppIcons.check,
            style: JobActionStyle.tonal,
            height: _kButtonHeight,
            horizontalPadding: AppSpacing.xs,
            onPressed: null,
          )
        : AccentButton(
            label: 'Invite to apply',
            height: _kButtonHeight,
            onPressed: onInvite,
          );
  }
}
