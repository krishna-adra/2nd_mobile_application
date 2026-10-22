import '../common/json_read.dart';

/// A candidate who applied to a job that is being closed, offered as "hired"
/// (`/get_applied_close_job`).
class HomeCloseCandidate {
  const HomeCloseCandidate({required this.id, required this.name});

  factory HomeCloseCandidate.fromJson(Map<String, dynamic> json) =>
      HomeCloseCandidate(
        id: readString(json, 'id'),
        name:
            '${readString(json, 'first_name')} ${readString(json, 'last_name')}'
                .trim(),
      );

  final String id;
  final String name;
}
