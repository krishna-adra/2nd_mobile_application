import 'package:flutter/material.dart';

import '../../../models/professional/help_video.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_shadows.dart';
import '../../../stylesheet/app_text.dart';
import 'help_video_poster.dart';

const double _kRowRadius = 16;
const double _kThumbWidth = 104;
const double _kThumbHeight = 64;
const double _kThumbRadius = 12;
const double _kPlaySize = 32;

/// One compact row of the help list: small poster, title and description.
class HelpVideoRow extends StatelessWidget {
  const HelpVideoRow({super.key, required this.video, required this.onTap});

  final HelpVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_kRowRadius);
    return Semantics(
      button: true,
      label: 'Play ${video.title}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: AppColors.white,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  HelpVideoPoster(
                    thumbnailUrl: video.thumbnailUrl,
                    width: _kThumbWidth,
                    height: _kThumbHeight,
                    playSize: _kPlaySize,
                    radius: _kThumbRadius,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                            color: AppColors.ink,
                          ),
                        ),
                        if (video.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            video.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodySmall.copyWith(height: 1.4),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
