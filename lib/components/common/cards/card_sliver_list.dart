import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_radius.dart';
import '../../../stylesheet/app_shadows.dart';

final BoxDecoration _cardDecoration = BoxDecoration(
  color: AppColors.white,
  borderRadius: AppRadius.cardRadius,
  boxShadow: AppShadows.card,
);

/// Rows of one white [SurfaceCard]-style card with a divider between rows,
/// built lazily: only the rows near the screen exist. The card (radius and
/// shadow) is painted behind the whole sliver; the first and last rows clip
/// their outer corners to it.
class CardSliverList extends StatelessWidget {
  const CardSliverList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  Widget _row(BuildContext context, int i) {
    final row = itemBuilder(context, i);
    final isFirst = i == 0;
    final isLast = i == itemCount - 1;
    final withDivider = isFirst
        ? row
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Divider(height: 1, color: AppColors.border),
              row,
            ],
          );
    if (!isFirst && !isLast) return withDivider;
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: isFirst ? AppRadius.cardRadius.topLeft : Radius.zero,
        bottom: isLast ? AppRadius.cardRadius.bottomLeft : Radius.zero,
      ),
      child: withDivider,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedSliver(
      decoration: _cardDecoration,
      sliver: SliverList.builder(itemCount: itemCount, itemBuilder: _row),
    );
  }
}
