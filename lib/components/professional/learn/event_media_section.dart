import 'package:flutter/material.dart';

import '../../../models/professional/event_media.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'event_media_tile.dart';
import 'event_media_viewer.dart';

const String _kSubtitle = 'Browse related videos and images for this listing.';

/// "Media Library" of an event (web: the carousel after the description).
/// Renders nothing unless the event has images or videos. [onOpen] defaults
/// to the in-app viewers.
class EventMediaSection extends StatelessWidget {
  const EventMediaSection({super.key, required this.media, this.onOpen});

  final EventMedia media;
  final ValueChanged<EventMediaItem>? onOpen;

  String _label(EventMediaItem item, int index) {
    final count = media.items.where((i) => i.kind == item.kind).length;
    return switch (item.kind) {
      EventMediaKind.image => 'View image ${index + 1} of $count',
      EventMediaKind.video => 'View video ${index + 1} of $count',
      EventMediaKind.document => 'Open ${item.name}',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!media.isVisible) return const SizedBox.shrink();
    final items = media.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            kMediaLibraryTitle,
            style: AppText.titleMedium.copyWith(height: 1.3),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          _kSubtitle,
          style: AppText.bodyMedium.copyWith(color: AppColors.subtle),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: kEventMediaTileHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, i) {
              final item = items[i];
              final index = items
                  .take(i)
                  .where((m) => m.kind == item.kind)
                  .length;
              return EventMediaTile(
                item: item,
                label: _label(item, index),
                onTap: () =>
                    (onOpen ?? (v) => openEventMedia(context, v))(item),
              );
            },
          ),
        ),
      ],
    );
  }
}
