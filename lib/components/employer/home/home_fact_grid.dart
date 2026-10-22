import 'package:flutter/material.dart';

import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';

const double _kIconBox = 36;
const double _kIconBoxRadius = 12;
const double _kRowGap = 14;

/// An icon, a small label and a value, e.g. "Workplace type: Hybrid".
typedef HomeFact = ({IconData icon, String label, String value});

/// Facts in two columns, as the Overview and Compensation cards of the job
/// details page lay them out. An odd last fact sits alone on the left.
class HomeFactGrid extends StatelessWidget {
  const HomeFactGrid({super.key, required this.facts});

  final List<HomeFact> facts;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < facts.length; i += 2) ...[
          if (i > 0) const SizedBox(height: _kRowGap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _FactTile(fact: facts[i])),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: i + 1 < facts.length
                    ? _FactTile(fact: facts[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.fact});

  final HomeFact fact;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '${fact.label}, ${fact.value}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _kIconBox,
            height: _kIconBox,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(_kIconBoxRadius),
            ),
            child: Icon(fact.icon, size: 20, color: AppColors.subtle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fact.label,
                  style: AppText.bodySmall.copyWith(height: 1.3),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    fact.value,
                    style: AppText.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
