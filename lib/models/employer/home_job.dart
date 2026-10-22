import '../common/json_read.dart';
import 'home_job_assignee.dart';
import 'home_job_status.dart';

/// One job post card of the employer Home tab (an entry of `job_list` in
/// `/get_new_home_dashboard`).
class HomeJob {
  const HomeJob({
    required this.id,
    required this.title,
    required this.postedOn,
    required this.status,
    this.viewCount = 0,
    this.appliedCount = 0,
    this.notReviewedCount = 0,
    this.shortlistedCount = 0,
    this.assignedUserName = '',
    this.managerId = '',
    this.assignees = const [],
  });

  /// [status] is the filter the list was loaded under; a `job_status` on the
  /// entry itself wins.
  factory HomeJob.fromJson(
    Map<String, dynamic> json, {
    required HomeJobStatus status,
  }) => HomeJob(
    id: readString(json, 'job_id'),
    title: readString(json, 'job_title'),
    postedOn: readString(json, 'posted_on'),
    status: json['job_status'] == null
        ? status
        : HomeJobStatus.fromApi(readString(json, 'job_status')),
    viewCount: readInt(json, 'view_count'),
    appliedCount: readInt(json, 'applied_count'),
    notReviewedCount: readInt(json, 'not_reviewed_count'),
    shortlistedCount: readInt(json, 'shortlisted_count'),
    assignedUserName: readString(json, 'assigned_user_name'),
    managerId: readString(json, 'employer_id'),
    assignees: readList(json['recruiters'])
        .map(HomeJobAssignee.fromJson)
        .toList(),
  );

  final String id;
  final String title;
  final String postedOn;

  /// The status filter the list was loaded under (the web shows that, not a per-job field).
  final HomeJobStatus status;
  final int viewCount;
  final int appliedCount;
  final int notReviewedCount;
  final int shortlistedCount;

  /// Name of the user managing the post; empty when nobody was assigned.
  final String assignedUserName;

  /// `employer_id` of the job: the `sub_user_id` of its current manager.
  final String managerId;
  final List<HomeJobAssignee> assignees;

  HomeJob copyWith({String? assignedUserName, String? managerId}) => HomeJob(
    id: id,
    title: title,
    postedOn: postedOn,
    status: status,
    viewCount: viewCount,
    appliedCount: appliedCount,
    notReviewedCount: notReviewedCount,
    shortlistedCount: shortlistedCount,
    assignedUserName: assignedUserName ?? this.assignedUserName,
    managerId: managerId ?? this.managerId,
    assignees: assignees,
  );
}
