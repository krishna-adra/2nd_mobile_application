import 'package:flutter/material.dart';

import '../../../models/professional/home_data.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import 'cdn_image.dart';
import 'home_button.dart';

const double _kCardHeight = 320;
const double _kCardRadius = 22;
const double _kPanelRadius = 18;
const double _kPanelInset = 12;
const double _kGlassAlpha = 0.9; // opaque enough to read without a live blur
const double _kGlassBorderAlpha = 0.6;
const double _kPanelButtonHeight = 44;

/// One "Upcoming events" card: full-bleed picture with a frosted panel on the
/// bottom holding the date, title, host and the "View details" button.
class HomeEventCard extends StatelessWidget {
  const HomeEventCard({
    super.key,
    required this.event,
    required this.width,
    required this.onTap,
  });

  final HomeEvent event;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(
      AppImages.onboardingPath,
      width: width,
      height: _kCardHeight,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
    );
    return SizedBox(
      width: width,
      height: _kCardHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kCardRadius),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CdnImage(
              path: event.image,
              width: width,
              height: _kCardHeight,
              fallback: fallback,
            ),
            Positioned(
              left: _kPanelInset,
              right: _kPanelInset,
              bottom: _kPanelInset,
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: _kGlassAlpha),
                  borderRadius: BorderRadius.circular(_kPanelRadius),
                  border: Border.all(
                    color: AppColors.white.withValues(
                      alpha: _kGlassBorderAlpha,
                    ),
                  ),
                ),
                child: _Details(event: event, onTap: onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.event, required this.onTap});

  final HomeEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (event.postedOn.isNotEmpty)
              MetaPill(
                label: event.postedOn,
                icon: AppIcons.event,
                background: AppColors.white,
                foreground: AppColors.ink,
              ),
            const MetaPill(
              label: 'Online',
              icon: AppIcons.video,
              background: AppColors.white,
              foreground: AppColors.ink,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          event.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.titleMedium.copyWith(height: 1.3),
        ),
        if (event.company.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            event.company,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyMedium.copyWith(
              fontSize: 12,
              height: 1.55,
              color: AppColors.ink,
            ),
          ),
        ],
        const SizedBox(height: 10),
        HomeButton(
          label: 'View details',
          onPressed: onTap,
          height: _kPanelButtonHeight,
        ),
      ],
    );
  }
}
