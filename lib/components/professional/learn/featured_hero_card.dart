import 'package:flutter/material.dart';

import '../../../models/professional/learning_listing.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'price_text.dart';
import 'remote_image.dart';

const double _kHeroRadius = 24;
const double _kPanelRadius = 18;
const double _kCtaHeight = 40;
const double _kBadgeHeight = 26;
const double _kPanelAlpha = 0.9; // opaque enough to read without a live blur
const double _kPanelBorderAlpha = 0.6;

/// Full-bleed spotlight card: cover image with a frosted panel holding the
/// badge, title, schedule, price and the "Book a slot" action.
class FeaturedHeroCard extends StatelessWidget {
  const FeaturedHeroCard({
    super.key,
    required this.listing,
    required this.isIndian,
    required this.onTap,
  });

  final LearningListing listing;
  final bool isIndian;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: listing.title,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kHeroRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RemoteImage(
              path: listing.coverImage,
              fallback: AppImages.founderConnectEvent,
            ),
            Positioned(
              left: AppSpacing.sm,
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: _Panel(listing: listing, isIndian: isIndian),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.listing, required this.isIndian});

  final LearningListing listing;
  final bool isIndian;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: _kPanelAlpha),
        borderRadius: BorderRadius.circular(_kPanelRadius),
        border: Border.all(
          color: AppColors.white.withValues(alpha: _kPanelBorderAlpha),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SpotlightBadge(),
            const SizedBox(height: AppSpacing.xs),
            Text(
              listing.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.titleMedium.copyWith(height: 1.3),
            ),
            if (listing.scheduleLabel.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                listing.scheduleLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.subtle,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: PriceText(
                    pricing: listing.pricing,
                    isIndian: isIndian,
                    fontSize: 15,
                  ),
                ),
                Container(
                  height: _kCtaHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.action,
                    borderRadius: AppRadius.buttonRadius,
                  ),
                  child: Text(
                    'Book a slot',
                    style: AppText.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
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

class _SpotlightBadge extends StatelessWidget {
  const _SpotlightBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _kBadgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.action,
        borderRadius: BorderRadius.circular(_kBadgeHeight / 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.star, size: 15, color: AppColors.white),
          const SizedBox(width: 5),
          Text(
            'Spotlight session',
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}
