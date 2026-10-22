import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../public/app_images.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import 'remote_image.dart';

const double kEventHeroHeight = 300;
const double _kButtonSize = 44;
const double _kButtonAlpha = 0.92;

/// Cover image of an event with a floating back button.
class EventHero extends StatelessWidget {
  const EventHero({super.key, required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kEventHeroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RemoteImage(path: image, fallback: AppImages.founderConnectEvent),
          Positioned(
            left: AppSpacing.sm,
            top: MediaQuery.paddingOf(context).top + AppSpacing.xxs,
            child: Semantics(
              button: true,
              label: 'Back',
              excludeSemantics: true,
              child: Material(
                color: AppColors.white.withValues(alpha: _kButtonAlpha),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.maybePop(context),
                  child: const SizedBox(
                    width: _kButtonSize,
                    height: _kButtonSize,
                    child: Icon(AppIcons.back, color: AppColors.ink),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
