import 'package:flutter/material.dart';

import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';

/// A fact with its icon, e.g. the time zone with a globe.
typedef ReviewFact = ({IconData icon, String text});

const double _kColumnGap = 12;
const double _kRowGap = 14;

/// Two columns of icon-and-text facts (board App-Emp-PostPreview "Additional
/// information"), followed by the job's cities as a bulleted list.
class ReviewInfoGrid extends StatelessWidget {
  const ReviewInfoGrid({
    super.key,
    required this.facts,
    this.locations = const [],
  });

  final List<ReviewFact> facts;
  final List<String> locations;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (_, constraints) {
            final width = (constraints.maxWidth - _kColumnGap) / 2;
            return Wrap(
              spacing: _kColumnGap,
              runSpacing: _kRowGap,
              children: [
                for (final fact in facts)
                  SizedBox(
                    width: width,
                    child: _Fact(fact: fact),
                  ),
              ],
            );
          },
        ),
        if (locations.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          for (final city in locations)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: AppText.bodyLarge.copyWith(fontSize: 13)),
                  Expanded(
                    child: Text(
                      city,
                      style: AppText.bodyLarge.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact});

  final ReviewFact fact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(fact.icon, size: 20, color: AppColors.subtle),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            fact.text,
            style: AppText.bodyLarge.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.35,
              color: AppColors.heading,
            ),
          ),
        ),
      ],
    );
  }
}
