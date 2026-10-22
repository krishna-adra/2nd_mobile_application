import 'package:flutter/material.dart';

import '../../../models/professional/learning_post.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/media/full_width_image.dart';

const double _kPlaySize = 60;
const double _kPlayIconSize = 34;
const double _kPlayAlpha = 0.95;
const double _kScrimAlpha = 0.25;

/// Video card: thumbnail with a play badge, title and category.
class OnDemandCard extends StatelessWidget {
  const OnDemandCard({super.key, required this.post, required this.onTap});

  final LearningPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Play ${post.title}',
      excludeSemantics: true,
      child: SurfaceCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              fit: StackFit.passthrough,
              children: [
                FullWidthImage(
                  path: post.image,
                  fallback: AppImages.serviceOnDemand,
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
                    size: _kPlayIconSize,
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
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleSmall.copyWith(height: 1.35),
                  ),
                  if (post.category.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text('Video · ${post.category}', style: AppText.bodySmall),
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
