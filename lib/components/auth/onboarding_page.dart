import 'package:flutter/material.dart';

import '../../app/auth/onboarding_slides.dart';
import '../../public/app_icons.dart';
import '../../public/app_images.dart';
import '../../stylesheet/app_colors.dart';
import '../../stylesheet/app_spacing.dart';
import '../../stylesheet/app_text.dart';

const double _kPanelOverlap = 36;
const int _kHeroFlex = 62;
const int _kPanelFlex = 38;

/// One swipeable onboarding page: hero photo with logo, skip and badge on top,
/// rounded text panel overlapping its bottom edge.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.slide,
    required this.index,
    required this.total,
    required this.onSkip,
  });

  final OnboardingSlide slide;
  final int index;
  final int total;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: _kHeroFlex,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                slide.image,
                fit: BoxFit.cover,
                semanticLabel: slide.imageLabel,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.heading.withValues(alpha: 0.35),
                      AppColors.heading.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.4],
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.gutter,
                      AppSpacing.sm,
                      AppSpacing.gutter,
                      0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const _LogoPill(),
                        _SkipPill(onPressed: onSkip),
                      ],
                    ),
                  ),
                ),
              ),
              if (slide.badge != null)
                Positioned(
                  left: AppSpacing.gutter,
                  bottom: _kPanelOverlap + 20,
                  child: _MembersBadge(label: slide.badge!),
                ),
            ],
          ),
        ),
        Expanded(
          flex: _kPanelFlex,
          child: Transform.translate(
            offset: const Offset(0, -_kPanelOverlap),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PageDots(index: index, total: total),
                  const SizedBox(height: 20),
                  Text(slide.title, style: AppText.hero.copyWith(fontSize: 26)),
                  const SizedBox(height: 14),
                  Text(
                    slide.body,
                    style: AppText.bodyMedium.copyWith(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LogoPill extends StatelessWidget {
  const _LogoPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Image.asset(
        AppImages.brandWordmark,
        height: 26,
        semanticLabel: '2nd Careers',
      ),
    );
  }
}

class _SkipPill extends StatelessWidget {
  const _SkipPill({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: 'Skip',
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: AppColors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPressed,
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  'Skip',
                  style: AppText.labelLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.heading,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MembersBadge extends StatelessWidget {
  const _MembersBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(AppIcons.groups, size: 16, color: AppColors.heading),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppText.bodySmall.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.heading,
            ),
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.index, required this.total});

  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: i == index ? 24 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? AppColors.action : AppColors.borderStrong,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ],
    );
  }
}
