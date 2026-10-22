import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../utils/external_link.dart';
import '../../common/buttons/accent_button.dart';

const double _kButtonHeight = 48;
const double _kIconSize = 36;

/// Shown in place of a player that cannot play: a message plus an
/// "Open in browser" fallback and an optional retry.
class VideoErrorView extends StatelessWidget {
  const VideoErrorView({
    super.key,
    required this.url,
    this.message = 'This video could not be played here.',
    this.onRetry,
  });

  final String url;
  final String message;
  final VoidCallback? onRetry;

  void _openBrowser(BuildContext context) =>
      openUrl(context, url, failureMessage: 'Could not open the video.');

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.heading,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                AppIcons.errorOutline,
                color: AppColors.white,
                size: _kIconSize,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppText.bodyMedium.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: AppSpacing.sm),
              AccentButton(
                label: 'Open in browser',
                icon: AppIcons.openInNew,
                height: _kButtonHeight,
                onPressed: () => _openBrowser(context),
              ),
              if (onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSpacing.xl, _kButtonHeight),
                  ),
                  child: Text(
                    'Try again',
                    style: AppText.labelLarge.copyWith(color: AppColors.white),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
