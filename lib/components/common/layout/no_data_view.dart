import 'package:flutter/material.dart';

import '../../../public/app_images.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

/// Widest the illustration may be, so it never dominates a small screen.
const double kNoDataImageWidth = 170;

/// The shared "No Data Found" view: the illustration (capped at
/// [kNoDataImageWidth], never cropped), a title and message centred beneath,
/// then any [children] (actions, tips). It centres itself in the space it is
/// given. With [isScrollable] it also scrolls when that space is too small, so
/// it cannot overflow; leave it off inside a sliver or scroll view that already
/// scrolls (a `SliverFillRemaining(hasScrollBody: false)` centres it).
class NoDataView extends StatelessWidget {
  const NoDataView({
    super.key,
    required this.message,
    this.title = 'No Data Found',
    this.children = const [],
    this.isScrollable = false,
  });

  final String title;
  final String message;

  /// Shown under the message, stretched to the view's width.
  final List<Widget> children;
  final bool isScrollable;

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Image.asset(
                AppImages.noData,
                width: kNoDataImageWidth,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.titleLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodyMedium.copyWith(fontSize: 14),
            ),
            ...children,
          ],
        ),
      ),
    );
    if (!isScrollable) return content;
    return CustomScrollView(
      slivers: [SliverFillRemaining(hasScrollBody: false, child: content)],
    );
  }
}
