import 'package:flutter/material.dart';

import '../../../models/employer/pool_professional.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_text.dart';
import 'pool_section_card.dart';

/// The "Professional" card at the top of the full profile: the user id and the
/// location, work style, relocation and experience facts that are known.
class PoolIdentityCard extends StatelessWidget {
  const PoolIdentityCard({super.key, required this.professional});

  final PoolProfessional professional;

  @override
  Widget build(BuildContext context) {
    final p = professional;
    final facts = <(IconData, String)>[
      if (p.location.isNotEmpty) (AppIcons.location, p.location),
      if (p.locationPreference.isNotEmpty)
        (AppIcons.laptop, p.locationPreference),
      if (p.relocateLabel.isNotEmpty) (AppIcons.flightTakeoff, p.relocateLabel),
      if (p.experienceLabel.isNotEmpty)
        (AppIcons.workHistory, p.experienceLabel),
    ];
    return PoolSectionCard(
      icon: AppIcons.badge,
      title: 'Professional',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'USER ID  ',
                  style: AppText.eyebrow.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(
                  text: p.professionalId,
                  style: AppText.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              runSpacing: 8,
              children: [
                for (final (icon, text) in facts)
                  FractionallySizedBox(
                    widthFactor: 0.5,
                    child: Row(
                      children: [
                        Icon(icon, size: 18, color: AppColors.muted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            text,
                            style: AppText.labelLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.subtle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
