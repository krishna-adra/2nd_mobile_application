import 'package:flutter/material.dart';

import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kHeroRadius = 24;
const double _kEyebrowSpacing = 1.2;

/// Blue intro card of the Community page: illustration on white, then the
/// 2C Exchange eyebrow, headline and a short pitch.
class CommunityHeroCard extends StatelessWidget {
  const CommunityHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(_kHeroRadius),
      child: ColoredBox(
        color: AppColors.primary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: AppColors.white,
              child: Image.asset(
                AppImages.communityNetworking,
                width: double.infinity,
                fit: BoxFit.fitWidth,
                semanticLabel: 'Members networking',
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '2C EXCHANGE',
                    style: AppText.eyebrow.copyWith(
                      letterSpacing: _kEyebrowSpacing,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    header: true,
                    child: Text(
                      'Where experienced leaders connect',
                      style: AppText.titleLarge.copyWith(
                        letterSpacing: -0.3,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jump into conversations, swap stories and share the journey with people who’ve been there.',
                    style: AppText.bodyMedium.copyWith(
                      height: 1.55,
                      color: AppColors.white,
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
