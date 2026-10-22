import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kCircle = 128;
const double _kIconSize = 56;
const double _kButtonHeight = 48;

/// "No jobs yet" panel on the Jobs tab, with a way back to the chat and to past searches.
class ScoutEmptyJobs extends StatelessWidget {
  const ScoutEmptyJobs({
    super.key,
    required this.title,
    required this.message,
    required this.onStartChat,
    required this.onPastSearches,
    this.icon = AppIcons.travelExplore,
  });

  final String title;
  final String message;
  final VoidCallback onStartChat;
  final VoidCallback onPastSearches;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kCircle,
              height: _kCircle,
              decoration: const BoxDecoration(
                color: AppColors.violetTint,
                shape: BoxShape.circle,
              ),
              child: ExcludeSemantics(
                child: Icon(icon, size: _kIconSize, color: AppColors.violet),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodyLarge.copyWith(
                color: AppColors.subtle,
                height: 1.55,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppSpacing.gutter),
            Material(
              color: AppColors.primary,
              borderRadius: AppRadius.buttonRadius,
              child: InkWell(
                borderRadius: AppRadius.buttonRadius,
                onTap: onStartChat,
                child: Container(
                  height: _kButtonHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutter,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Start in chat',
                        style: AppText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            TextButton(
              onPressed: onPastSearches,
              style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
              child: Text(
                'View past searches',
                style: AppText.bodyMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
