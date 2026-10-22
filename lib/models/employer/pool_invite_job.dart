import '../common/json_read.dart';

const String _kAppliedStatus = 'Applied';

/// A job post the employer can invite a professional to (`/fetch_employer_jobs`).
/// Jobs the professional already applied to are listed but cannot be picked.
class PoolInviteJob {
  const PoolInviteJob({
    required this.id,
    required this.title,
    required this.status,
  });

  factory PoolInviteJob.fromJson(Map<String, dynamic> json) => PoolInviteJob(
    id: readString(json, 'id'),
    title: readString(json, 'job_title'),
    status: readString(json, 'job_status'),
  );

  final String id;
  final String title;
  final String status;

  bool get isApplied => status == _kAppliedStatus;

  /// "Chief Financial Officer" or "Chief Financial Officer (Applied)".
  String get label => isApplied ? '$title ($_kAppliedStatus)' : title;
}
