import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';

const String _kPlaceholder = '–';

/// Three centred counters split by hairlines: profile %, applied, saved.
/// A null count shows a dash while it is still loading.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({
    super.key,
    required this.percent,
    required this.applied,
    required this.saved,
  });

  final int percent;
  final int? applied;
  final int? saved;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: IntrinsicHeight(
          child: Row(
            children: [
              _Stat(value: '$percent%', label: 'Profile'),
              _Stat(
                value: applied?.toString() ?? _kPlaceholder,
                label: 'Applied',
                hasDivider: true,
              ),
              _Stat(
                value: saved?.toString() ?? _kPlaceholder,
                label: 'Saved',
                hasDivider: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    this.hasDivider = false,
  });

  final String value;
  final String label;
  final bool hasDivider;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: hasDivider
              ? const Border(left: BorderSide(color: AppColors.border))
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: AppText.titleLarge.copyWith(
                fontSize: 18,
                letterSpacing: 0,
                height: 1.2,
              ),
            ),
            Text(label, style: AppText.bodySmall.copyWith(height: 1.4)),
          ],
        ),
      ),
    );
  }
}
