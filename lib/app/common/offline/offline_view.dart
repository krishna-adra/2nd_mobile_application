import 'package:flutter/material.dart';

import '../../../components/common/buttons/accent_button.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconCircle = 120;
const double _kIconSize = 52;
const double _kTitleSize = 26;
const double _kTextGap = 18;

/// The Offline board without a Scaffold, so tab screens can show it in place
/// when their request failed for lack of a connection.
class OfflineView extends StatelessWidget {
  const OfflineView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl + AppSpacing.xxs,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: _kIconCircle,
                        height: _kIconCircle,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          AppIcons.wifiOff,
                          size: _kIconSize,
                          color: AppColors.heading,
                        ),
                      ),
                      const SizedBox(height: _kTextGap + 10),
                      Semantics(
                        header: true,
                        child: Text(
                          'You’re offline',
                          textAlign: TextAlign.center,
                          style: AppText.hero.copyWith(fontSize: _kTitleSize),
                        ),
                      ),
                      const SizedBox(height: _kTextGap),
                      Text(
                        'Check your connection and we’ll pick up right where you left off.',
                        textAlign: TextAlign.center,
                        style: AppText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.subtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.md,
                AppSpacing.gutter,
                AppSpacing.xl,
              ),
              child: AccentButton(label: 'Try again', onPressed: onRetry),
            ),
          ],
        ),
      ),
    );
  }
}
