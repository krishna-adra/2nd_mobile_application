import 'package:flutter/material.dart';

import '../../../models/professional/event_detail.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';
import 'remote_image.dart';

const double _kThumb = 64;

/// Top card of the booking page: the event and what is being booked.
class BookingEventCard extends StatelessWidget {
  const BookingEventCard({super.key, required this.detail});

  final EventDetail detail;

  @override
  Widget build(BuildContext context) {
    final count = detail.sessions.length;
    final subtitle = [
      if (count > 1) '$count sessions',
      detail.partner,
      detail.offeringLabel,
    ].where((p) => p.isNotEmpty).join(' · ');
    return SurfaceCard(
      child: Row(
        children: [
          RemoteImage(
            path: detail.coverImage,
            fallback: AppImages.serviceLiveEvents,
            width: _kThumb,
            height: _kThumb,
            borderRadius: BorderRadius.circular(14),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.titleSmall.copyWith(height: 1.35),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
