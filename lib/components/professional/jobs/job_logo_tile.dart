import 'package:flutter/material.dart';

import '../home/cdn_image.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const double _kTileRadiusRatio = 0.29;
const double _kTextRatio = 0.33;

typedef _Tone = ({Color background, Color foreground});

const List<_Tone> _tones = [
  (background: AppColors.primaryTint, foreground: AppColors.primary),
  (background: AppColors.errorTint, foreground: AppColors.error),
  (background: AppColors.successTint, foreground: AppColors.success),
  (background: AppColors.warningTint, foreground: AppColors.warning),
];

/// Rounded square with the company initials; its colour is picked from the
/// job id so a company keeps the same look in every list.
class JobLogoTile extends StatelessWidget {
  const JobLogoTile({
    super.key,
    required this.initials,
    required this.seed,
    this.imagePath = '',
    this.size = 48,
    this.onDark = false,
  });

  final String initials;
  final int seed;

  /// Company logo (`Job.profileImage`); the initials show when empty or it fails to load.
  final String imagePath;
  final double size;

  /// White tile with blue text, for use on the orange detail header.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final tone = onDark
        ? (background: AppColors.white, foreground: AppColors.primary)
        : _tones[seed.abs() % _tones.length];
    final radius = BorderRadius.circular(size * _kTileRadiusRatio);
    final initialsText = Text(
      initials,
      style: AppText.titleSmall.copyWith(
        fontSize: size * _kTextRatio,
        fontWeight: FontWeight.w800,
        color: tone.foreground,
      ),
    );
    final decodeWidth = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: tone.background, borderRadius: radius),
        child: CdnImage(
          path: imagePath,
          width: size,
          height: size,
          decodeWidth: decodeWidth,
          fallback: initialsText,
        ),
      ),
    );
  }
}
