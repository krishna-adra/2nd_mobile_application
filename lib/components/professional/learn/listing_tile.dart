import 'package:flutter/material.dart';

import '../../../models/professional/learning_listing.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'price_text.dart';
import 'remote_image.dart';

const double _kThumbWidth = 104;
const double _kThumbHeight = 128;
const double _kThumbRadius = 14;
const double _kAccentWidth = 3;
const double _kDetailsHeight = 32;
const double _kDetailsRadius = 8;
const int _kSummaryLines = 2;

/// Listing card: accent edge, title, short description, price and a
/// "Details" action on the left, cover image on the right.
class ListingTile extends StatelessWidget {
  const ListingTile({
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
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.cardRadius,
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: AppColors.white,
        borderRadius: AppRadius.cardRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                // No IntrinsicHeight (a second layout pass per card): the details
                // column is at least as tall as the thumbnail and spreads its
                // top and bottom groups with spaceBetween.
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Details(listing: listing, isIndian: isIndian),
                    ),
                    const SizedBox(width: 14),
                    RemoteImage(
                      path: listing.coverImage,
                      fallback: AppImages.serviceLiveEvents,
                      width: _kThumbWidth,
                      height: _kThumbHeight,
                      borderRadius: BorderRadius.circular(_kThumbRadius),
                    ),
                  ],
                ),
              ),
              const Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: _kAccentWidth,
                child: ColoredBox(color: AppColors.action),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.listing, required this.isIndian});

  final LearningListing listing;
  final bool isIndian;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _kThumbHeight),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                listing.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.titleSmall.copyWith(height: 1.35),
              ),
              if (listing.summary.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  listing.summary,
                  maxLines: _kSummaryLines,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyMedium.copyWith(
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
              const SizedBox(height: 10),
            ],
          ),
          Column(
            children: [
              const Divider(height: 1, thickness: 1, color: AppColors.border),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: PriceText(
                      pricing: listing.pricing,
                      isIndian: isIndian,
                      fontSize: 13,
                      paidColor: AppColors.action,
                    ),
                  ),
                  Container(
                    height: _kDetailsHeight,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(_kDetailsRadius),
                    ),
                    child: Text(
                      'Details',
                      style: AppText.labelLarge.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
