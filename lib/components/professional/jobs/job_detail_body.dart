import 'package:flutter/material.dart';

import '../../../models/professional/job.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../../models/professional/job_formatting.dart';
import '../../common/chips/meta_pill.dart';
import 'job_applied_resume.dart';
import 'job_company_card.dart';
import 'job_description_card.dart';
import 'job_facts_card.dart';
import 'job_info_grid.dart';
import 'job_section_card.dart';

/// Scrolling content of the job detail, below the orange header: About first,
/// then (Recommended source only) why recommended. [hint] is the AI "why
/// recommended" text (null while loading); the section is hidden when empty.
class JobDetailBody extends StatelessWidget {
  const JobDetailBody({
    super.key,
    required this.job,
    this.hint,
    this.isRecommendedSource = false,
    this.appliedResume = '',
  });

  final Job job;
  final String? hint;
  final bool isRecommendedSource;

  /// Applied tab: file name of the resume the application was made with.
  final String appliedResume;

  Widget _textSection(String title, String text) => JobSectionCard(
    title: title,
    child: Text(text, style: AppText.bodyMedium.copyWith(height: 1.55)),
  );

  @override
  Widget build(BuildContext context) {
    final skills = job.skills
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final why = job.isAiRecommended
        ? cleanRecommendationText(hint)
        : job.recommendedNotesText;
    final sections = <Widget>[
      if (JobCompanyCard.hasContent(job)) JobCompanyCard(job: job),
      if (isRecommendedSource && why.isNotEmpty)
        _textSection('Why is this job recommended?', why),
      if (job.employerFeedback.isNotEmpty)
        _textSection('Employer feedback', job.employerFeedback),
      if (job.invitedMessage.isNotEmpty)
        _textSection(
          'Message from employer: invite to apply',
          job.invitedMessage,
        ),
      if (job.description.isNotEmpty) JobDescriptionCard(html: job.description),
      JobInfoGrid(job: job),
      JobFactsCard(job: job),
      for (final block in job.externalDetails)
        JobSectionCard(
          title: block.title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final v in block.values)
                Text('• $v', style: AppText.bodyMedium.copyWith(height: 1.55)),
            ],
          ),
        ),
      if (appliedResume.isNotEmpty) JobAppliedResume(resumeName: appliedResume),
      if (skills.isNotEmpty)
        JobSectionCard(
          title: 'Skills and competencies',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final s in skills) MetaPill(label: s)],
          ),
        ),
    ];
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.gutter),
      itemCount: sections.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) => sections[i],
    );
  }
}
