import 'package:flutter/material.dart';

import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/cards/surface_card.dart';

/// Three count tiles at the top of the Applied list.
class AppliedSummaryRow extends StatelessWidget {
  const AppliedSummaryRow({
    super.key,
    required this.applied,
    required this.shortlisted,
    required this.contacted,
  });

  final int applied;
  final int shortlisted;
  final int contacted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Tile(count: applied, label: 'Applied'),
        ),
        const SizedBox(width: AppSpacing.sm - 2),
        Expanded(
          child: _Tile(count: shortlisted, label: 'Shortlisted'),
        ),
        const SizedBox(width: AppSpacing.sm - 2),
        Expanded(
          child: _Tile(count: contacted, label: 'Contacted'),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Semantics(
        label: '$count $label',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: AppText.titleLarge.copyWith(letterSpacing: 0),
            ),
            Text(
              label,
              style: AppText.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
