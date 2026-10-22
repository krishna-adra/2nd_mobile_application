import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kCircle = 128;
const double _kIconSize = 56;

/// "You're all caught up" (the App-NotificationsEmpty board).
class NotificationsEmptyView extends StatelessWidget {
  const NotificationsEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl + AppSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kCircle,
              height: _kCircle,
              decoration: const BoxDecoration(
                color: AppColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: const ExcludeSemantics(
                child: Icon(
                  AppIcons.notificationsOff,
                  size: _kIconSize,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              header: true,
              child: Text(
                'You’re all caught up',
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(letterSpacing: -0.3),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'New events, job updates and messages will show up here.',
              textAlign: TextAlign.center,
              style: AppText.bodyLarge.copyWith(
                fontWeight: FontWeight.w400,
                height: 1.55,
                color: AppColors.subtle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
