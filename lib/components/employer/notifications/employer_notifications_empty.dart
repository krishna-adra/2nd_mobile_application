import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconBox = 80;
const double _kIconBoxRadius = 24;
const double _kBottomOffset = 80;

/// "You are all caught up" (board App-Emp-NotificationsEmpty).
class EmployerNotificationsEmpty extends StatelessWidget {
  const EmployerNotificationsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(
          left: 40,
          right: 40,
          bottom: _kBottomOffset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _kIconBox,
              height: _kIconBox,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(_kIconBoxRadius),
              ),
              child: const ExcludeSemantics(
                child: Icon(
                  AppIcons.notificationsOff,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                'You are all caught up',
                textAlign: TextAlign.center,
                style: AppText.titleLarge.copyWith(
                  fontSize: 18,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'New applications and plan updates will appear here.',
              textAlign: TextAlign.center,
              style: AppText.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
