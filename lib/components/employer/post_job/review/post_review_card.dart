import 'package:flutter/material.dart';

import '../../../../models/employer/job_form.dart';
import '../../../../models/employer/job_modes.dart';
import '../../../../stylesheet/app_colors.dart';
import '../../../../stylesheet/app_spacing.dart';
import '../../../../stylesheet/app_text.dart';
import '../../../common/cards/surface_card.dart';
import '../post_static_chip.dart';
import 'job_description_view.dart';
import 'review_facts.dart';
import 'review_header.dart';
import 'review_info_grid.dart';
import 'review_section.dart';

const double _kSectionGap = 14;

/// The review page's card (board App-Emp-PostPreview): how candidates will
/// see the job, with an Edit button that jumps to the page owning each part.
class PostReviewCard extends StatelessWidget {
  const PostReviewCard({
    super.key,
    required this.form,
    required this.companyName,
    required this.onEdit,
  });

  final JobForm form;
  final String companyName;
  final ValueChanged<PostStage> onEdit;

  Widget _text(String value) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Text(
      value,
      style: AppText.bodyMedium.copyWith(height: 1.55, color: AppColors.ink),
    ),
  );

  Widget _lines(List<String> lines, {bool numbered = false}) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${numbered ? '${i + 1}.' : '•'}  ${lines[i]}',
              style: AppText.bodyMedium.copyWith(color: AppColors.ink),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    void basics() => onEdit(PostStage.basics);
    void skills() => onEdit(PostStage.skills);
    void questions() => onEdit(PostStage.questions);
    final sections = <Widget>[
      if (form.aboutCompany.isNotEmpty)
        ReviewSection(
          title: 'About the organisation',
          onEdit: basics,
          child: _text(form.aboutCompany),
        ),
      ReviewSection(
        title: 'Job overview',
        onEdit: basics,
        child: _text(form.jobOverview),
      ),
      ReviewSection(
        title: 'Job description',
        onEdit: skills,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: JobDescriptionView(html: form.jobDesc),
        ),
      ),
      ReviewSection(
        title: 'Additional information',
        onEdit: basics,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: ReviewInfoGrid(
            facts: reviewFacts(form),
            locations: form.isRemote ? const [] : form.locations,
          ),
        ),
      ),
      if (form.candidateExperience.isNotEmpty)
        ReviewSection(
          title: 'Candidate experience',
          onEdit: basics,
          child: _text(form.candidateExperience),
        ),
      if (form.isPaidRole && form.annualCompensation.isNotEmpty)
        ReviewSection(
          title: 'Annual compensation',
          onEdit: basics,
          child: _text('${form.currency} ${form.annualCompensation}'.trim()),
        ),
      ReviewSection(
        title: 'Skills',
        onEdit: skills,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [for (final s in form.skills) PostStaticChip(label: s)],
          ),
        ),
      ),
      ReviewSection(
        title: 'Required documents',
        onEdit: questions,
        child: _lines([
          'Resume ${form.requiredResume == kYesLabel ? 'required' : 'not required'}',
          'Cover letter ${form.requiredCoverLetter == kYesLabel ? 'required' : 'not required'}',
        ]),
      ),
      ReviewSection(
        title: 'Notifications',
        onEdit: questions,
        child: _text(
          'Email notification ${form.receiveNotification == kYesLabel ? 'on' : 'off'} for each new application',
        ),
      ),
      if (form.preScreenQues.isNotEmpty)
        ReviewSection(
          title: 'Additional questions',
          onEdit: questions,
          child: _lines(form.preScreenQues, numbered: true),
        ),
    ];
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReviewHeader(
            title: form.jobTitle,
            subtitle: reviewSubtitle(form, companyName),
            companyName: companyName,
          ),
          for (final section in sections) ...[
            const SizedBox(height: _kSectionGap),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: _kSectionGap),
            section,
          ],
        ],
      ),
    );
  }
}
