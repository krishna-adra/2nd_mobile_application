import 'package:flutter/material.dart';

import '../../../models/professional/listing_pricing.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

/// Price of a listing: green "Free", otherwise the amount in the user's
/// currency with an optional struck-through original and discount note.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.pricing,
    required this.isIndian,
    this.onDark = false,
    this.fontSize = 13,
    this.paidColor,
  });

  final ListingPricing pricing;
  final bool isIndian;
  final bool onDark;
  final double fontSize;

  /// Colour of a paid amount; defaults to ink.
  final Color? paidColor;

  @override
  Widget build(BuildContext context) {
    final base = onDark ? AppColors.white : (paidColor ?? AppColors.ink);
    final main = AppText.bodyLarge.copyWith(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      color: pricing.isFree && !onDark ? AppColors.success : base,
    );
    final original = pricing.originalLabel(isIndian: isIndian);
    final discount = pricing.discountLabel(isIndian: isIndian);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: pricing.label(isIndian: isIndian),
            style: main,
          ),
          if (original != null)
            TextSpan(
              text: '  $original',
              style: AppText.bodySmall.copyWith(
                decoration: TextDecoration.lineThrough,
                color: onDark ? AppColors.white : AppColors.muted,
              ),
            ),
          if (discount != null)
            TextSpan(
              text: '  $discount',
              style: AppText.bodySmall.copyWith(
                color: onDark ? AppColors.white : AppColors.success,
              ),
            ),
        ],
      ),
    );
  }
}
