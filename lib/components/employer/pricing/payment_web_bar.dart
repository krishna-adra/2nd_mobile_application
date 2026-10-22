import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kBarButton = 44;
const double _kProgressHeight = 3;
const double _kLockSize = 16;
const int _kProgressDone = 100;

/// Top bar of the in-app payment page: close X, lock icon with the page host,
/// an optional "Open in browser" button and a thin loading bar.
class PaymentWebBar extends StatelessWidget {
  const PaymentWebBar({super.key, required this.host, required this.progress, required this.onClose, this.onReload, this.onOpenBrowser});

  final String host;

  /// 0 to 100; the bar shows as a plain divider at 100.
  final int progress;
  final VoidCallback onClose;

  /// Reloads the payment page (the web view has no pull-to-refresh).
  final VoidCallback? onReload;
  final VoidCallback? onOpenBrowser;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.white,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xxs, AppSpacing.sm, AppSpacing.xxs),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Close payment',
                    constraints: const BoxConstraints.tightFor(width: _kBarButton, height: _kBarButton),
                    onPressed: onClose,
                    icon: const Icon(AppIcons.close, color: AppColors.ink),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(AppIcons.lock, size: _kLockSize, color: AppColors.success),
                  const SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: Semantics(
                      label: 'Secure page $host',
                      excludeSemantics: true,
                      child: Text(host.isEmpty ? 'Secure payment' : host, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge),
                    ),
                  ),
                  if (onReload != null)
                    IconButton(
                      tooltip: 'Reload page',
                      constraints: const BoxConstraints.tightFor(width: _kBarButton, height: _kBarButton),
                      onPressed: onReload,
                      icon: const Icon(AppIcons.refresh, color: AppColors.ink),
                    ),
                  if (onOpenBrowser != null)
                    IconButton(
                      tooltip: 'Open in browser',
                      constraints: const BoxConstraints.tightFor(width: _kBarButton, height: _kBarButton),
                      onPressed: onOpenBrowser,
                      icon: const Icon(AppIcons.openInNew, color: AppColors.ink),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: _kProgressHeight,
              child: progress >= _kProgressDone
                  ? const ColoredBox(color: AppColors.border)
                  : LinearProgressIndicator(value: progress / _kProgressDone, color: AppColors.primary, backgroundColor: AppColors.border),
            ),
          ],
        ),
      ),
    );
  }
}
