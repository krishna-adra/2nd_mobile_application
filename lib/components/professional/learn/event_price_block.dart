import 'package:flutter/material.dart';

import '../../../models/professional/event_detail.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'price_text.dart';

/// Price and remaining spots, shown at the left of the registration bar.
class EventPriceBlock extends StatelessWidget {
  const EventPriceBlock({
    super.key,
    required this.detail,
    required this.isIndian,
  });

  final EventDetail detail;
  final bool isIndian;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PriceText(pricing: detail.pricing, isIndian: isIndian, fontSize: 18),
        if (detail.showsSpots && !detail.hasEnded)
          Text(
            '${detail.spotsLeft} spots left',
            style: AppText.bodySmall.copyWith(color: AppColors.success),
          ),
      ],
    );
  }
}
