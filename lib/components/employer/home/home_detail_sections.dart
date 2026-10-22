import 'package:flutter/material.dart';

import '../../../models/employer/home_job_detail.dart';
import '../../../public/app_icons.dart';
import '../../../stylesheet/app_colors.dart';
import '../../../stylesheet/app_spacing.dart';
import '../../../stylesheet/app_text.dart';
import '../../common/chips/meta_pill.dart';
import 'home_detail_card.dart';
import 'home_detail_text.dart';
import 'home_fact_grid.dart';
import 'home_question_row.dart';

const double _kCardGap = 14;
const double _kChipGap = 6;

/// The cards of the job details page below the header: overview, pay, the
/// texts, skills, applicant requirements and pre-screening questions. A card
/// with nothing to show is left out.
class HomeDetailSections extends StatelessWidget {
  const HomeDetailSections({super.key, required this.detail});

  final HomeJobDetail detail;

  List<HomeFact> get _overview => [
    if (detail.workplaceType.isNotEmpty)
      (
        icon: AppIcons.company,
        label: 'Workplace type',
        value: detail.workplaceType,
      ),
    if (detail.locations.isNotEmpty)
      (
        icon: AppIcons.location,
        label: 'Location',
        value: detail.locations.join('\n'),
      ),
    if (detail.jobType.isNotEmpty)
      (icon: AppIcons.jobs, label: 'Job type', value: detail.jobType),
    if (detail.timeCommitment.isNotEmpty)
      (
        icon: AppIcons.hourglass,
        label: 'Time commitment',
        value: detail.timeCommitment,
      ),
    if (detail.duration.isNotEmpty)
      (icon: AppIcons.timelapse, label: 'Duration', value: detail.duration),
    if (detail.workSchedule.isNotEmpty)
      (
        icon: AppIcons.schedule,
        label: 'Work schedule',
        value: detail.workSchedule,
      ),
    if (detail.timeZone.isNotEmpty)
      (icon: AppIcons.globe, label: 'Time zone', value: detail.timeZone),
    if (detail.candidateExperience.isNotEmpty)
      (
        icon: AppIcons.militaryTech,
        label: 'Experience',
        value: detail.candidateExperience,
      ),
  ];

  List<HomeFact> get _pay => [
    (
      icon: AppIcons.payments,
      label: 'Pay',
      value: detail.isPaid ? 'Paid' : 'Volunteer',
    ),
    if (detail.compensation.isNotEmpty)
      (icon: AppIcons.paid, label: 'Annual range', value: detail.compensation),
  ];

  Widget _textCard(String title, String text) => text.isEmpty
      ? const SizedBox.shrink()
      : _spaced(HomeDetailCard(title: title, child: HomeDetailText(text)));

  Widget _spaced(Widget card) => Padding(
    padding: const EdgeInsets.only(bottom: _kCardGap),
    child: card,
  );

  Widget _skills() {
    if (detail.skills.isEmpty && detail.specialisation.isEmpty) {
      return const SizedBox.shrink();
    }
    return _spaced(
      HomeDetailCard(
        title: 'Skills',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: _kChipGap,
              runSpacing: _kChipGap,
              children: [
                for (final s in detail.skills)
                  MetaPill(
                    label: s,
                    background: AppColors.primaryTint,
                    foreground: AppColors.primaryDark,
                  ),
              ],
            ),
            if (detail.specialisation.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              const Text('Specialisation', style: AppText.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: _kChipGap,
                runSpacing: _kChipGap,
                children: [
                  for (final s in detail.specialisation) MetaPill(label: s),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _requirements() {
    return _spaced(
      HomeDetailCard(
        title: 'Applicant requirements',
        child: Wrap(
          spacing: _kChipGap,
          runSpacing: _kChipGap,
          children: [
            _requirement(
              detail.requiresResume ? 'Resume required' : 'Resume optional',
              AppIcons.description,
              isOn: detail.requiresResume,
            ),
            _requirement(
              detail.requiresCoverLetter
                  ? 'Cover letter required'
                  : 'Cover letter optional',
              AppIcons.mail,
              isOn: detail.requiresCoverLetter,
            ),
            _requirement(
              detail.sendsNotification
                  ? 'Notify on application'
                  : 'Notifications off',
              detail.sendsNotification
                  ? AppIcons.notifications
                  : AppIcons.notificationsOff,
              isOn: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _requirement(String label, IconData icon, {required bool isOn}) =>
      MetaPill(
        label: label,
        icon: icon,
        background: isOn ? AppColors.primaryTint : AppColors.surface,
        foreground: isOn ? AppColors.primaryDark : AppColors.subtle,
      );

  Widget _questions() {
    if (detail.questions.isEmpty) return const SizedBox.shrink();
    return HomeDetailCard(
      title: 'Pre-screening questions',
      child: Column(
        children: [
          for (final (index, q) in detail.questions.indexed)
            HomeQuestionRow(number: index + 1, text: q, hasDivider: index > 0),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_overview.isNotEmpty)
          _spaced(
            HomeDetailCard(
              title: 'Overview',
              child: HomeFactGrid(facts: _overview),
            ),
          ),
        _spaced(
          HomeDetailCard(
            title: 'Compensation',
            child: HomeFactGrid(facts: _pay),
          ),
        ),
        _textCard('About the role', detail.overview),
        _textCard('About the company', detail.aboutCompany),
        _skills(),
        _textCard('Description', detail.description),
        _requirements(),
        _questions(),
      ],
    );
  }
}
