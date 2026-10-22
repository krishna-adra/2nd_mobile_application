import 'package:flutter/material.dart';

import '../../../app/common/app_routes.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'employer_step_bar.dart';

const double _kLogoHeight = 30;
const double _kPillHeight = 40;
const double _kPillRadius = 20;
const double _kHeroSize = 26;

/// Top of both employer signup steps: wordmark with a Sign in pill, the
/// "Step n of 2" bar, a hero title and one supporting line.
class EmployerSignupHeader extends StatelessWidget {
  const EmployerSignupHeader({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
  });

  final int step;
  final String title;
  final String subtitle;

  void _goToSignIn(BuildContext context) =>
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset(
              AppImages.brandWordmark,
              height: _kLogoHeight,
              semanticLabel: '2nd Careers',
            ),
            Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(_kPillRadius),
              child: InkWell(
                borderRadius: BorderRadius.circular(_kPillRadius),
                onTap: () => _goToSignIn(context),
                child: Container(
                  height: _kPillHeight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Sign in',
                    style: AppText.labelLarge.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.heading,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        EmployerStepBar(step: step),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(
            title,
            style: AppText.hero.copyWith(
              fontSize: _kHeroSize,
              height: 1.08,
              letterSpacing: -1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: AppText.bodyMedium.copyWith(
            fontSize: 14,
            height: 1.5,
            color: AppColors.subtle,
          ),
        ),
      ],
    );
  }
}
