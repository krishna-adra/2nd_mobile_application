import 'package:flutter/material.dart';

import '../../../models/professional/learn_section.dart';
import '../../../models/professional/learning_marketplace.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_spacing.dart';
import 'featured_carousel.dart';
import 'format_grid.dart';
import 'learn_actions.dart';
import 'listing_section.dart';

const int _kPreviewCount = 2;

/// The default Learn view: spotlight carousel, experts and browse-by-format.
class FeaturedSection extends StatelessWidget {
  const FeaturedSection({
    super.key,
    required this.marketplace,
    required this.sections,
    required this.isIndian,
    required this.onSelectSection,
  });

  final LearningMarketplace marketplace;
  final List<LearnSection> sections;
  final bool isIndian;
  final ValueChanged<String> onSelectSection;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (marketplace.featured.isNotEmpty)
          FeaturedCarousel(
            listings: marketplace.featured,
            isIndian: isIndian,
            onOpen: (listing) => openListing(context, listing),
          ),
        if (marketplace.experts.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.section),
          Padding(
            padding: AppSpacing.screenPadding,
            child: ListingSection(
              title: 'Connect with experts',
              listings: marketplace.experts,
              isIndian: isIndian,
              previewCount: _kPreviewCount,
              onOpen: (listing) => openListing(context, listing),
            ),
          ),
        ],
        if (marketplace.live.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.section),
          Padding(
            padding: AppSpacing.screenPadding,
            child: ListingSection(
              title: 'Learn live',
              icon: AppIcons.sensors,
              listings: marketplace.live,
              isIndian: isIndian,
              previewCount: _kPreviewCount,
              onOpen: (listing) => openListing(context, listing),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.section),
        Padding(
          padding: AppSpacing.screenPadding,
          child: FormatGrid(
            sections: sections,
            counts: {
              LearnSectionKey.onDemand: marketplace.recordings.length,
              LearnSectionKey.resources: marketplace.resources.length,
              LearnSectionKey.perspectives: marketplace.perspectives.length,
            },
            onSelect: onSelectSection,
          ),
        ),
      ],
    );
  }
}
