import 'package:flutter/material.dart';

import '../../common/cards/surface_card.dart';
import '../../common/skeleton/skeleton.dart';
import '../../common/skeleton/skeleton_box.dart';

const double _kCardGap = 14;
const double _kIconBox = 36;
const int _kFactRows = 3;
const int _kTextLines = 4;

/// Placeholder for the cards under the job details header (overview and two
/// text blocks) while the post loads.
class HomeDetailSkeleton extends StatelessWidget {
  const HomeDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      label: 'Loading job details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 90, height: 16),
                for (var i = 0; i < _kFactRows; i++)
                  const Padding(
                    padding: EdgeInsets.only(top: _kCardGap),
                    child: Row(
                      children: [
                        SkeletonBox(
                          width: _kIconBox,
                          height: _kIconBox,
                          radius: 12,
                        ),
                        SizedBox(width: 12),
                        Expanded(child: SkeletonBox(height: 14)),
                        SizedBox(width: 12),
                        SkeletonBox(
                          width: _kIconBox,
                          height: _kIconBox,
                          radius: 12,
                        ),
                        SizedBox(width: 12),
                        Expanded(child: SkeletonBox(height: 14)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < 2; i++) ...[
            const SizedBox(height: _kCardGap),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(width: 120, height: 16),
                  const SizedBox(height: 12),
                  for (var line = 0; line < _kTextLines; line++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SkeletonBox(
                        width: line == _kTextLines - 1 ? 160 : null,
                        height: 12,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
