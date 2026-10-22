import 'package:flutter/material.dart';

import '../../../models/professional/learning_listing.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'listing_section_header.dart';
import 'listing_tile.dart';

const double _kLinkHeight = 44;

/// Titled stack of [ListingTile] cards. With [previewCount] set, only that
/// many show until the user taps "See all N".
class ListingSection extends StatefulWidget {
  const ListingSection({
    super.key,
    required this.title,
    required this.listings,
    required this.isIndian,
    required this.onOpen,
    this.previewCount,
    this.icon = AppIcons.groups,
  });

  final String title;
  final List<LearningListing> listings;
  final bool isIndian;
  final ValueChanged<LearningListing> onOpen;
  final int? previewCount;
  final IconData icon;

  @override
  State<ListingSection> createState() => _ListingSectionState();
}

class _ListingSectionState extends State<ListingSection> {
  bool _expanded = false;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final listings = widget.listings;
    final preview = widget.previewCount;
    final canCollapse = preview != null && listings.length > preview;
    final visible = canCollapse && !_expanded
        ? listings.take(preview)
        : listings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListingSectionHeader(
          title: widget.title,
          icon: widget.icon,
          count: listings.length,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final listing in visible) ...[
          ListingTile(
            listing: listing,
            isIndian: widget.isIndian,
            onTap: () => widget.onOpen(listing),
          ),
          const SizedBox(height: AppSpacing.cardGap),
        ],
        if (canCollapse)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _toggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _kLinkHeight),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _expanded ? 'Show less' : 'See all ${listings.length}',
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  Icon(
                    _expanded ? AppIcons.expandMore : AppIcons.chevronRight,
                    size: 18,
                    color: AppColors.primaryDark,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
