import 'package:flutter/material.dart';

import '../../../models/common/json_read.dart';
import '../../../models/employer/post_job_listing.dart';
import '../../../public/app_icons.dart';
import '../../../store/employer/post_listings_store.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/dot_pill.dart';
import 'post_step_header.dart';

const double _kIconBox = 44;
const double _kRadioSize = 24;
const double _kDeleteSize = 44;
const double _kSegmentHeight = 6;

/// A saved draft or past job in a selectable list (boards
/// App-Emp-PostDraftList and App-Emp-PostTemplate). Drafts show the step they
/// stopped at and a delete button; past jobs show status, owner and applicants.
class PostListingCard extends StatelessWidget {
  const PostListingCard({
    super.key,
    required this.listing,
    required this.kind,
    required this.isSelected,
    required this.onTap,
    this.onDelete,
  });

  final PostJobListing listing;
  final ListingKind kind;
  final bool isSelected;
  final VoidCallback onTap;

  /// Drafts only.
  final VoidCallback? onDelete;

  bool get _isDraft => kind == ListingKind.drafts;

  String get _subtitle {
    final date = shortDate(listing.createdAt);
    return [
      if (date.isNotEmpty) '${_isDraft ? 'Saved' : 'Posted on'} $date',
      if (_isDraft && listing.city.isNotEmpty) listing.city,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: isSelected,
          label: '${listing.title}. $_subtitle',
          excludeSemantics: true,
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardRadius,
              boxShadow: AppShadows.card,
            ),
            child: Material(
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.cardRadius,
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.white,
                  width: 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _body(),
                ),
              ),
            ),
          ),
        ),
        if (onDelete != null)
          Positioned(
            right: 46,
            top: 8,
            child: IconButton(
              tooltip: 'Delete draft ${listing.title}',
              onPressed: onDelete,
              constraints: const BoxConstraints.tightFor(
                width: _kDeleteSize,
                height: _kDeleteSize,
              ),
              icon: const Icon(
                AppIcons.delete,
                size: 20,
                color: AppColors.error,
              ),
            ),
          ),
      ],
    );
  }

  Widget _body() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: _kIconBox,
              height: _kIconBox,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                _isDraft ? AppIcons.postDraft : AppIcons.jobs,
                size: 22,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: _isDraft ? 36 : 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      style: AppText.titleSmall.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.heading,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subtitle,
                      style: AppText.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.subtle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              width: _kRadioSize,
              height: _kRadioSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.borderStrong,
                  width: isSelected ? 7 : 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_isDraft)
          _DraftProgress(step: listing.resumeStep)
        else
          _TemplateMeta(listing: listing),
      ],
    );
  }
}

class _DraftProgress extends StatelessWidget {
  const _DraftProgress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              for (var i = 1; i <= kPostTotalSteps; i++) ...[
                if (i > 1) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: _kSegmentHeight,
                    decoration: BoxDecoration(
                      color: i <= step ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(_kSegmentHeight / 2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Step $step of $kPostTotalSteps',
          style: AppText.bodySmall.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.heading,
          ),
        ),
      ],
    );
  }
}

class _TemplateMeta extends StatelessWidget {
  const _TemplateMeta({required this.listing});

  final PostJobListing listing;

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground) = switch (listing.status) {
      'opened' => ('Open', AppColors.successTint, AppColors.success),
      'paused' => ('Paused', AppColors.warningTint, AppColors.warning),
      'closed' => ('Closed', AppColors.surface, AppColors.muted),
      _ => ('', AppColors.surface, AppColors.muted),
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (label.isNotEmpty)
          DotPill(label: label, background: background, foreground: foreground),
        if (listing.owner.isNotEmpty)
          _Meta(icon: AppIcons.postManager, text: listing.owner),
        if (listing.applied != null)
          _Meta(icon: AppIcons.description, text: '${listing.applied} applied'),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.subtle),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppText.bodySmall.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.subtle,
          ),
        ),
      ],
    );
  }
}
