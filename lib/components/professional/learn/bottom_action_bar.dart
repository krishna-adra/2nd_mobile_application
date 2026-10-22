import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kButtonHeight = 52;
const double _kBarTopPadding = 14;
const double _kBarMinBottom = 16;
const double _kSpinnerSize = 22;

/// White bar pinned to the bottom of a page: an optional [leading] summary
/// (price, spots) and a 52px call-to-action. A null [onPressed] renders the
/// disabled, grey look used for "Coming soon" or "No slots available".
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.icon,
    this.isLoading = false,
    this.footnote,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final IconData? icon;
  final bool isLoading;

  /// Small centred line under the button.
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final fg = onPressed == null ? AppColors.muted : AppColors.white;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: _kBarMinBottom),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.gutter,
            _kBarTopPadding,
            AppSpacing.gutter,
            _kBarTopPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Semantics(
                      button: true,
                      enabled: enabled,
                      label: label,
                      excludeSemantics: true,
                      child: Material(
                        color: onPressed == null
                            ? AppColors.border
                            : AppColors.action,
                        borderRadius: AppRadius.buttonRadius,
                        child: InkWell(
                          borderRadius: AppRadius.buttonRadius,
                          onTap: enabled ? onPressed : null,
                          child: SizedBox(
                            height: _kButtonHeight,
                            child: Center(
                              child: isLoading
                                  ? const SizedBox(
                                      width: _kSpinnerSize,
                                      height: _kSpinnerSize,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppText.bodyLarge.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color: fg,
                                            ),
                                          ),
                                        ),
                                        if (icon != null) ...[
                                          const SizedBox(width: AppSpacing.xs),
                                          Icon(icon, size: 20, color: fg),
                                        ],
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (footnote != null) ...[
                const SizedBox(height: 10),
                Text(
                  footnote!,
                  textAlign: TextAlign.center,
                  style: AppText.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
