import 'package:flutter/material.dart';

import '../../../models/common/avatar_source.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_text.dart';
import '../../professional/home/cdn_image.dart';

const double _kDefaultSize = 48;
const double _kLargeFont = 20;
const double _kSmallFont = 15;

/// Rounded tile with a person's CDN picture ([imagePath]) or, without one or
/// when it fails to load, their initials. Shown on applicant cards and the
/// profile header (pass a larger [size] there).
class ApplicantAvatar extends StatelessWidget {
  const ApplicantAvatar({
    super.key,
    required this.initials,
    this.size = _kDefaultSize,
    this.imagePath = '',
  });

  final String initials;

  /// CDN path of the profile picture (`profile_image`); empty shows the default picture, then initials.
  final String imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isLarge = size > _kDefaultSize;
    final radius = BorderRadius.circular(
      isLarge ? AppRadius.card : AppRadius.control,
    );
    final label = Text(
      initials,
      style: AppText.titleSmall.copyWith(
        fontSize: isLarge ? _kLargeFont : _kSmallFont,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.primaryTint,
          borderRadius: radius,
        ),
        child: CdnImage(
          path: AvatarSource.resolve(imagePath),
          width: size,
          height: size,
          fallback: Center(child: label),
        ),
      ),
    );
  }
}
