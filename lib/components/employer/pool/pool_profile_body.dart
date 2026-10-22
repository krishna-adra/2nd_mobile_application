import 'package:flutter/material.dart';

import '../../../models/employer/pool_professional.dart';
import '../../../models/professional/profile_entries.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import 'pool_entry_tile.dart';
import 'pool_identity_card.dart';
import 'pool_section_card.dart';

/// The sections of a pool professional's full profile (board App-Emp-PoolProfile).
/// Sections without data are left out, as on the web.
class PoolProfileBody extends StatelessWidget {
  const PoolProfileBody({super.key, required this.professional});

  final PoolProfessional professional;

  @override
  Widget build(BuildContext context) {
    final p = professional;
    final sections = <Widget>[
      PoolIdentityCard(professional: p),
      if (p.about.isNotEmpty)
        PoolSectionCard(
          icon: AppIcons.person,
          title: 'About',
          child: Text(p.about, style: AppText.bodyMedium.copyWith(height: 1.6)),
        ),
      if (p.experience.isNotEmpty)
        PoolSectionCard(
          icon: AppIcons.jobs,
          title: 'Experience',
          child: Column(
            children: [
              for (final (i, e) in p.experience.indexed)
                PoolEntryTile(
                  title: e.jobTitle,
                  subtitle: e.companyName,
                  period: e.period,
                  place: e.location,
                  description: e.description,
                  isFirst: i == 0,
                ),
            ],
          ),
        ),
      if (p.education.isNotEmpty)
        PoolSectionCard(
          icon: AppIcons.school,
          title: 'Education',
          child: Column(
            children: [
              for (final (i, e) in p.education.indexed)
                PoolEntryTile(
                  title: [
                    e.degreeLevel,
                    e.specialisation,
                  ].where((t) => t.isNotEmpty).join(', '),
                  subtitle: e.instituteName,
                  period: e.period,
                  place: e.instituteLocation,
                  isFirst: i == 0,
                ),
            ],
          ),
        ),
      if (p.skills.isNotEmpty)
        PoolSectionCard(
          icon: AppIcons.bolt,
          title: 'Skills',
          child: _Chips(entries: p.skills),
        ),
      if (p.preferences.isNotEmpty)
        PoolSectionCard(
          icon: AppIcons.preferences,
          title: 'Preference',
          child: Text(
            p.preferences,
            style: AppText.bodyMedium.copyWith(height: 1.6),
          ),
        ),
      if (p.languages.isNotEmpty)
        PoolSectionCard(
          icon: AppIcons.language,
          title: 'Languages',
          child: _Chips(entries: p.languages),
        ),
    ];
    return Column(
      children: [
        for (final (i, section) in sections.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          section,
        ],
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.entries});

  final List<LevelEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final e in entries)
          Container(
            height: 32,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              e.level.isEmpty ? e.name : '${e.name} · ${e.level}',
              style: AppText.labelLarge.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}
