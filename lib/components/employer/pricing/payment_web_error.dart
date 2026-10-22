import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/buttons/accent_button.dart';

const double _kIconCircle = 96;
const double _kButtonHeight = 52;
const String _kDefaultMessage = 'Check your internet connection and try again. You have not been charged.';

/// Shown over the payment page when it fails to load: Retry, plus the
/// browser fallback when the page has an address.
class PaymentWebError extends StatelessWidget {
  const PaymentWebError({super.key, required this.onRetry, this.onOpenBrowser, this.message = _kDefaultMessage, this.retryLabel = 'Retry'});

  final VoidCallback onRetry;
  final String message;
  final String retryLabel;
  final VoidCallback? onOpenBrowser;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.bg,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _kIconCircle,
                height: _kIconCircle,
                decoration: const BoxDecoration(color: AppColors.warningTint, shape: BoxShape.circle),
                child: const Icon(AppIcons.wifiOff, size: 44, color: AppColors.warning),
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(header: true, child: const Text('Could not load the payment page', textAlign: TextAlign.center, style: AppText.titleLarge)),
              const SizedBox(height: AppSpacing.xs),
              Text(message, textAlign: TextAlign.center, style: AppText.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              AccentButton(label: retryLabel, icon: AppIcons.refresh, height: _kButtonHeight, onPressed: onRetry),
              if (onOpenBrowser != null)
                TextButton.icon(
                  onPressed: onOpenBrowser,
                  icon: const Icon(AppIcons.openInNew, size: 18),
                  label: const Text('Open in browser'),
                  style: TextButton.styleFrom(foregroundColor: AppColors.primaryDark, minimumSize: const Size(0, 44)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
