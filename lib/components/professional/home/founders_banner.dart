import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'founders_video_card.dart';
import 'home_button.dart';

const double _kTourButtonHeight = 50;

/// "Founders' message" section: heading, intro line, video poster and the
/// "Take a tour of our platform" button.
class FoundersBanner extends StatelessWidget {
  const FoundersBanner({super.key, required this.onTakeTour});

  final VoidCallback onTakeTour;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Founders’ message',
            style: AppText.titleMedium.copyWith(height: 1.3),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Set out on the journey with our founders. Discover why this platform was created, the vision that sparked it, and the mission that guides us forward.',
          style: AppText.bodyMedium.copyWith(
            height: 1.55,
            color: AppColors.subtle,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        const FoundersVideoCard(),
        const SizedBox(height: AppSpacing.sm),
        HomeButton(
          label: 'Take a tour of our platform',
          onPressed: onTakeTour,
          height: _kTourButtonHeight,
        ),
      ],
    );
  }
}
