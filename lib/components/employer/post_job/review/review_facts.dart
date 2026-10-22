import '../../../../models/employer/job_form.dart';
import '../../../../public/app_icons.dart';
import 'review_info_grid.dart';

/// The icon-and-text facts of "Additional information", in the web's order.
/// Empty values are left out, and a permanent job shows no duration.
List<ReviewFact> reviewFacts(JobForm form) {
  final duration = form.durationUnit.isEmpty
      ? ''
      : '${form.durationValue} ${form.durationUnit}';
  final specialisation = form.specialisationLabel;
  final pay = form.isPaid.isEmpty
      ? ''
      : (form.isPaidRole ? kPaidLabel : 'Volunteer');
  final facts = <ReviewFact>[
    (icon: AppIcons.schedule, text: form.timeCommitment),
    (icon: AppIcons.globe, text: form.timeZone),
    (icon: AppIcons.jobs, text: form.jobType),
    (
      icon: AppIcons.category,
      text: form.specialisation == kOthersLabel
          ? '$kOthersLabel: $specialisation'
          : specialisation,
    ),
    (icon: AppIcons.postRepeat, text: form.workSchedule),
    (icon: AppIcons.payments, text: pay),
    if (!form.isPermanent) (icon: AppIcons.hourglass, text: duration),
    (icon: AppIcons.company, text: form.workplaceType),
  ];
  return [
    for (final fact in facts)
      if (fact.text.trim().isNotEmpty) fact,
  ];
}

/// "Northwind Labs · Hybrid · Bengaluru, Mumbai" under the job title.
String reviewSubtitle(JobForm form, String companyName) {
  final cities = form.locations
      .map((l) => l.split(',').first.trim())
      .where((c) => c.isNotEmpty)
      .join(', ');
  return [
    companyName,
    form.workplaceType,
    cities,
  ].where((p) => p.isNotEmpty).join(' · ');
}
