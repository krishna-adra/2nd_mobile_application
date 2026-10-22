import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';

const double _kBadgeSize = 88;

/// Success state after a seat is confirmed.
class BookingConfirmation extends StatelessWidget {
  const BookingConfirmation({
    super.key,
    required this.title,
    required this.onDone,
  });

  final String title;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kBadgeSize,
              height: _kBadgeSize,
              decoration: const BoxDecoration(
                color: AppColors.successTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                AppIcons.checkCircle,
                size: 48,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: const Text('You’re registered', style: AppText.titleLarge),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Your seat for $title is confirmed. Joining details will arrive by email.',
              textAlign: TextAlign.center,
              style: AppText.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            AccentButton(label: 'Back to event', onPressed: onDone),
          ],
        ),
      ),
    );
  }
}
