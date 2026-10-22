import '../common/json_read.dart';

/// What the wizard needs to know about the signed-in employer, read from
/// `/user_dashboard_details`: the id for the about-company allow-list, the
/// plan's remaining job posts and the organisation name for the preview.
class PostJobAccess {
  const PostJobAccess({
    this.userId,
    this.jobsLeft,
    this.isUnlimited = false,
    this.companyName = '',
  });

  factory PostJobAccess.fromJson(Object? data) {
    final map = data is Map<String, dynamic> ? data : const <String, dynamic>{};
    final details = readList(map['user_details']);
    final user = details.isEmpty ? const <String, dynamic>{} : details.first;
    final left = user['no_of_jobs'];
    return PostJobAccess(
      userId: int.tryParse('${user['user_id'] ?? ''}'),
      jobsLeft: left == null ? null : int.tryParse('$left'),
      isUnlimited: user['is_unlimited_jobs'] == true,
      companyName: readString(user, 'company_name'),
    );
  }

  final int? userId;

  /// Job posts left in the plan; null when the backend does not say.
  final int? jobsLeft;
  final bool isUnlimited;
  final String companyName;

  /// Web: a plan with no jobs left and no unlimited posting cannot start a post.
  bool get hasReachedLimit => jobsLeft == 0 && !isUnlimited;
}
