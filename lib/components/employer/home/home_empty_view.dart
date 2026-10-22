import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';
import '../../common/cards/surface_card.dart';
import '../../professional/tour/tour_keys.dart';

const double _kIconBox = 72;
const double _kIconBoxRadius = 22;

/// The card shown when the job list is empty (board App-Emp-HomeEmpty).
/// With [onPostJob] it offers "Post a job"; a search or status with no match
/// passes none.
class HomeEmptyView extends StatelessWidget {
  const HomeEmptyView({
    super.key,
    required this.title,
    required this.message,
    this.onPostJob,
  });

  final String title;
  final String message;
  final VoidCallback? onPostJob;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: Column(
        children: [
          Container(
            width: _kIconBox,
            height: _kIconBox,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(_kIconBoxRadius),
            ),
            child: const ExcludeSemantics(
              child: Icon(AppIcons.jobs, size: 36, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.titleLarge.copyWith(
                fontSize: 18,
                height: 1.25,
                letterSpacing: 0,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(message, textAlign: TextAlign.center, style: AppText.bodyMedium),
          if (onPostJob != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AccentButton(
              key: TourKeys.postJob,
              label: 'Post a job',
              leadingIcon: AppIcons.add,
              onPressed: onPostJob,
            ),
          ],
        ],
      ),
    );
  }
}
