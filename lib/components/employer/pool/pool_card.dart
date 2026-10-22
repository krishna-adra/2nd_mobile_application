import 'package:flutter/material.dart';

import '../../../models/employer/pool_professional.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import '../../professional/jobs/job_action_button.dart';
import 'pool_skill_chip.dart';

const double _kCardPadding = 18;
const double _kAvatarSize = 52;
const double _kAvatarRadius = 16;
const double _kShareSize = 40;
const double _kButtonHeight = 46;
const int _kVisibleSkills = 4;
const int _kAboutLines = 3;
const String _kAnonymous = 'Anonymous profile';

/// One professional in the talent pool (board App-Emp-Pool): latest role and
/// company, experience and location, work-style pills, a short about text,
/// skills, the anonymous id and the View profile / Invite to apply buttons.
class PoolCard extends StatelessWidget {
  const PoolCard({
    super.key,
    required this.professional,
    required this.onView,
    required this.onInvite,
    required this.onShare,
    this.inviteKey,
  });

  final PoolProfessional professional;
  final VoidCallback onView;
  final VoidCallback onInvite;
  final VoidCallback onShare;

  /// Key for the Invite to apply button, used by the guided tour.
  final Key? inviteKey;

  @override
  Widget build(BuildContext context) {
    final p = professional;
    final skills = p.skills
        .map((s) => s.name)
        .where((n) => n.isNotEmpty)
        .toList();
    final hidden = skills.length - _kVisibleSkills;
    return SurfaceCard(
      padding: const EdgeInsets.all(_kCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(professional: p, onShare: onShare),
          if (p.locationPreference.isNotEmpty ||
              p.relocateLabel.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (p.locationPreference.isNotEmpty)
                  MetaPill(label: p.locationPreference, icon: AppIcons.laptop),
                if (p.relocateLabel.isNotEmpty)
                  MetaPill(
                    label: p.relocateLabel,
                    icon: AppIcons.flightTakeoff,
                  ),
              ],
            ),
          ],
          if (p.about.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              p.about,
              maxLines: _kAboutLines,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodyMedium.copyWith(height: 1.55),
            ),
          ],
          if (skills.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final name in skills.take(_kVisibleSkills))
                  PoolSkillChip(label: name),
                if (hidden > 0)
                  PoolSkillChip(label: '+$hidden', tone: PoolSkillTone.more),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _IdRow(professional: p),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: JobActionButton(
                  label: 'View profile',
                  style: JobActionStyle.outline,
                  height: _kButtonHeight,
                  onPressed: onView,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: JobActionButton(
                  key: inviteKey,
                  label: 'Invite to apply',
                  height: _kButtonHeight,
                  onPressed: onInvite,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.professional, required this.onShare});

  final PoolProfessional professional;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final p = professional;
    final metaStyle = AppText.bodySmall.copyWith(fontWeight: FontWeight.w700);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: _kAvatarSize,
          height: _kAvatarSize,
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(_kAvatarRadius),
          ),
          child: const Icon(
            AppIcons.person,
            size: 28,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.headline,
                style: AppText.titleSmall.copyWith(height: 1.35),
              ),
              if (p.company.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xxs),
                  child: Text(
                    p.company,
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.subtle,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    if (p.experienceLabel.isNotEmpty)
                      _Meta(
                        icon: AppIcons.workHistory,
                        text: p.experienceLabel,
                        style: metaStyle,
                      ),
                    if (p.location.isNotEmpty)
                      _Meta(
                        icon: AppIcons.location,
                        text: p.location,
                        style: metaStyle,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(6, -4),
          child: IconButton(
            tooltip: 'Share profile ${p.professionalId}',
            onPressed: onShare,
            constraints: const BoxConstraints.tightFor(
              width: _kShareSize,
              height: _kShareSize,
            ),
            padding: EdgeInsets.zero,
            icon: const Icon(
              AppIcons.iosShare,
              size: 22,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, required this.style});

  final IconData icon;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 4),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}

class _IdRow extends StatelessWidget {
  const _IdRow({required this.professional});

  final PoolProfessional professional;

  @override
  Widget build(BuildContext context) {
    final score = professional.rankingLabel;
    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'ID ${professional.professionalId}',
            style: AppText.bodySmall.copyWith(height: 1.4),
          ),
          Text(
            score.isEmpty ? _kAnonymous : 'Ranking score $score',
            style: AppText.bodySmall.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
