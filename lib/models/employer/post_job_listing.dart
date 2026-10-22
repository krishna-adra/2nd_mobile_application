import '../common/json_read.dart';

const int _kStepsSavedByBackend = 3;

/// One saved draft or past job offered on the "use draft" and "use template"
/// pages. [raw] is the full backend record the form is filled from, as the
/// web does with its list item.
class PostJobListing {
  const PostJobListing({
    required this.id,
    required this.title,
    required this.city,
    required this.createdAt,
    required this.status,
    required this.owner,
    required this.applied,
    required this.completedStep,
    required this.raw,
  });

  /// [json] is a job (a template) or a draft's `job`; [completedStep] comes
  /// from the draft envelope.
  factory PostJobListing.fromJson(
    Map<String, dynamic> json, {
    String completedStep = '',
  }) {
    final applied =
        json['applicants_count'] ??
        json['applied_count'] ??
        json['total_applicants'];
    return PostJobListing(
      id: readString(json, 'id'),
      title: readString(json, 'job_title'),
      city: readString(json, 'city'),
      createdAt: readString(json, 'created_at'),
      status: readString(json, 'job_status'),
      owner: readString(json, 'posted_by').isNotEmpty
          ? readString(json, 'posted_by')
          : readString(json, 'assigned_to'),
      applied: applied == null ? null : int.tryParse('$applied'),
      completedStep: int.tryParse(completedStep) ?? 0,
      raw: json,
    );
  }

  final String id;
  final String title;
  final String city;
  final String createdAt;
  final String status;
  final String owner;

  /// Applications received, when the backend sends the count.
  final int? applied;

  /// Last wizard step the backend saved (0 = none, 3 = all).
  final int completedStep;
  final Map<String, dynamic> raw;

  /// Wizard page (1-5) a draft resumes at: the step after the last saved one,
  /// the first form page at least, the review page at most.
  int get resumeStep =>
      (completedStep.clamp(0, _kStepsSavedByBackend) + 2).clamp(2, 5);

  /// Case-insensitive match on the title, for the search box.
  bool matches(String query) =>
      title.toLowerCase().contains(query.trim().toLowerCase());
}
