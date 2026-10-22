import 'package:flutter/material.dart';

import '../../../models/professional/event_media.dart';
import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'remote_image.dart';

const double kEventMediaTileWidth = 168;
const double kEventMediaTileHeight = 112;
const double _kPlayBadge = 44;
const int _kNameLines = 3;

/// One Media Library card: an image thumbnail, a video card with a play
/// badge, or a file card with its name (web: `media_carousel_item`).
class EventMediaTile extends StatelessWidget {
  const EventMediaTile({
    super.key,
    required this.item,
    required this.label,
    required this.onTap,
  });

  final EventMediaItem item;

  /// Screen reader name, e.g. "View image 2 of 5".
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: kEventMediaTileWidth,
        height: kEventMediaTileHeight,
        child: ClipRRect(
          borderRadius: AppRadius.controlRadius,
          child: Material(
            color: _background,
            child: InkWell(onTap: onTap, child: _content),
          ),
        ),
      ),
    );
  }

  Color get _background => switch (item.kind) {
    EventMediaKind.video => AppColors.navy,
    _ => AppColors.surface,
  };

  Widget get _content => switch (item.kind) {
    EventMediaKind.image => RemoteImage(
      path: item.url,
      fallback: AppImages.trainingImage,
      width: kEventMediaTileWidth,
      height: kEventMediaTileHeight,
    ),
    EventMediaKind.video => const Center(
      child: Icon(AppIcons.play, size: _kPlayBadge, color: AppColors.white),
    ),
    EventMediaKind.document => Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(AppIcons.pdf, size: 32, color: AppColors.primaryDark),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.name,
            maxLines: _kNameLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppText.bodySmall.copyWith(color: AppColors.ink),
          ),
        ],
      ),
    ),
  };
}
