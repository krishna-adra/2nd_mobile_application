import 'package:flutter/material.dart';

import '../../../models/professional/scout_job.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/chips/meta_pill.dart';
import '../../common/nav/initials_avatar.dart';
import 'match_ring.dart';
import 'scout_job_badges.dart';

const double _kTargetSize = 44;
const double _kViewHeight = 44;
const double _kBadgeSize = 56;

/// A Job Scout result. Actions are optional: pass only the callbacks a page
/// supports and the rest are hidden (results page: save + feedback, saved
/// page: remove + feedback, past searches: view only).
class ScoutJobCard extends StatelessWidget {
  const ScoutJobCard({
    super.key,
    required this.job,
    required this.onView,
    this.onSave,
    this.onRemove,
    this.onThumbUp,
    this.onThumbDown,
    this.isSaving = false,
    this.isRatingBusy = false,
  });

  final ScoutJob job;
  final VoidCallback onView;
  final VoidCallback? onSave;
  final VoidCallback? onRemove;
  final VoidCallback? onThumbUp;
  final VoidCallback? onThumbDown;
  final bool isSaving;
  final bool isRatingBusy;

  @override
  Widget build(BuildContext context) {
    final percent = job.matchPercent;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScoutJobBadges(job: job),
          Row(
            children: [
              if (percent != null)
                MatchRing(percent: percent)
              else
                SizedBox(
                  width: _kBadgeSize,
                  child: ExcludeSemantics(
                    child: InitialsAvatar(
                      initials: _initials(job.title),
                      size: _kBadgeSize,
                    ),
                  ),
                ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: AppText.titleSmall.copyWith(height: 1.35),
                    ),
                    if (job.subtitle.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs / 2),
                      Text(
                        job.subtitle,
                        style: AppText.labelLarge.copyWith(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (job.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              job.description,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppText.labelLarge.copyWith(
                fontWeight: FontWeight.w400,
                color: AppColors.subtle,
                height: 1.55,
              ),
            ),
          ],
          if (job.employmentType.isNotEmpty || job.workMode.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (job.employmentType.isNotEmpty)
                  MetaPill(label: job.employmentType, icon: AppIcons.schedule),
                if (job.workMode.isNotEmpty)
                  MetaPill(label: job.workMode, icon: AppIcons.location),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _Actions(job: job, state: this),
        ],
      ),
    );
  }

  static String _initials(String title) {
    final words = title
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '2C';
    return words.take(2).map((w) => w[0]).join().toUpperCase();
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.job, required this.state});

  final ScoutJob job;
  final ScoutJobCard state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Material(
            color: AppColors.primaryTint,
            borderRadius: AppRadius.buttonRadius,
            child: InkWell(
              borderRadius: AppRadius.buttonRadius,
              onTap: state.onView,
              child: SizedBox(
                height: _kViewHeight,
                child: Center(
                  child: Text(
                    'View job',
                    style: AppText.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (state.onThumbUp != null)
          _RoundAction(
            icon: AppIcons.thumbUp,
            label: 'Good match',
            active: job.thumb == thumbUpValue,
            busy: state.isRatingBusy,
            onTap: state.onThumbUp,
          ),
        if (state.onThumbDown != null)
          _RoundAction(
            icon: AppIcons.thumbDown,
            label: 'Not a good match',
            active: job.thumb == thumbDownValue,
            busy: false,
            onTap: state.onThumbDown,
          ),
        if (state.onRemove != null)
          _RoundAction(
            icon: AppIcons.delete,
            label: 'Remove from saved jobs',
            active: false,
            busy: state.isSaving,
            onTap: state.onRemove,
          ),
        if (state.onSave != null)
          _RoundAction(
            icon: job.isSaved ? AppIcons.bookmark : AppIcons.bookmarkOutline,
            label: job.isSaved ? 'Saved' : 'Save job',
            active: job.isSaved,
            busy: state.isSaving,
            onTap: job.isSaved ? null : state.onSave,
          ),
      ],
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.label,
    required this.active,
    required this.busy,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Semantics(
        button: true,
        label: label,
        child: Tooltip(
          message: label,
          child: Material(
            color: active ? AppColors.primaryTint : AppColors.bg,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: busy ? null : onTap,
              child: SizedBox(
                width: _kTargetSize,
                height: _kTargetSize,
                child: busy
                    ? const Padding(
                        padding: EdgeInsets.all(AppSpacing.sm),
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : Icon(
                        icon,
                        size: 22,
                        color: active ? AppColors.primary : AppColors.ink,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
