import 'package:flutter/material.dart';

import '../../../models/professional/learning_listing.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import 'featured_hero_card.dart';

const double _kHeroHeight = 300;
const double _kDotSize = 6;
const double _kActiveDotWidth = 20;
const Duration _kDotAnimation = Duration(milliseconds: 200);

/// Swipeable spotlight cards with a dot indicator.
class FeaturedCarousel extends StatefulWidget {
  const FeaturedCarousel({
    super.key,
    required this.listings,
    required this.isIndian,
    required this.onOpen,
  });

  final List<LearningListing> listings;
  final bool isIndian;
  final ValueChanged<LearningListing> onOpen;

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePageChanged(int page) => setState(() => _page = page);

  @override
  Widget build(BuildContext context) {
    final listings = widget.listings;
    return Column(
      children: [
        SizedBox(
          height: _kHeroHeight,
          child: PageView.builder(
            controller: _controller,
            itemCount: listings.length,
            onPageChanged: _handlePageChanged,
            itemBuilder: (_, i) => Padding(
              padding: AppSpacing.screenPadding,
              child: FeaturedHeroCard(
                listing: listings[i],
                isIndian: widget.isIndian,
                onTap: () => widget.onOpen(listings[i]),
              ),
            ),
          ),
        ),
        if (listings.length > 1) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < listings.length; i++)
                AnimatedContainer(
                  duration: _kDotAnimation,
                  margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxs / 2,
                  ),
                  width: i == _page ? _kActiveDotWidth : _kDotSize,
                  height: _kDotSize,
                  decoration: BoxDecoration(
                    color: i == _page
                        ? AppColors.primary
                        : AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(_kDotSize / 2),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
