import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconCircle = 120;
const double _kIconSize = 56;

/// The look of a payment result.
enum PaymentTone {
  success(AppColors.successTint, AppColors.success, AppIcons.check),
  failure(AppColors.errorTint, AppColors.error, AppIcons.close),
  pending(AppColors.warningTint, AppColors.warning, AppIcons.schedule);

  const PaymentTone(this.tint, this.color, this.icon);

  final Color tint;
  final Color color;
  final IconData icon;
}

/// Shared frame of the payment success, failure and pending screens: a
/// centered 120px icon circle, title, message, a body (summary card) and the
/// action buttons pinned to the bottom.
class PaymentResultLayout extends StatelessWidget {
  const PaymentResultLayout({
    super.key,
    required this.tone,
    required this.title,
    required this.message,
    required this.actions,
    this.body,
  });

  final PaymentTone tone;
  final String title;
  final String message;
  final Widget? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, AppSpacing.xl, AppSpacing.gutter, AppSpacing.md),
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: _kIconCircle,
                    height: _kIconCircle,
                    decoration: BoxDecoration(color: tone.tint, shape: BoxShape.circle),
                    child: Icon(tone.icon, size: _kIconSize, color: tone.color),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Semantics(header: true, child: Text(title, textAlign: TextAlign.center, style: AppText.titleLarge)),
                const SizedBox(height: AppSpacing.xs),
                Text(message, textAlign: TextAlign.center, style: AppText.bodyMedium),
                if (body != null) ...[const SizedBox(height: AppSpacing.lg), body!],
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.gutter, 0, AppSpacing.gutter, AppSpacing.md),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: actions),
          ),
        ),
      ],
    );
  }
}
