import '../common/json_read.dart';

/// A job post of this employer, as listed in the role picker. Carries the
/// employer's contact details the interview invitation is signed with.
class ApplicantJob {
  const ApplicantJob({
    required this.id,
    required this.title,
    required this.postedOn,
    required this.status,
    this.employerFirstName = '',
    this.employerLastName = '',
    this.employerEmail = '',
    this.designation = '',
    this.companyName = '',
  });

  factory ApplicantJob.fromJson(Map<String, dynamic> json) => ApplicantJob(
    id: readString(json, 'id'),
    title: readString(json, 'job_title').trim(),
    postedOn: shortDate(readString(json, 'posted_on')),
    status: readString(json, 'job_status').trim(),
    employerFirstName: readString(json, 'first_name').trim(),
    employerLastName: readString(json, 'last_name').trim(),
    employerEmail: readString(json, 'email_id').trim(),
    designation: readString(json, 'designation').trim(),
    companyName: readString(json, 'company_name').trim(),
  );

  final String id;
  final String title;

  /// "12 Oct 2026", empty when the backend date cannot be read.
  final String postedOn;

  /// Backend `job_status`: opened, closed or paused (any case).
  final String status;
  final String employerFirstName;
  final String employerLastName;
  final String employerEmail;
  final String designation;
  final String companyName;

  String get employerName => '$employerFirstName $employerLastName'.trim();

  /// "Open", "Closed" or "Paused" for the pills and the role list.
  String get statusLabel {
    final lower = status.toLowerCase();
    if (lower.startsWith('open')) return 'Open';
    if (lower.isEmpty) return '';
    return '${lower[0].toUpperCase()}${lower.substring(1)}';
  }

  /// Best-fit candidates are only offered while the job is open (web).
  bool get isOpen => statusLabel == 'Open';

  /// "Posted 12 Oct 2026".
  String get postedLabel => postedOn.isEmpty ? '' : 'Posted $postedOn';
}
