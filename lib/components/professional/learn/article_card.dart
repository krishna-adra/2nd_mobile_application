import 'package:flutter/material.dart';

import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import '../../common/media/full_width_image.dart';

const int _kSummaryLines = 3;

/// Card for a perspective article or a resource: image, title, summary and an
/// action label such as "Read more".
class ArticleCard extends StatelessWidget {
  const ArticleCard({
    super.key,
    required this.title,
    required this.summary,
    required this.image,
    required this.actionLabel,
    required this.onTap,
    this.meta = '',
  });

  final String title;
  final String summary;
  final String image;
  final String actionLabel;
  final VoidCallback onTap;

  /// Small line above the title, e.g. the author or view count.
  final String meta;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $actionLabel',
      excludeSemantics: true,
      child: SurfaceCard(
        onTap: onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FullWidthImage(path: image, fallback: AppImages.serviceResources),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (meta.isNotEmpty) ...[
                    Text(meta, style: AppText.bodySmall),
                    const SizedBox(height: AppSpacing.xxs),
                  ],
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleSmall.copyWith(height: 1.35),
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      summary,
                      maxLines: _kSummaryLines,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    actionLabel,
                    style: AppText.labelLarge.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
