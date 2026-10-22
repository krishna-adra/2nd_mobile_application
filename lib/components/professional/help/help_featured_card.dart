import 'package:flutter/material.dart';

import '../../../models/professional/help_video.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'help_video_poster.dart';

const double _kPosterHeight = 190;
const double _kPlaySize = 60;

/// The big first card of the help list: poster, title and description.
class HelpFeaturedCard extends StatelessWidget {
  const HelpFeaturedCard({super.key, required this.video, required this.onTap});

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
            HelpVideoPoster(
              thumbnailUrl: video.thumbnailUrl,
              height: _kPosterHeight,
              playSize: _kPlaySize,
              width: double.infinity,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: AppText.titleSmall.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
                  if (video.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      video.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodySmall.copyWith(
                        height: 1.4,
                        color: AppColors.muted,
                      ),
                    ),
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
