import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../buttons/circle_icon_button.dart';

/// Shared frame for the auth screens: back button, scrolling body and a
/// bottom action area that rides above the keyboard.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.body,
    this.bottom,
    this.showBack = true,
    this.trailing,
    this.topSpacing = AppSpacing.xl,
    this.isBodyCentered = false,
    this.bodyGutter = AppSpacing.gutter,
  });

  final Widget body;
  final Widget? bottom;
  final bool showBack;
  final Widget? trailing;

  /// Space between the back row and the body (boards use 24, 28 or 32).
  final double topSpacing;

  /// Centers the body vertically in the free space (check-email board).
  final bool isBodyCentered;

  /// Horizontal padding of the body.
  final double bodyGutter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.sm,
                AppSpacing.gutter,
                0,
              ),
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (showBack)
                      CircleIconButton.back(context)
                    else
                      const SizedBox.shrink(),
                    ?trailing,
                  ],
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    bodyGutter,
                    isBodyCentered ? 0 : topSpacing,
                    bodyGutter,
                    AppSpacing.md,
                  ),
                  child: isBodyCentered
                      ? ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: box.maxHeight - AppSpacing.md,
                          ),
                          child: Center(child: body),
                        )
                      : body,
                ),
              ),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  AppSpacing.md,
                  AppSpacing.gutter,
                  AppSpacing.lg,
                ),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}
