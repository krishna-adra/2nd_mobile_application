import 'package:flutter/material.dart';

import '../../../models/professional/help_video.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/media/full_width_image.dart';

const double _kPlaySize = 60;
const double _kPlayAlpha = 0.95;
const double _kScrimAlpha = 0.25;

/// Help video: thumbnail with a play badge, title and description.
class HelpVideoCard extends StatelessWidget {
  const HelpVideoCard({super.key, required this.video, required this.onTap});

  final HelpVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Play ${video.title}',
      excludeSemantics: true,
      child: SurfaceCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                FullWidthImage(
                  path: video.thumbnailUrl,
                  fallback: AppImages.trainingLiveSession,
                ),
                Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.heading.withValues(alpha: _kScrimAlpha),
                  ),
                ),
                Container(
                  width: _kPlaySize,
                  height: _kPlaySize,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: _kPlayAlpha),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    AppIcons.playArrow,
                    size: 34,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                14,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: AppText.titleSmall.copyWith(height: 1.35),
                  ),
                  if (video.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(video.description, style: AppText.bodySmall),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
