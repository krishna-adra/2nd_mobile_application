import 'package:flutter/material.dart';

import '../../../../public/app_icons.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import '../job_action_button.dart';

const String kProfileNotReadyTitle = 'Your profile isn’t ready to apply yet';
const String kProfileNotReadyBody =
    'Your profile doesn’t have enough yet for me to build a resume that clears most companies’ screening systems — and genuinely stands out once a real person reads it. Let’s fill in a few more things so what I build for you has the best shot at making a strong impression.';
const String kProfileNotReadyFooter =
    'Navi, your resume builder, will guide you.';

/// Shown when the profile is too incomplete to apply (web:
/// `BelowSixtyPercentageWarning`). Resolves to true for "Complete my profile
/// with Navi", false or null for "Not Now".
class ApplyProfileNotReadySheet extends StatelessWidget {
  const ApplyProfileNotReadySheet({super.key});

  static Future<bool?> show(BuildContext context) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const ApplyProfileNotReadySheet(),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.warningTint,
                child: Icon(
                  AppIcons.autoAwesome,
                  size: 36,
                  color: AppColors.warning,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: const Text(
                kProfileNotReadyTitle,
                textAlign: TextAlign.center,
                style: AppText.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              kProfileNotReadyBody,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium.copyWith(
                color: AppColors.subtle,
                height: 1.55,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            JobActionButton(
              label: 'Complete my profile with Navi',
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: AppSpacing.sm),
            JobActionButton(
              label: 'Not Now',
              style: JobActionStyle.outline,
              onPressed: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              kProfileNotReadyFooter,
              textAlign: TextAlign.center,
              style: AppText.bodySmall.copyWith(color: AppColors.subtle),
            ),
          ],
        ),
      ),
    );
  }
}
