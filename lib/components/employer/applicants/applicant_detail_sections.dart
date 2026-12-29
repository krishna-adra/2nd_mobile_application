import 'package:flutter/material.dart';

import '../../../models/employer/applicant_detail.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import '../free_plan/locked_section.dart';
import 'applicant_file_card.dart';
import 'detail_section_card.dart';
import 'detail_timeline_entry.dart';

void _noop() {}

/// The profile sections under the header card: About, Experience, Education,
/// Skills, Preferences, Languages and the uploaded documents. A section with
/// nothing in it is left out, as on the web.
class ApplicantDetailSections extends StatelessWidget {
  const ApplicantDetailSections({
    super.key,
    required this.detail,
    required this.onView,
    this.isLocked = false,
    this.onUpgrade = _noop,
  });

  /// Free plan: the resume and cover letter are blurred behind an upgrade prompt.
  final bool isLocked;
  final VoidCallback onUpgrade;

  final ApplicantDetail detail;

  /// Called with the document label and its CDN path when a file card is tapped.
  final void Function(String label, String path) onView;

  @override
  Widget build(BuildContext context) {
    final sections = <Widget>[
      if (detail.about.isNotEmpty)
        DetailSectionCard(
          icon: AppIcons.person,
          title: 'About',
          child: _Body(detail.about),
        ),
      if (detail.experience.isNotEmpty)
        DetailSectionCard(
          icon: AppIcons.jobsOutline,
          title: 'Experience',
          child: _Entries([
            for (final e in detail.experience)
              DetailTimelineEntry(
                title: e.jobTitle,
                organisation: e.companyName,
                period: e.period,
                place: e.location,
                description: e.description,
              ),
          ]),
        ),
      if (detail.education.isNotEmpty)
        DetailSectionCard(
          icon: AppIcons.school,
          title: 'Education',
          child: _Entries([
            for (final e in detail.education)
              DetailTimelineEntry(
                title: [
                  e.degreeLevel,
                  e.specialisation,
                ].where((p) => p.isNotEmpty).join(', '),
                organisation: e.instituteName,
                period: e.period,
                place: e.instituteLocation,
              ),
          ]),
        ),
      if (detail.skills.isNotEmpty)
        DetailSectionCard(
          icon: AppIcons.bolt,
          title: 'Skills',
          child: _Pills([for (final s in detail.skills) s.name]),
        ),
      if (detail.preferences.isNotEmpty)
        DetailSectionCard(
          icon: AppIcons.preferences,
          title: 'Preferences',
          child: _Body(detail.preferences),
        ),
      if (detail.languages.isNotEmpty)
        DetailSectionCard(
          icon: AppIcons.language,
          title: 'Languages',
          child: _Pills([
            for (final l in detail.languages)
              l.level.isEmpty ? l.name : '${l.name} - ${l.level}',
          ]),
        ),
      if (detail.resumeName.isNotEmpty)
        LockedSection(
          isLocked: isLocked,
          label: 'the resume',
          onUpgrade: onUpgrade,
          child: ApplicantFileCard(
            label: 'Resume',
            fileName: detail.resumeName,
            onView: isLocked ? null : () => onView('Resume', detail.resumePath),
          ),
        ),
      if (detail.coverLetterName.isNotEmpty)
        LockedSection(
          isLocked: isLocked,
          label: 'the cover letter',
          onUpgrade: onUpgrade,
          child: ApplicantFileCard(
            label: 'Cover letter',
            fileName: detail.coverLetterName,
            onView: isLocked
                ? null
                : () => onView('Cover letter', detail.coverLetterPath),
          ),
        ),
    ];
    return Column(
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.cardGap),
          sections[i],
        ],
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      style: AppText.bodyMedium.copyWith(fontSize: 14, color: AppColors.ink),
    ),
  );
}

class _Entries extends StatelessWidget {
  const _Entries(this.entries);

  final List<Widget> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Divider(height: 1, color: AppColors.border),
            ),
          Align(alignment: Alignment.centerLeft, child: entries[i]),
        ],
      ],
    );
  }
}

class _Pills extends StatelessWidget {
  const _Pills(this.labels);

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [for (final label in labels) MetaPill(label: label)],
      ),
    );
  }
}
