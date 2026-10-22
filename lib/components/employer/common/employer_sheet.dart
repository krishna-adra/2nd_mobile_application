import 'package:flutter/material.dart';

import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kHandleWidth = 40;
const double _kHandleHeight = 5;
const double _kCloseSize = 44;

/// The employer bottom sheet from the boards: a drag handle, a 22px title with
/// a close button, a scrolling [child] and an optional pinned [footer].
class EmployerSheet extends StatelessWidget {
  const EmployerSheet({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.trailing,
    this.isFullHeight = false,
    this.subtitle,
  });

  final String title;

  /// Small muted line under the title (the job the sheet is about).
  final String? subtitle;
  final Widget child;

  /// Pinned under the content, above the safe area (usually `EmployerFooterButtons`).
  final Widget? footer;

  /// Replaces the close button, e.g. a "Reset" link.
  final Widget? trailing;

  /// True for sheets opened with a `topGap`: the content fills the height so
  /// the footer sits at the bottom.
  final bool isFullHeight;

  /// Opens a sheet. With [topGap] it is as tall as the screen minus that gap
  /// (the filter and logo sheets); without it the sheet fits its content.
  /// The sheet rises above the keyboard.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    double? topGap,
  }) {
    final height = topGap == null
        ? null
        : MediaQuery.sizeOf(context).height - topGap;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      constraints: height == null
          ? null
          : BoxConstraints.tightFor(height: height),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.sheetRadius),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: builder(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: _kHandleWidth,
              height: _kHandleHeight,
              decoration: BoxDecoration(
                color: AppColors.borderStrong,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title, style: AppText.titleLarge),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xxs),
                          child: Text(
                            subtitle!,
                            style: AppText.bodySmall.copyWith(height: 1.4),
                          ),
                        ),
                    ],
                  ),
                ),
                trailing ??
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      constraints: const BoxConstraints.tightFor(
                        width: _kCloseSize,
                        height: _kCloseSize,
                      ),
                      icon: const Icon(
                        AppIcons.close,
                        size: 22,
                        color: AppColors.ink,
                      ),
                    ),
              ],
            ),
          ),
          if (isFullHeight) Expanded(child: child) else Flexible(child: child),
          if (footer != null)
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 14, bottom: AppSpacing.lg),
                child: footer,
              ),
            ),
        ],
      ),
    );
  }
}
